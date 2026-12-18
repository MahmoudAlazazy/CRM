# Phase report — server tier

## 1. What was delivered

A working NestJS 11 + PostgreSQL 17 server, modular monolith, in `crm-server/`:

- **Data layer.** Prisma schema + one migration, 13 tables, composite tenant foreign
  keys, partial unique indexes and CHECK constraints written in raw SQL.
- **Auth.** Email + password (Argon2id), access JWT (15 min) + opaque refresh token
  (30 days) with rotation and replay detection, logout, logout-all, change-password,
  invitation acceptance, per-request session and membership revalidation.
- **Tenancy.** Organization from the token only; a Prisma extension refuses any query on
  tenant data that does not name its organization; composite `(organization_id, id)`
  foreign keys make a cross-tenant reference impossible in the database.
- **RBAC.** 29 permission keys, four role bundles, `@RequirePermissions()` on every route,
  server-side guard. Platform owner is a user flag that unlocks platform endpoints only.
- **Domain endpoints.** Organizations, users and invitations, leads, customers, pipelines
  and stages, activities, notes, audit log — paginated, validated, uniform error envelope.
- **Ops.** Swagger at `/api/docs`, `/api/v1/health`, seed with three organizations, an
  audit trail written by every mutating service.
- **Tests.** 59 integration tests over 5 suites, run against a real PostgreSQL database.

52 endpoints. Full list with the permission each one requires: `docs/API.md`.

## 2. Verification (actually run, not claimed)

```
$ npm run migrate:deploy     # clean database
All migrations have been successfully applied.

$ npm run seed
Seed complete.
  Organizations: Sakna Real Estate, Nile Estates, Sakna Platform
  Demo company: 12 leads, 6 customers, 8 activities, 6 notes
  Accounts (the seed prints the development password it generated):

$ npm run build && npm run lint     # nest build + tsc --noEmit: clean

$ node dist/main.js
GET /api/v1/health          -> {"status":"ok","database":"up"}
GET /api/docs-json          -> 33 documented paths
POST /api/v1/auth/login     -> 200, token pair + permission bundle
GET /api/v1/leads?limit=3   -> {"total":12,...}
GET /api/v1/organizations/current -> {"members":4,"leads":12,"customers":6,"openActivities":7}
```

## 3. Test output

```
$ npm test

PASS test/auth.spec.ts
PASS test/tenant-isolation.spec.ts
PASS test/leads.spec.ts
PASS test/rbac.spec.ts
PASS test/validation.spec.ts

Test Suites: 5 passed, 5 total
Tests:       59 passed, 59 total
Snapshots:   0 total
Time:        14.027 s
```

Per-test names are in `docs/test-output.txt`. Coverage by risk:

| Suite | Tests | What it proves |
|---|---|---|
| `auth.spec.ts` | 15 | Argon2id hash stored (not plaintext); wrong password and unknown email answer identically; token rotation; replay of a rotated refresh token revokes the whole family; logout kills the access token immediately; logout-all; change-password revokes other sessions; full invitation flow; suspension stops the next request; last owner cannot be removed |
| `rbac.spec.ts` | 10 | The per-role matrix end to end: settings for owner + manager, role changes and audit for owner only, sales cannot delete, assistant read-only on leads, manager cannot grant owner, platform endpoints only with the flag and no tenant data with it |
| `tenant-isolation.spec.ts` | 12 | A user of org A reading, updating, deleting, moving, converting org B's lead gets 404; lists contain only own rows; cross-org stage/owner/parent ids refused; users and stages isolated; audit isolated; `organizationId` in body or query rejected; **composite FK blocks a direct cross-tenant write**; **unscoped Prisma query throws before SQL** |
| `validation.spec.ts` | 9 | Uniform error envelope, required fields, formats, enums, bounds, unknown properties rejected, pagination bounds, malformed path ids |
| `leads.spec.ts` | 13 | Defaults (stage, owner, currency), phone normalisation, duplicate phone 409, counters, update, pagination meta, filters, conversion (once only), soft delete frees the phone, activity lifecycle and overdue filter, note parent rule, customer CRUD, stage/lead count consistency |

## 4. Schema decisions (the ERD's open questions)

Full reasoning in `docs/SCHEMA_DECISIONS.md`.

| # | Decision | Why |
|---|---|---|
| D-01 | Board on leads; no separate deal table; lead status derived from stage kind | the client moves leads between stages; one object, one position |
| D-02 | Single currency per organization, currency stored on the lead | correct totals without an FX table; additive later |
| D-03 | Phone is the lead identity; unique per organization among live rows; 409 on duplicate | same person arrives from several channels |
| D-04 | Soft delete everywhere; partial unique indexes exclude deleted rows | keep the history that explains a lead |
| D-05 | Ownership references a membership, not a user | assignment itself becomes tenant-scoped |
| D-06 | Composite `(organization_id, id)` foreign keys on all tenant data | the database refuses cross-tenant references |
| D-07 | Platform owner is a user flag, not a membership role | the audited one-tap escalation cannot recur |
| D-08 | Roles are a fixed enum in phase 1; permission keys are strings | four known roles now; data-driven roles are an additive change |
| D-09 | Invitations: hashed single-use token, 7-day expiry | a leaked database does not hand out seats |
| D-10 | Session per login, rotation family, replay burns the chain | short access tokens + detectable theft |
| D-11 | Activity may stand alone; note must have exactly one parent | CHECK constraints, not service discipline |
| D-12 | Stages carry kind (OPEN/WON/LOST) and probability; default board per organization | a new organization can create a lead immediately |
| D-13 | Page/limit pagination, max 100 | matches the client's table UI; cursor is additive |
| D-14 | Server-written audit trail, owner-only read | the audited client faked this screen |
| D-15 | UUID keys, snake_case, timestamptz, DB enums for closed sets | consistency |

## 5. Security properties, and how each is enforced

1. No plaintext credentials anywhere: Argon2id hashes, hashed refresh tokens, hashed
   invitation tokens. Verified by a test that reads the stored row.
2. Credentials are never echoed: login answers `Invalid email or password` for both a
   wrong password and an unknown email, and does the same Argon2 work either way.
3. Authorization is server-side: the role comes from the membership row re-read on every
   request, never from a client claim. Changing a role or suspending a member takes effect
   on the next request.
4. Tenant isolation has three independent layers: token-derived organization, a query
   guard that refuses unscoped queries, and composite foreign keys in PostgreSQL.
5. Input is validated and unknown properties are rejected, so `organizationId` cannot be
   smuggled in a body; the query string is validated the same way.
6. Login and refresh are rate-limited per IP (in-process, configurable, disabled in tests).
7. Helmet security headers; CORS restricted to configured origins.
8. Every mutation writes an audit row with actor, entity and IP.

## 6. What is still missing

Out of scope for this phase (deliberately):

- **Flutter wiring.** The client is untouched, as instructed. It still reads mock data;
  the API is ready for it.
- **Mail transport.** Invitations return the token in the response instead of emailing it.
  One integration point, in `UsersService.invite`.

Not built yet, in the order I would take them:

1. **Custom roles and per-user permissions** (needs `roles` / `role_permissions` tables and
   a management API; the permission keys are already strings).
2. **The rest of the ERD**: projects, units, campaigns, documents, custom fields, reports.
   Phase 1 covered the four aggregates the workflows need.
3. **Reports and analytics endpoints** — the 14 report screens still have no data source.
4. **Cursor pagination + indexes tuned on real query plans** for the 100k-row targets; the
   current list queries are correct but unmeasured at volume.
5. **Refresh-token device list, MFA, password reset** — the session table already holds
   IP and user agent, so a device list is a read endpoint.
6. **Database-level RLS** as a fourth isolation layer. Phase 1 uses the query guard plus
   composite FKs; RLS needs a per-request transaction and a non-owner database role, which
   is worth doing before a multi-tenant production launch, not before the client is wired.
7. **CI** (`npm run lint && npm test` on a Postgres service container) and a Dockerfile.
   `docker-compose.yml` today only starts the database.
8. **Concurrency**: last-write-wins today; no ETag/`If-Match` or optimistic version column.
9. **Full-text search** — `q` uses `ILIKE`; fine at seed scale, needs a trigram or tsvector
   index at volume.
10. **WhatsApp / email / calls** integration behind activities, and file attachments.

## 7. One caveat about the ERD

This environment has no read access to the private repository: the GitHub integration
returns repository metadata but no file contents, and `git clone` has no credentials. The
schema was therefore built from the audit's description of the ERD (its table list and
isolation model) plus this phase's scope, not from `docs/erd.md` itself.

The mapping is one-to-one in substance (organization ↔ `company`, membership ↔
`membership`, lead, customer, pipeline, stage, activity, audit), and renaming a table to
match the document is a mechanical migration. What should be reconciled with the actual
file before the Flutter wiring starts: the exact table and column names, and any
additional constraints the ERD specifies that the audit did not summarise.
