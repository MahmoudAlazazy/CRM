# Sakna CRM — Database Design (ERD v1)

Status: **draft for review** · Phase 2 (Architecture) · Target: PostgreSQL 16
Scope: the 22 tables named in PART 9 of `MASTER_EXECUTION_PROMPT.md`, plus the isolation model they all depend on.
No backend code has been written. Nothing here is final until the user reviews it.

Files in this folder:

| File | What it is |
|---|---|
| `docs/erd.md` | This document: decisions, isolation model, every table, indexes, open questions |
| `docs/diagrams/erd.png` | The ERD image (also `erd.svg`) |
| `docs/diagrams/erd-ar.pdf` | The Arabic review copy, table names in their own column |
| `docs/MASTER_EXECUTION_PROMPT.md` | The user's execution contract, verbatim |

---

## 1. Design decisions in one page

| Decision | Choice | Why |
|---|---|---|
| Tenancy | One database, one schema, `tenant_id` on every tenant-owned row | Cheapest to operate at this size; row-level isolation is enforceable in two independent layers. Database-per-tenant is revisited only if a customer demands physical separation. |
| Isolation enforcement | Application layer **and** PostgreSQL RLS, both mandatory | App layer gives clear errors and covers background jobs; RLS catches the query nobody remembered to scope. A missed filter is a silent cross-customer leak, the most expensive bug class in SaaS. |
| Tenant context source | Signed access token → `membership` → `tenant_id` | Never from a body, query string, or header the client can set. |
| Primary keys | `uuid` (UUIDv7, time-ordered) | Non-guessable in URLs, no cross-tenant sequence leakage, good index locality. Sequential `bigint` also works internally; UUIDv7 is the default here. |
| Human-readable numbers | `reference` per tenant (`L-1042`) | Salespeople quote them; never the UUID. |
| Money | `numeric(14,2)` + `currency char(3)` | Never floating point. Budgets and deal values only; no ledger in v1. |
| Configurable vocabulary | Tables (`roles`, `pipelines`, `pipeline_stages`, `custom_fields`) | PART 5 requires per-tenant customization. |
| Closed vocabularies | `text` + `CHECK` constraint | `ALTER TYPE` on a PG enum needs an exclusive lock; a `CHECK` swap is cheaper and versioned in migrations. |
| Timestamps | `timestamptz`, `created_at`/`updated_at` on every table | Server time only, UTC. |
| Soft delete | Only where a salesperson can lose work: leads, contacts, companies, deals, notes, tasks, files, workflows | PART 9: "do not use soft deletion indiscriminately". Activities and audit events are append-only and never soft-deleted. |
| Deletion of a tenant | `tenants.deleted_at` + export job + 30-day purge | Legal and commercial decision, flagged in §7. |
| Search | Generated `search_vector` + GIN, Arabic normalization function | Arabic and English in one index, originals preserved. |
| Audit | `audit_events`, append-only, monthly partitions | PART 13 requires trails; DELETE/UPDATE revoked from the app role. |

Naming: `snake_case`, plural table names, `<entity>_id` for foreign keys, `*_at` for timestamps, `is_*` for booleans.

---

## 2. Tenant isolation — how every query is scoped

### 2.1 The rule

Every tenant-owned table has `tenant_id uuid NOT NULL REFERENCES tenants(id)`. There is no nullable `tenant_id` anywhere and no "global" exception inside a tenant table — a nullable owner column is a policy hole, because `NULL` never matches `tenant_id = current_setting(...)`.

Three independent mechanisms make a cross-tenant read or write impossible:

**1. Composite foreign keys (database, structural).** A child row can only point at a parent in the same tenant, because the reference includes `tenant_id`:

```sql
-- parents expose the pair
ALTER TABLE pipelines        ADD CONSTRAINT uq_pipelines_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE pipeline_stages  ADD CONSTRAINT uq_stages_tenant_id    UNIQUE (tenant_id, id);
ALTER TABLE roles            ADD CONSTRAINT uq_roles_tenant_id     UNIQUE (tenant_id, id);

-- children must match both columns
ALTER TABLE leads ADD CONSTRAINT fk_leads_pipeline
  FOREIGN KEY (tenant_id, pipeline_id) REFERENCES pipelines (tenant_id, id);
ALTER TABLE leads ADD CONSTRAINT fk_leads_stage
  FOREIGN KEY (tenant_id, stage_id)    REFERENCES pipeline_stages (tenant_id, id);
ALTER TABLE memberships ADD CONSTRAINT fk_memberships_role
  FOREIGN KEY (tenant_id, role_id)     REFERENCES roles (tenant_id, id);
```

Same pattern for `deals → pipelines/stages`, `custom_field_values → custom_fields`, `pipeline_stages → pipelines`, `memberships → roles`, `workflow_runs → workflows`. A bug that passes tenant A's `stage_id` into a tenant B row now fails at commit instead of quietly joining another customer's data.

**2. Row Level Security (database, enforced on every statement).**

```sql
-- runtime role: not the table owner, no BYPASSRLS
CREATE ROLE crm_app LOGIN NOINHERIT;
GRANT USAGE ON SCHEMA public TO crm_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO crm_app;

ALTER TABLE leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE leads FORCE  ROW LEVEL SECURITY;   -- owner does not bypass either

CREATE POLICY tenant_isolation ON leads
  USING       (tenant_id = current_setting('app.tenant_id', true)::uuid)
  WITH CHECK  (tenant_id = current_setting('app.tenant_id', true)::uuid);
```

`current_setting('app.tenant_id', true)` returns `NULL` when the variable was never set, so the predicate is `NULL`, so the row is invisible and the insert is rejected. **It fails closed.** A forgotten `SET LOCAL` produces an empty result, not a leak.

The variable is set once per transaction, never per session:

```sql
BEGIN;
SET LOCAL app.tenant_id = '0193b2c4-...';   -- transaction-scoped
-- ... statements ...
COMMIT;
```

`SET LOCAL` is what makes this safe behind PgBouncer in transaction pooling mode: the value dies with the transaction, so a pooled connection can never carry one tenant's context into another tenant's request.

A migration helper applies the same policy to every table that has a `tenant_id` column, and a CI test asserts none was missed:

```sql
-- apply to every tenant-owned table
CREATE OR REPLACE FUNCTION app.enable_tenant_rls(tbl regclass) RETURNS void AS $$
BEGIN
  EXECUTE format('ALTER TABLE %s ENABLE ROW LEVEL SECURITY', tbl);
  EXECUTE format('ALTER TABLE %s FORCE  ROW LEVEL SECURITY', tbl);
  EXECUTE format(
    'CREATE POLICY tenant_isolation ON %s
       USING (tenant_id = current_setting(''app.tenant_id'', true)::uuid)
       WITH CHECK (tenant_id = current_setting(''app.tenant_id'', true)::uuid)', tbl);
END $$ LANGUAGE plpgsql;

-- CI check: any table with tenant_id and no policy fails the build
SELECT c.relname
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
JOIN pg_attribute a ON a.attrelid = c.oid AND a.attname = 'tenant_id' AND a.attnum > 0
WHERE n.nspname = 'public' AND c.relkind = 'r'
  AND NOT EXISTS (SELECT 1 FROM pg_policy p WHERE p.polrelid = c.oid);
```

**3. Application layer (NestJS).**

- `AuthGuard` verifies the access token, loads the `membership`, and rejects unless `status = 'active'` and the membership's tenant is active. It never reads `tenant_id` from the request body.
- `TenantContext` (request-scoped, `AsyncLocalStorage`) holds `{ userId, membershipId, tenantId, permissions }`.
- `withTenant(fn)` opens a transaction, runs `SET LOCAL app.tenant_id`, and hands the callback a repository bound to that context. A repository call outside `withTenant` throws — there is no unscoped client exported anywhere.
- A Prisma/Kysely extension injects `where: { tenantId }` on every tenant-owned model as a second guard, so a hand-written `findMany` without a filter still cannot widen the result set.
- Permission checks run after tenant resolution: `@RequirePermission('leads.edit')` compares against the membership's role permissions, loaded per request and cached per tenant+role.

### 2.2 Why both layers, and what it costs

RLS alone is correct but opaque: a developer who forgot the filter gets an empty list and no explanation, and debugging that in a modular monolith wastes days. The app layer alone is fast and readable but depends on every developer, forever, including in a hotfix at 2 a.m. and in every new module.

Together they cost about 2–5% throughput (an extra predicate on an index that starts with `tenant_id`) and one rule: **all tenant data access happens inside a transaction**. That rule is also what makes atomic business operations correct anyway, so it is not overhead paid only for security.

Not chosen: `search_path`-based schemas per tenant (migration fan-out, connection pinning, poor tooling) and database-per-tenant (operationally heavy before there is a paying enterprise customer). Both remain possible later because `tenant_id` is already the partition key — a tenant can be lifted into its own database without a redesign.

### 2.3 Paths that legitimately cross tenants

| Path | Mechanism | Guard |
|---|---|---|
| System owner console (platform admin) | Separate role `crm_platform` with `BYPASSRLS`, used only by read-only views/functions | Every call audited in `audit_events` with `tenant_id` of the row read; never in a tenant user's request path |
| Background jobs (reminders, workflow runs, imports) | Job payload carries `tenant_id`; worker calls `withTenant` before touching data | A job without a tenant cannot read a tenant row — RLS rejects it |
| Cross-tenant analytics for the platform | Aggregate views owned by `crm_platform` returning counts only | No row-level customer data leaves the database |
| Login and membership discovery | `users` and `permissions` are global; `memberships` is queried with the user's own id | A user sees only memberships where `user_id = $1 AND status = 'active'` |

### 2.4 How we prove it

1. **Table sweep test.** For every table with `tenant_id`: insert one row as tenant A, one as tenant B, then as A attempt `SELECT`, `UPDATE`, `DELETE` by B's id and a full-table `SELECT`. Expect zero rows and zero affected rows, at the repository level and again with raw SQL (RLS only).
2. **Endpoint sweep test.** For every route that takes an `:id`, call it with a foreign id as an authenticated user of tenant A. Expect `404` (not `403` — a 403 confirms the record exists).
3. **Context test.** Call any tenant endpoint with `tenant_id` in the body, query string, and an `X-Tenant-Id` header, each set to another tenant. Expect the request to be scoped to the token's tenant and the injected value ignored.
4. **Static test.** CI fails if a repository method on a tenant-owned model is reachable without `withTenant` (checked by an ESLint rule on the injected client type plus a test that the unscoped client is not exported).
5. **RLS presence test.** The SQL in §2.1 runs in CI; any new table with `tenant_id` and no policy fails the build.
6. **Worker test.** Enqueue a job with a tenant id, delete the tenant context mid-run, assert the job fails closed instead of scanning all tenants.

These five layers are the acceptance criteria for PART 5's "automated tests proving that users from one tenant cannot access another tenant's records".

---

## 3. Conventions used in every table

- **PK**: `id uuid PRIMARY KEY DEFAULT app.uuidv7()` (a small immutable wrapper: `uuidv7()` on PG18, `gen_random_uuid()` + monotonic prefix on PG16).
- **Tenant-owned**: `tenant_id uuid NOT NULL REFERENCES tenants(id) ON DELETE RESTRICT`, always the **first column of every composite index and every unique constraint**.
- **Timestamps**: `created_at timestamptz NOT NULL DEFAULT now()`, `updated_at timestamptz NOT NULL DEFAULT now()` (trigger-maintained). No `timestamp` without time zone anywhere.
- **Soft delete**: `deleted_at timestamptz NULL` only on the tables listed in §1; every query filters `deleted_at IS NULL` through the repository, and a partial index keeps the hot path clean.
- **Actor columns**: `created_by uuid REFERENCES memberships(id)` and `owner_membership_id`, not `user_id` — ownership inside a tenant belongs to a membership, because the same person can hold two different roles in two tenants and can leave one without leaving the other.
- **Money**: `amount numeric(14,2)`, `currency char(3)` with `CHECK (currency ~ '^[A-Z]{3}$')`. Currency is stored per row, never assumed from the tenant.
- **Text**: `citext` for emails and domains (case-insensitive uniqueness without `lower()` indexes), plain `text` elsewhere. `CHECK (length(...) <= n)` on user-supplied fields to keep the API honest at the database too.
- **JSONB**: only for data whose shape is defined and validated in code (workflow trigger/condition/action configs, audit before/after snapshots, provider payload ids). Never for CRM records — those get real columns or `custom_field_values`.
- **Indexes**: `(tenant_id, <filter columns>, <sort column>)`; partial indexes for the common list filters (`WHERE deleted_at IS NULL`); GIN for search vectors and JSONB containment; `pg_trgm` for name/phone fuzzy matching.
- **Retention**: `audit_events` 24 months then archive; `notifications` 90 days read; `workflow_runs` 12 months; `activities` kept for the life of the tenant (they are the customer's history). Configured per table in §5.

---

## 4. Tables

Read each block as: columns, then keys and constraints, then the indexes that the actual screens and reports need, then who owns the row.

### 4.1 `tenants`

The organization. Root of isolation; nothing above it except the platform operator.

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `slug` | citext | no | URL and subdomain key, `^[a-z0-9](?:[a-z0-9-]{1,38}[a-z0-9])$` |
| `name` | text | no | Trading name as the customer writes it (Arabic or English) |
| `legal_name` | text | yes | For invoices |
| `industry_code` | text | yes | Free key from the onboarding list (`real_estate`, `services`, …) — a lookup, not a hardcoded enum, because PART 2 requires other industries |
| `country_code` | char(2) | no | ISO 3166-1 alpha-2, default `EG` |
| `default_currency` | char(3) | no | Default `EGP`; used only as a default for new rows |
| `timezone` | text | no | IANA name, default `Africa/Cairo` |
| `locale` | text | no | `ar-EG` default |
| `status` | text | no | `trial` \| `active` \| `suspended` \| `closed` |
| `plan_code` | text | yes | Billing phase; null until BillingModule exists |
| `trial_ends_at` | timestamptz | yes | |
| `settings` | jsonb | no | `'{}'` — tenant-level switches validated by a versioned schema (module toggles, working hours, lead defaults). Not a place for business records |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | Closed tenants only; data purge is a separate, logged job |

Keys: PK `id`; `UNIQUE (slug)`.
Indexes: `UNIQUE (slug)`; `(status) WHERE deleted_at IS NULL`.
Owner: platform. RLS is not applied to this table itself (it is the tenant registry); access is restricted to `crm_platform` and to `crm_app` through a view that exposes only the caller's tenant.

### 4.2 `users`

A person's global identity. One row per human, across all tenants they belong to.

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `email` | citext | no | Login identity |
| `email_verified_at` | timestamptz | yes | Invitation acceptance sets it |
| `password_hash` | text | yes | Argon2id; null for SSO-only or invited-but-not-activated accounts |
| `full_name` | text | no | |
| `phone_e164` | text | yes | `^\+[1-9][0-9]{7,14}$` |
| `avatar_file_id` | uuid | yes | FK `files(id)` — file is tenant-owned, so this is set only from a tenant context and is cleared on membership removal |
| `locale` / `timezone` | text | no | UI defaults |
| `status` | text | no | `invited` \| `active` \| `disabled` |
| `last_login_at` | timestamptz | yes | |
| `failed_login_count` | smallint | no | 0; reset on success, drives lockout |
| `locked_until` | timestamptz | yes | Brute-force protection (PART 13) |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | GDPR-style erasure: anonymize, keep the id for audit references |

Keys: PK `id`; `UNIQUE (email)`; `UNIQUE (phone_e164) WHERE phone_e164 IS NOT NULL`.
Indexes: `UNIQUE (email)`; `(phone_e164)`.
Owner: platform (global identity). No `tenant_id`: the tenant relationship lives in `memberships`, which is what makes multi-organization membership possible.

### 4.3 `memberships`

The tenant ↔ user link and the single source of tenant context. **This is the table the auth guard reads.**

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK; carried in the access token |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `user_id` | uuid | no | FK `users(id)` |
| `role_id` | uuid | no | FK `(tenant_id, id)` → `roles` |
| `status` | text | no | `invited` \| `active` \| `suspended` \| `removed` |
| `job_title` | text | yes | Shown on the employee profile screen |
| `manager_membership_id` | uuid | yes | FK `(tenant_id, id)` → `memberships` (self, same tenant) |
| `invited_by` | uuid | yes | FK `memberships(id)` |
| `invited_at` / `accepted_at` | timestamptz | yes | |
| `last_seen_at` | timestamptz | yes | |
| `created_at` / `updated_at` | timestamptz | no | |

Keys: PK `id`; `UNIQUE (tenant_id, user_id)` — one membership per person per tenant; `UNIQUE (tenant_id, id)` for the composite FKs pointing here; FK `(tenant_id, role_id)` → `roles (tenant_id, id)`; FK `(tenant_id, manager_membership_id)` → `memberships (tenant_id, id)`.
Indexes: `(tenant_id, status)`; `(user_id, status)` — login resolves all memberships of a user; `(tenant_id, manager_membership_id)` — team reports.
Owner: tenant (`tenant_id`), with one documented exception: login lists a user's own memberships before a tenant is known, filtered by `user_id` and `status`.
Retention: removed memberships are kept (never hard-deleted) so history and audit stay attributable; `users.deleted_at` anonymizes the person.

### 4.4 `roles`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `key` | text | no | `company_owner` \| `team_manager` \| `sales` \| `assistant` \| custom slug |
| `name` | text | no | Display name, tenant language |
| `description` | text | yes | |
| `is_system` | boolean | no | `true` for the five seeded roles; they cannot be deleted, only cloned |
| `is_assignable` | boolean | no | `false` for `company_owner` (exactly one owner membership per tenant) |
| `created_at` / `updated_at` | timestamptz | no | |

Keys: PK `id`; `UNIQUE (tenant_id, key)`; `UNIQUE (tenant_id, id)`.
Indexes: `(tenant_id)`.
Owner: tenant. Seeded at tenant creation from the app's five `AppRole` bundles, so the Flutter `AppPermission` enum maps 1:1 to `permissions.key`.

### 4.5 `permissions`

Global catalog of capabilities. Seeded from the app's permission enum, extended by migration only.

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `key` | text | no | `leads.view`, `leads.edit`, `leads.import`, `pipeline.view`, `units.view`, `agenda.view`, `agenda.manage`, `conversations.view`, `conversations.reply`, `conversations.change_stage`, `conversations.assign`, `today.view`, `dashboard.view`, `staff.profile.view`, `reports.view`, `broadcast.send`, `automation.manage`, `ai.manage`, `settings.manage`, `system.console.view`, `onboarding.run` |
| `module` | text | no | `leads`, `pipeline`, `agenda`, `conversations`, `reports`, `settings`, … |
| `description` | text | no | |
| `is_dangerous` | boolean | no | Requires a second confirmation in the UI and is highlighted in the audit log |
| `created_at` | timestamptz | no | |

Keys: PK `id`; `UNIQUE (key)`.
Owner: platform, read-only for tenants. No `tenant_id` — a tenant customizes *which* permissions a role has, never *what* a permission means.

### 4.6 `role_permissions`

| Column | Type | Null | Notes |
|---|---|---|---|
| `tenant_id` | uuid | no | Denormalized from `roles` so RLS applies uniformly |
| `role_id` | uuid | no | FK `(tenant_id, id)` → `roles` |
| `permission_id` | uuid | no | FK `permissions(id)` |
| `granted_by` | uuid | yes | FK `memberships(id)` |
| `created_at` | timestamptz | no | |

Keys: PK `(tenant_id, role_id, permission_id)`; FK `(tenant_id, role_id)` → `roles (tenant_id, id)` ON DELETE CASCADE.
Indexes: PK covers `(tenant_id, role_id)`; `(permission_id)`.
Owner: tenant. Effective permissions are computed per request as the union of the membership's role permissions; there is no per-user override in v1 (add `membership_permission_overrides` only if the user asks for it).

### 4.7 `leads`

The central record of this product: a person who might buy.

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `reference` | text | no | Per-tenant human number, `L-1042` |
| `full_name` | text | no | 1–200 chars |
| `phone_e164` | text | yes | Normalized on write from whatever the salesperson typed |
| `phone_raw` | text | yes | Exactly what was entered, for display |
| `phone_secondary_e164` | text | yes | The second number the lead profile shows |
| `email` | citext | yes | |
| `source` | text | no | `website` \| `whatsapp` \| `facebook` \| `instagram` \| `referral` \| `walk_in` \| `call` \| `import` \| `manual` |
| `source_detail` | text | yes | Campaign, referrer name, page |
| `owner_membership_id` | uuid | yes | FK `(tenant_id, id)` → `memberships`; null = unassigned (the inbox "غير معيّن" tab) |
| `pipeline_id` | uuid | no | FK `(tenant_id, id)` → `pipelines` |
| `stage_id` | uuid | no | FK `(tenant_id, id)` → `pipeline_stages` |
| `stage_entered_at` | timestamptz | no | Drives "days in stage" on the card |
| `status` | text | no | `open` \| `converted` \| `lost` \| `archived` |
| `score` | smallint | yes | 0–100, computed or manual |
| `budget_amount` | numeric(14,2) | yes | The number behind "٤٫٨ مليون" |
| `budget_currency` | char(3) | yes | |
| `requirement` | text | yes | "العميلة بتدور على إيه" — free text in v1, structured fields later |
| `unit_type` | text | yes | `apartment` \| `villa` \| `office` \| `shop` \| `land` \| null |
| `project_name` | text | yes | Which development the customer wants; becomes a `projects` table when the units module lands |
| `lost_reason` | text | yes | One of the seeded reasons or free text |
| `converted_contact_id` | uuid | yes | FK `(tenant_id, id)` → `contacts`, set on conversion |
| `converted_deal_id` | uuid | yes | FK `(tenant_id, id)` → `deals` |
| `last_activity_at` | timestamptz | yes | Denormalized for the "stale leads" list; maintained by trigger on `activities` |
| `created_by` | uuid | yes | FK `memberships(id)` |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | |
| `search_vector` | tsvector | yes | Generated: name + phones + requirement + project, through `app.arabic_normalize()` |

Keys: PK `id`; `UNIQUE (tenant_id, reference)`; FK `(tenant_id, pipeline_id)`, `(tenant_id, stage_id)`, `(tenant_id, owner_membership_id)`, `(tenant_id, converted_contact_id)`, `(tenant_id, converted_deal_id)`; `CHECK (status IN (...))`; `CHECK (score BETWEEN 0 AND 100)`; `CHECK (budget_amount >= 0)`; `CHECK (status <> 'converted' OR converted_contact_id IS NOT NULL)`.
Indexes:
- `(tenant_id, stage_id, stage_entered_at)` — pipeline board columns.
- `(tenant_id, owner_membership_id, last_activity_at DESC) WHERE deleted_at IS NULL` — "my leads", today's follow-ups.
- `(tenant_id, phone_e164) WHERE phone_e164 IS NOT NULL` — duplicate detection on save.
- `GIN (search_vector)` — Arabic/English search.
- `GIN (app.arabic_normalize(full_name) gin_trgm_ops)` — fuzzy duplicates ("محمد" vs "محمّد").
- `(tenant_id, source, created_at DESC)` — source report.
Owner: tenant. Reference generation uses a per-tenant counter table row locked in the same transaction (`tenant_counters`), not `max(reference)+1`.

### 4.8 `contacts`

A confirmed person you do business with. Created by lead conversion, or directly.

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `full_name` | text | no | |
| `first_name` / `last_name` | text | yes | Split for greetings and exports |
| `email` | citext | yes | |
| `phone_e164` | text | yes | |
| `company_id` | uuid | yes | FK `(tenant_id, id)` → `companies` |
| `job_title` | text | yes | |
| `owner_membership_id` | uuid | yes | FK `(tenant_id, id)` → `memberships` |
| `tags` | text[] | no | `'{}'`; GIN indexed |
| `source_lead_id` | uuid | yes | FK `(tenant_id, id)` → `leads`; one-to-one in practice |
| `is_primary_contact` | boolean | no | Per company |
| `created_by` | uuid | yes | FK `memberships(id)` |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | |
| `search_vector` | tsvector | yes | Generated |

Keys: PK `id`; `UNIQUE (tenant_id, source_lead_id) WHERE source_lead_id IS NOT NULL` — a lead converts once; `UNIQUE (tenant_id, company_id, email) WHERE email IS NOT NULL AND deleted_at IS NULL`; FKs as above.
Indexes: `(tenant_id, company_id) WHERE deleted_at IS NULL`; `(tenant_id, owner_membership_id)`; `GIN (tags)`; `GIN (search_vector)`; `(tenant_id, phone_e164)`.
Owner: tenant.

### 4.9 `companies`

The account: a developer, a broker, an employer.

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `name` | text | no | |
| `domain` | citext | yes | `sakna.com` — normalized, no scheme |
| `industry` | text | yes | |
| `size_band` | text | yes | `1-10` \| `11-50` \| `51-200` \| `201+` |
| `phone_e164` | text | yes | |
| `website` | text | yes | Full URL, validated |
| `address_line1` / `address_line2` | text | yes | Real columns, not a JSON blob |
| `city` / `region` / `postal_code` | text | yes | |
| `country_code` | char(2) | yes | |
| `owner_membership_id` | uuid | yes | FK `(tenant_id, id)` → `memberships` |
| `notes_summary` | text | yes | One-line "about" for the list view |
| `created_by` | uuid | yes | FK `memberships(id)` |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | |
| `search_vector` | tsvector | yes | Generated |

Keys: PK `id`; `UNIQUE (tenant_id, domain) WHERE domain IS NOT NULL AND deleted_at IS NULL`; `UNIQUE (tenant_id, lower(name)) WHERE deleted_at IS NULL` (soft uniqueness — merges handled by a merge job, not by allowing two identical rows).
Indexes: `(tenant_id, owner_membership_id)`; `GIN (search_vector)`.
Owner: tenant.

### 4.10 `pipelines`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `name` | text | no | "مسار البيع", "مسار التأجير" |
| `entity_type` | text | no | `lead` \| `deal` |
| `is_default` | boolean | no | Exactly one per `(tenant_id, entity_type)` |
| `is_active` | boolean | no | Inactive pipelines are hidden from the board but keep their rows |
| `position` | smallint | no | Tab order |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | Only when empty; otherwise `is_active = false` |

Keys: PK `id`; `UNIQUE (tenant_id, id)`; `UNIQUE (tenant_id, name)`; `UNIQUE (tenant_id, entity_type) WHERE is_default` — the partial unique index is what makes "one default" a database fact.
Indexes: `(tenant_id, entity_type, position)`.
Owner: tenant. Default seeded on tenant creation: `leads` pipeline with the four stages the app already shows (جديد، تم التواصل، معاينة، تفاوض) plus `won`/`lost`.

### 4.11 `pipeline_stages`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `pipeline_id` | uuid | no | FK `(tenant_id, id)` → `pipelines` |
| `key` | text | no | Stable slug used by automation and reports |
| `name` | text | no | Tenant-editable label |
| `position` | smallint | no | Board order; `UNIQUE (pipeline_id, position) DEFERRABLE INITIALLY DEFERRED` so a reorder can swap two rows in one transaction |
| `category` | text | no | `open` \| `won` \| `lost` — reports and forecasts depend on this, not on the label |
| `probability` | smallint | no | 0–100, default by category |
| `sla_hours` | integer | yes | "days in stage" turns red past this |
| `is_active` | boolean | no | Archived stages stay for history |
| `created_at` / `updated_at` | timestamptz | no | |

Keys: PK `id`; `UNIQUE (tenant_id, id)`; `UNIQUE (tenant_id, pipeline_id, key)`; `UNIQUE (pipeline_id, position) DEFERRABLE`; `CHECK (probability BETWEEN 0 AND 100)`; `CHECK (category IN ('open','won','lost'))`.
Indexes: `(tenant_id, pipeline_id, position)`.
Owner: tenant.

### 4.12 `deals`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `reference` | text | no | `D-2071` |
| `title` | text | no | "شقة ٣ غرف — التجمع" |
| `pipeline_id` | uuid | no | FK `(tenant_id, id)` → `pipelines` |
| `stage_id` | uuid | no | FK `(tenant_id, id)` → `pipeline_stages` |
| `stage_entered_at` | timestamptz | no | |
| `amount` | numeric(14,2) | yes | |
| `currency` | char(3) | no | |
| `probability` | smallint | no | Copied from the stage, overridable |
| `expected_close_date` | date | yes | |
| `status` | text | no | `open` \| `won` \| `lost` |
| `owner_membership_id` | uuid | yes | FK `(tenant_id, id)` → `memberships` |
| `company_id` | uuid | yes | FK `(tenant_id, id)` → `companies` |
| `primary_contact_id` | uuid | yes | FK `(tenant_id, id)` → `contacts` |
| `lead_id` | uuid | yes | FK `(tenant_id, id)` → `leads` |
| `lost_reason` | text | yes | |
| `won_at` / `lost_at` / `closed_at` | timestamptz | yes | |
| `created_by` | uuid | yes | FK `memberships(id)` |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | |

Keys: PK `id`; `UNIQUE (tenant_id, reference)`; FKs as above; `CHECK (status <> 'won' OR won_at IS NOT NULL)`; `CHECK (status <> 'lost' OR lost_at IS NOT NULL)`; `CHECK (probability BETWEEN 0 AND 100)`.
Indexes: `(tenant_id, stage_id, expected_close_date)`; `(tenant_id, owner_membership_id, status)`; `(tenant_id, company_id)`; `(tenant_id, expected_close_date) WHERE status = 'open'` — forecast.
Owner: tenant. Deals and leads share the pipeline vocabulary but not the table: a lead is pre-qualification, a deal is money on a date, and merging them would force nullable columns onto both.

### 4.13 `activities`

The interaction timeline. Append-only: a call happened, and that fact does not get edited later. This is what the lead profile's "سجل التواصل" renders and what `leads.last_activity_at` derives from.

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `type` | text | no | `call` \| `whatsapp` \| `sms` \| `email` \| `meeting` \| `viewing` \| `note` \| `stage_change` \| `assignment` \| `system` |
| `subject` | text | yes | Short line for the timeline |
| `body` | text | yes | What was said or noted |
| `direction` | text | yes | `inbound` \| `outbound` \| `internal` |
| `outcome` | text | yes | `answered` \| `no_answer` \| `busy` \| `wrong_number` \| `interested` \| `not_interested` \| `postponed` \| `attended` \| `no_show` \| `completed` |
| `duration_seconds` | integer | yes | Calls only |
| `occurred_at` | timestamptz | no | When it happened (may differ from `created_at` for backfilled imports) |
| `lead_id` | uuid | yes | FK `(tenant_id, id)` → `leads` |
| `contact_id` | uuid | yes | FK `(tenant_id, id)` → `contacts` |
| `company_id` | uuid | yes | FK `(tenant_id, id)` → `companies` |
| `deal_id` | uuid | yes | FK `(tenant_id, id)` → `deals` |
| `task_id` | uuid | yes | FK `(tenant_id, id)` → `tasks`; set when a task is completed |
| `owner_membership_id` | uuid | no | FK `(tenant_id, id)` → `memberships` — who did it |
| `created_by` | uuid | yes | FK `memberships(id)`; differs from owner for logged-by-manager |
| `source` | text | no | `manual` \| `whatsapp` \| `import` \| `workflow` \| `api` |
| `external_ref` | text | yes | Provider message/call id, unique per tenant+source when present |
| `metadata` | jsonb | no | `'{}'` — provider ids, media refs. Never the record itself |
| `created_at` | timestamptz | no | |

Keys: PK `id`; `CHECK (num_nonnulls(lead_id, contact_id, company_id, deal_id, task_id) >= 1)` — an activity must be attached to something; `UNIQUE (tenant_id, source, external_ref) WHERE external_ref IS NOT NULL` — idempotent webhook ingestion.
Indexes: `(tenant_id, lead_id, occurred_at DESC)`; `(tenant_id, contact_id, occurred_at DESC)`; `(tenant_id, owner_membership_id, occurred_at DESC)` — productivity report; `(tenant_id, type, occurred_at DESC)`.
Owner: tenant. No soft delete; corrections are new rows plus an audit event. Retention: life of tenant (it is their history).

### 4.14 `tasks`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `title` | text | no | |
| `description` | text | yes | |
| `type` | text | no | `task` \| `call` \| `follow_up` \| `meeting` \| `viewing` — matches the Today screen filters |
| `status` | text | no | `open` \| `in_progress` \| `done` \| `cancelled` |
| `priority` | text | no | `low` \| `normal` \| `high` \| `urgent` |
| `due_at` | timestamptz | yes | |
| `remind_at` | timestamptz | yes | Feeds the reminder job |
| `completed_at` | timestamptz | yes | |
| `assigned_membership_id` | uuid | no | FK `(tenant_id, id)` → `memberships` |
| `created_by` | uuid | yes | FK `memberships(id)` |
| `lead_id` / `contact_id` / `company_id` / `deal_id` | uuid | yes | Same composite FKs as `activities` |
| `parent_task_id` | uuid | yes | FK `(tenant_id, id)` → `tasks` (checklists) |
| `recurrence_rule` | text | yes | iCalendar RRULE; null for one-offs |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | |

Keys: PK `id`; `CHECK (status <> 'done' OR completed_at IS NOT NULL)`; `CHECK (num_nonnulls(lead_id, contact_id, company_id, deal_id) <= 1)` — a task belongs to one record, which keeps the Today query simple.
Indexes: `(tenant_id, assigned_membership_id, status, due_at)` — "شغل النهارده" and overdue counts; `(tenant_id, due_at) WHERE status IN ('open','in_progress') AND deleted_at IS NULL` — the reminder scan; `(tenant_id, lead_id)`.
Owner: tenant.

### 4.15 `notes`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `body` | text | no | |
| `visibility` | text | no | `team` \| `private` |
| `is_pinned` | boolean | no | Pinned notes sit at the top of the profile |
| `author_membership_id` | uuid | no | FK `(tenant_id, id)` → `memberships` |
| `lead_id` / `contact_id` / `company_id` / `deal_id` | uuid | yes | Composite FKs |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | |

Keys: PK `id`; `CHECK (num_nonnulls(lead_id, contact_id, company_id, deal_id) = 1)`.
Indexes: `(tenant_id, lead_id, created_at DESC) WHERE deleted_at IS NULL`; `(tenant_id, author_membership_id)`.
Owner: tenant. `private` notes are filtered by the service layer to the author; RLS cannot express "unless author" without a second policy, so it is added as an explicit policy on this table only.

### 4.16 `custom_fields`

Per-tenant field definitions (PART 5's customization engine).

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `entity_type` | text | no | `lead` \| `contact` \| `company` \| `deal` \| `task` |
| `key` | text | no | Machine name, `^[a-z][a-z0-9_]{1,40}$` |
| `label_ar` | text | no | Shown in the app |
| `label_en` | text | yes | For exports and the web app |
| `data_type` | text | no | `text` \| `long_text` \| `number` \| `decimal` \| `boolean` \| `date` \| `datetime` \| `email` \| `phone` \| `url` \| `single_select` \| `multi_select` \| `relationship` |
| `options` | jsonb | yes | Required for select types: `[{"key":"a","label_ar":"…","label_en":"…"}]`, validated in code |
| `relationship_entity` | text | yes | Required when `data_type = 'relationship'` |
| `is_required` | boolean | no | Enforced by the service layer on write (and by a trigger-free `CHECK` only where the value table can express it) |
| `is_unique` | boolean | no | Enforced by a partial unique index on the value table |
| `default_value` | jsonb | yes | Typed per `data_type` |
| `position` | smallint | no | Form order |
| `is_active` | boolean | no | Deactivated fields keep their values but leave the forms |
| `created_by` | uuid | yes | FK `memberships(id)` |
| `created_at` / `updated_at` | timestamptz | no | |

Keys: PK `id`; `UNIQUE (tenant_id, id)`; `UNIQUE (tenant_id, entity_type, key)`; `CHECK (data_type IN (...))`; `CHECK (data_type NOT IN ('single_select','multi_select') OR options IS NOT NULL)`.
Indexes: `(tenant_id, entity_type, position)`.
Owner: tenant. Deleting a field is a soft `is_active = false`; a hard delete requires an explicit purge job that reports how many values it destroys.

### 4.17 `custom_field_values`

One row per field per record, typed columns instead of a JSON bag, so that filtering, sorting and unique constraints are real.

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `custom_field_id` | uuid | no | FK `(tenant_id, id)` → `custom_fields` |
| `entity_type` | text | no | Denormalized from the field so the value table can be indexed per entity |
| `entity_id` | uuid | no | Id of the lead/contact/company/deal/task |
| `value_text` | text | yes | `text`, `long_text`, `email`, `phone`, `url`, and select keys |
| `value_number` | numeric(18,4) | yes | `number`, `decimal` |
| `value_boolean` | boolean | yes | `boolean` |
| `value_date` | date | yes | `date` |
| `value_timestamptz` | timestamptz | yes | `datetime` |
| `value_jsonb` | jsonb | yes | `multi_select` arrays and `relationship` id lists only |
| `created_at` / `updated_at` | timestamptz | no | |

Keys: PK `id`; `UNIQUE (tenant_id, custom_field_id, entity_id)` — one value per field per record; `CHECK (num_nonnulls(value_text, value_number, value_boolean, value_date, value_timestamptz, value_jsonb) = 1)` — exactly one typed value, so a row can never hold two contradicting answers.
Indexes: `(tenant_id, entity_type, entity_id)` — load all custom values for a record; `(tenant_id, custom_field_id, value_text)`, `(tenant_id, custom_field_id, value_number)`, `(tenant_id, custom_field_id, value_date)` — filter and sort by a custom field; `GIN (value_jsonb)` for multi-select containment; `UNIQUE (tenant_id, custom_field_id, value_text) WHERE custom_field_id IN (unique fields)` is implemented as a partial index created per unique field by the service, or a single `UNIQUE (tenant_id, custom_field_id, value_text) WHERE value_text IS NOT NULL` plus a trigger-free check in code — decided in the migration, see §7.
Owner: tenant. No FK to the five entity tables (a value row cannot have five nullable parents): integrity is kept by the service layer plus a weekly orphan sweep job that reports counts before deleting.

### 4.18 `workflows`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `name` | text | no | |
| `entity_type` | text | no | `lead` \| `deal` \| `task` \| `activity` |
| `trigger_type` | text | no | `record_created` \| `record_updated` \| `stage_changed` \| `field_changed` \| `schedule` \| `inactivity` \| `inbound_message` |
| `trigger_config` | jsonb | no | Validated per trigger type (e.g. `{"field":"stage_id","to":["…"]}`) |
| `conditions` | jsonb | no | `'{}'` — a small validated AST (`all`/`any` + `field`/`op`/`value`) |
| `actions` | jsonb | no | Array of validated actions: `assign`, `set_stage`, `create_task`, `notify`, `send_template`, `webhook` |
| `is_active` | boolean | no | |
| `max_runs_per_record` | smallint | yes | Loop guard |
| `created_by` | uuid | yes | FK `memberships(id)` |
| `created_at` / `updated_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | |

Keys: PK `id`; `UNIQUE (tenant_id, id)`; `UNIQUE (tenant_id, name)`; `CHECK (trigger_type IN (...))`.
Indexes: `(tenant_id, entity_type, trigger_type) WHERE is_active AND deleted_at IS NULL` — the dispatcher's lookup.
Owner: tenant. `trigger_config`, `conditions` and `actions` are JSON because their shape differs per type, but each shape has a Zod schema, a version field, and a migration path; the API rejects anything that does not parse.

### 4.19 `workflow_runs`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `workflow_id` | uuid | no | FK `(tenant_id, id)` → `workflows` |
| `entity_type` | text | no | |
| `entity_id` | uuid | no | |
| `status` | text | no | `queued` \| `running` \| `succeeded` \| `failed` \| `skipped` \| `cancelled` |
| `attempt` | smallint | no | 1-based; drives exponential backoff |
| `trigger_event_key` | text | no | Deterministic key (e.g. `lead:…:stage_changed:<from>:<to>:<ts bucket>`) |
| `snapshot` | jsonb | no | The record state that triggered it — the audit trail of *why* it ran |
| `started_at` / `finished_at` | timestamptz | yes | |
| `error_code` | text | yes | |
| `error_message` | text | yes | Truncated, never contains customer PII beyond the record id |
| `created_at` | timestamptz | no | |

Keys: PK `id`; `UNIQUE (tenant_id, workflow_id, trigger_event_key)` — idempotent dispatch, so a retried queue message cannot run a workflow twice.
Indexes: `(tenant_id, workflow_id, created_at DESC)`; `(tenant_id, status, created_at) WHERE status IN ('queued','running','failed')` — the dead-letter view.
Owner: tenant. Retention 12 months, then archived; failures kept longer for support.

### 4.20 `notifications`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `recipient_membership_id` | uuid | no | FK `(tenant_id, id)` → `memberships` |
| `type` | text | no | `task_due` \| `lead_assigned` \| `stage_changed` \| `mention` \| `workflow_failed` \| `import_finished` \| `system` |
| `title` | text | no | |
| `body` | text | yes | |
| `entity_type` / `entity_id` | text / uuid | yes | Deep-link target |
| `channel` | text | no | `in_app` \| `email` \| `push` \| `whatsapp` |
| `status` | text | no | `unread` \| `read` \| `archived` |
| `read_at` | timestamptz | yes | |
| `dedupe_key` | text | yes | Prevents the same reminder firing twice |
| `created_at` | timestamptz | no | |

Keys: PK `id`; `UNIQUE (tenant_id, recipient_membership_id, dedupe_key) WHERE dedupe_key IS NOT NULL`.
Indexes: `(tenant_id, recipient_membership_id, status, created_at DESC)` — the bell; `(tenant_id, created_at) WHERE status = 'unread'`.
Owner: tenant. Retention: read notifications 90 days.

### 4.21 `files`

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK |
| `tenant_id` | uuid | no | FK `tenants(id)` |
| `storage_key` | text | no | Object path: `<tenant_id>/<yyyy>/<mm>/<uuid>.<ext>` — the tenant prefix is what makes bucket policies possible later |
| `original_name` | text | no | As uploaded, sanitized |
| `mime_type` | text | no | Verified from bytes, not from the client header |
| `byte_size` | bigint | no | `CHECK (byte_size > 0 AND byte_size <= 26214400)` — 25 MB cap |
| `checksum_sha256` | char(64) | no | Dedupe and integrity |
| `entity_type` / `entity_id` | text / uuid | yes | Attachment target |
| `visibility` | text | no | `tenant` \| `private` |
| `scan_status` | text | no | `pending` \| `clean` \| `infected` \| `failed` — downloads blocked until `clean` |
| `uploaded_by` | uuid | no | FK `memberships(id)` |
| `created_at` | timestamptz | no | |
| `deleted_at` | timestamptz | yes | Soft delete keeps the object until the purge job |

Keys: PK `id`; `UNIQUE (tenant_id, storage_key)`; `UNIQUE (tenant_id, checksum_sha256, byte_size)` — dedupe within a tenant only, never across tenants.
Indexes: `(tenant_id, entity_type, entity_id) WHERE deleted_at IS NULL`.
Owner: tenant. The bucket policy also requires the `<tenant_id>/` prefix, and download URLs are short-lived signed links issued after a permission check.

### 4.22 `audit_events`

Append-only. The app role has `INSERT` and `SELECT` only.

| Column | Type | Null | Notes |
|---|---|---|---|
| `id` | uuid | no | PK (partitioned by `created_at`) |
| `tenant_id` | uuid | yes | Null only for platform-level events (login to console, migration run) |
| `actor_user_id` | uuid | yes | |
| `actor_membership_id` | uuid | yes | Null for platform events |
| `actor_kind` | text | no | `user` \| `system` \| `platform_admin` \| `workflow` |
| `action` | text | no | `lead.create`, `lead.stage_change`, `membership.role_change`, `auth.login_failed`, `export.download`, … |
| `entity_type` / `entity_id` | text / uuid | yes | |
| `before` | jsonb | yes | Changed fields only, secrets redacted |
| `after` | jsonb | yes | |
| `changed_fields` | text[] | yes | |
| `request_id` | text | yes | Correlates with logs and traces |
| `ip` | inet | yes | |
| `user_agent` | text | yes | |
| `created_at` | timestamptz | no | Partition key |

Keys: PK `(id, created_at)`; monthly `RANGE` partitions on `created_at`.
Indexes: `(tenant_id, created_at DESC)`; `(tenant_id, entity_type, entity_id, created_at DESC)`; `(tenant_id, action, created_at DESC)`; `(actor_membership_id, created_at DESC)`.
Owner: tenant rows carry `tenant_id` and are RLS-protected like any other table. `REVOKE UPDATE, DELETE ON audit_events FROM crm_app`. Retention 24 months, then exported to cold storage per tenant and dropped by partition.

---

## 5. Relationship map

```mermaid
erDiagram
  tenants ||--o{ memberships : "employs"
  users   ||--o{ memberships : "belongs to"
  roles   ||--o{ memberships : "granted to"
  roles   ||--o{ role_permissions : "grants"
  permissions ||--o{ role_permissions : "in"
  tenants ||--o{ pipelines : "configures"
  pipelines ||--o{ pipeline_stages : "has"
  pipelines ||--o{ leads : "routes"
  pipeline_stages ||--o{ leads : "current stage"
  pipelines ||--o{ deals : "routes"
  pipeline_stages ||--o{ deals : "current stage"
  memberships ||--o{ leads : "owns"
  memberships ||--o{ deals : "owns"
  companies ||--o{ contacts : "employs"
  companies ||--o{ deals : "buys"
  contacts  ||--o{ deals : "primary contact"
  leads ||--o| contacts : "converts to"
  leads ||--o{ deals : "converts to"
  leads ||--o{ activities : "logs"
  contacts ||--o{ activities : "logs"
  deals ||--o{ activities : "logs"
  memberships ||--o{ activities : "performs"
  memberships ||--o{ tasks : "assigned"
  tasks ||--o{ activities : "completes into"
  leads ||--o{ notes : "has"
  contacts ||--o{ notes : "has"
  deals ||--o{ notes : "has"
  tenants ||--o{ custom_fields : "defines"
  custom_fields ||--o{ custom_field_values : "valued in"
  tenants ||--o{ workflows : "automates"
  workflows ||--o{ workflow_runs : "executes"
  memberships ||--o{ notifications : "receives"
  tenants ||--o{ files : "stores"
  tenants ||--o{ audit_events : "audited"
```

Cardinality notes: `leads → contacts` and `leads → deals` are optional one-to-one at conversion, enforced by the unique index on `contacts.source_lead_id`; a lead may convert to one deal directly or through a contact, and re-opening a lost lead creates a new deal rather than editing the old one.

---

## 6. Tables this ERD deliberately leaves for later phases

Named here so nothing is silently missing, and so the reviewer can see the boundary of what is being approved today. None of these is part of the approval.

| Table | Phase | Why it is not in v1 |
|---|---|---|
| `sessions` | Phase 4 (auth) | Refresh-token families, rotation, device list. Design depends on the token strategy chosen with the auth module. |
| `invitations` | Phase 4 | Email invitation tokens with expiry and single use; belongs with the auth flow. |
| `pipeline_stage_transitions` | Phase 5 | PART 6 asks for stage transition history. It can start as `activities` rows of type `stage_change`; a dedicated table is added when stage-time analytics are built. |
| `tenant_counters` | Phase 4 | Per-tenant sequence for `L-1042` references; a five-column internal table. |
| `saved_views` | Phase 6 | PART 5 item 11 (custom filters and saved views). |
| `projects`, `units` | Phase 5, pending a decision | The app already shows "الوحدات" and unit matching, but the prompt's table list does not include them. See question 2 below. |
| `conversations`, `messages` | Phase 6 | WhatsApp threads; `activities` holds a summary line until the real channel integration exists. |
| `targets` | Phase 6 | Monthly goals from onboarding; a reporting concern, not core CRM. |
| `plans`, `subscriptions`, `invoices` | Phase 6 | Billing module; `tenants.plan_code` is a placeholder only. |

---

## 7. Questions for the user before implementation

1. **Lead vs deal.** I kept them as two tables (a lead is a person you are qualifying, a deal is an amount with a close date). The app's board is currently a *lead* pipeline. Should the board stay on leads, or move to deals once a lead is qualified? This changes what the "البورد" screen reads.
2. **Units and projects.** The app has unit matching and projects; the prompt's table list does not. Should `projects` and `units` be designed now as first-class tables (with lead requirements matched against them), or stay as text on the lead until the units module is built?
3. **Tenant deletion.** I assumed: closed tenant keeps read-only data for 30 days, then a logged purge. Is 30 days right, or should it be export-then-delete immediately?
4. **Currency.** One currency per tenant (default EGP), or real multi-currency deals from day one? Multi-currency needs an FX rate table and a reporting currency.
5. **Per-user permission overrides.** v1 grants permissions only through roles. Is a per-user exception (e.g. one salesperson allowed to import) needed?
6. **Duplicate leads.** Block the save, or warn and allow? I designed for warn + merge tool, because blocking frustrates salespeople on shared phone numbers.
7. **Audit retention.** 24 months assumed. Any legal requirement to keep longer?
8. **File size cap.** 25 MB per file assumed (contracts, brochures, unit photos).

---

## 8. Migration order (dependency order for the NestJS phase)

1. `tenants`, `users`, `permissions`
2. `roles`, `role_permissions`, `memberships`
3. `pipelines`, `pipeline_stages`
4. `companies`, `contacts`, `leads`
5. `deals`
6. `activities`, `tasks`, `notes`
7. `custom_fields`, `custom_field_values`
8. `workflows`, `workflow_runs`
9. `notifications`, `files`
10. `audit_events` (partitioned) + RLS sweep + isolation test suite

Each step ships as a versioned migration with a tested down path, and step 10 cannot be skipped: the isolation tests are the gate for PART 18.

---

## 9. What "reviewed" means here

Approve or change, in this order:

1. §1 decisions (especially tenancy model and soft-delete policy).
2. §2 isolation: application layer + RLS, and the composite-FK trick.
3. §4 per-table columns and constraints.
4. §7 the eight open questions.

Once approved, the ERD becomes `docs/DATABASE_DESIGN.md` (PART 19) and the NestJS skeleton starts with migrations 1–3 only.
