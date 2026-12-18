# Schema decisions

`docs/erd.md` in the Flutter repository is a design draft with open questions
(`docs/KNOWN_ISSUES.md` §3 lists them as D-01…D-08). This phase had to answer them to
write a migration. Every answer below is applied consistently in `prisma/schema.prisma`,
the migration and the services.

## D-01 — The board is on leads, not on a separate "deal"

**Decision.** One pipeline position per lead. There is no `deal`/`opportunity` table.

**Why.** The Flutter pipeline screen moves a lead between stages, and the product has no
second object to move. A separate opportunity table would force every screen and every
count to join two tables to answer "where is this lead on the board". When the product
grows a real opportunity object (multiple deals per customer), it can be added beside
leads without changing this one.

**Consequence.** A lead carries `stage_id`; a lead's status is *derived* from the stage
kind (`OPEN`, `WON`, `LOST`) instead of being stored twice, so the two can never disagree.

## D-02 — Money is single-currency per organization

**Decision.** `organizations.currency` is the default; `leads.value_amount`
(`numeric(14,2)`) and `leads.currency` store the amount with the currency it was quoted
in. A lead value always carries a currency (database CHECK).

**Why.** A single currency keeps reporting and pipeline totals correct without an FX
table. Keeping the currency on the row means a multi-currency organization can be added
later by relaxing the default, not by rewriting history.

**Deferred.** FX rates, multi-currency pipeline totals and per-currency reporting.

## D-03 — A phone number is the lead identity

**Decision.** One live lead per `(organization_id, phone)`. A duplicate answers `409`.
Soft-deleted rows are excluded, so the same number can be re-entered after a deletion.

**Why.** In this market the same person arrives from WhatsApp, a walk-in and a Facebook
form; without a uniqueness rule the team calls the same person three times. Phone (not
email) is the field the sales team actually has for everyone.

**Deferred.** Merge workflow for duplicates that legitimately exist (two people sharing a
family number). Phase 1 refuses the duplicate and tells the user which lead holds it.

## D-04 — Soft delete everywhere

**Decision.** `deleted_at` on leads, customers, activities and notes. Lists and reads
filter it out; the partial unique indexes on phone numbers exclude deleted rows.

**Why.** A CRM that hard-deletes a lead loses the activity history that explains it.
Nothing in the client can undo a delete today, so the server keeps the row and hides it.

**Deferred.** A restore endpoint and a retention policy that purges old soft-deleted rows.

## D-05 — Ownership points at a membership, not a user

**Decision.** `owner_membership_id`, `created_by_membership_id`, `author_membership_id`
reference `memberships`, not `users`. A user is a global identity that may belong to
several organizations; a membership is that person's seat in one organization.

**Why.** Assigning a lead to a bare user id allows a lead in organization A to be owned
by somebody who is not in organization A at all. Pointing at the membership makes the
assignment itself tenant-scoped.

## D-06 — Tenant integrity is enforced by the database

**Decision.** Every tenant-owned table has `organization_id` and a unique
`(organization_id, id)`. Every foreign key that points at tenant-owned data is a
composite `(organization_id, …)` key.

**Why.** Application code can have a bug; a composite foreign key cannot be argued with.
A lead cannot reference a stage, an owner or a creator from another organization even
through a direct SQL write. The test suite proves this by attempting the write.

## D-07 — "Platform owner" is a user flag, not a membership role

**Decision.** `users.is_platform_owner` adds the `platform.*` permissions on top of the
person's organization role. It grants no tenant data.

**Why.** The audited client lets any user switch to the platform-owner role with one tap,
which is the single worst authorization finding in the audit. Modelling platform access
as a flag that only unlocks platform endpoints means a platform owner still cannot read a
customer of a company they do not belong to — and the test suite asserts exactly that.

## D-08 — Roles are a fixed enum in phase 1

**Decision.** `Role` is a Postgres enum: `OWNER`, `TEAM_MANAGER`, `SALES`, `ASSISTANT`.
Permission keys are stable strings (`leads.create`, `billing.manage`, …) mapped to role
bundles in `src/modules/auth/permissions.ts`.

**Why.** The product has four roles and a permission split that the brief already fixed.
A role/permission table pair (`roles`, `role_permissions`) is the right end state, but it
adds a join to every authorization decision and a management API that has no screen yet.
Because the permission keys are strings and not an enum in the database, the migration to
data-driven roles is additive.

**Deferred.** Custom roles per organization, per-user permission overrides.

## D-09 — Invitations are single-use, hashed tokens

**Decision.** An invitation stores a SHA-256 hash of a random 32-byte token, expires in
7 days, and is consumed on acceptance. Accepting an invitation for an email with no
account creates the account with the password the invitee chooses.

**Why.** A raw token in the database is a credential; hashing it means a database leak
does not hand out seats. There is no mail transport in this phase, so the create-invite
response returns the token once — that is the one place to replace when SMTP or a mail
provider is added.

## D-10 — Sessions rotate, and a replayed refresh token burns the chain

**Decision.** One `sessions` row per login, holding the hash of the refresh token, the
rotation family id, an absolute expiry (30 days) and a revocation reason. Access tokens
are JWTs valid for 15 minutes and carry the session id. Presenting an already-rotated
refresh token revokes every session in the family.

**Why.** Short access tokens limit the damage of a leaked token; rotation with reuse
detection turns a stolen refresh token into a detectable event instead of a permanent
back door. Because the guard re-reads the session row, logout and suspension take effect
on the next request rather than in 15 minutes.

## D-11 — An activity may stand alone; a note may not

**Decision.** `activities.lead_id` and `activities.customer_id` are both optional (a
standalone task is legitimate) but never both set. `notes` must have exactly one of them.

**Why.** "Call the office" is a real follow-up with no lead behind it. A note, on the
other hand, is always *about* a record; a floating note has no screen to live on. Both
rules are database CHECK constraints, so no service can violate them.

## D-12 — Stages carry kind and probability

**Decision.** `pipeline_stages.kind` (`OPEN`/`WON`/`LOST`) and `probability` (0–100).
Every organization is created with one default board: New, Contacted, Qualified, Won,
Lost.

**Why.** The client's board needs to know which column means "won" to compute conversion,
and a probability makes weighted pipeline value possible without a second configuration
screen. Seeding a default board means a new organization can create a lead immediately.

## D-13 — Page/limit pagination in phase 1

**Decision.** `?page=&limit=` (max 100) with `meta.total`, `totalPages`, `hasNext`.

**Why.** The client's lists are page-shaped today and page numbers are what a table UI
needs. Cursor pagination is the better fit for the 100k-row targets in the audit, but it
requires the client to hold a cursor; it is an additive change on the same endpoints.

**Deferred.** Cursor pagination, and indexes tuned against real query plans.

## D-14 — The audit trail is written by the server

**Decision.** An append-only `audit_logs` table: actor, action, entity, metadata, IP.
Every mutating service writes one row; the write is best-effort and never fails the
request. Reading it requires `audit.read`, which only the owner holds.

**Why.** The audited client faked this screen with a constant list. Recording the actor
and the IP is what makes the log usable in a dispute or a security review; keeping the
read to the owner stops a sales rep from reading everybody's activity.

## D-15 — Conventions

- UUID primary keys (`uuid`), `snake_case` columns, `timestamptz` timestamps.
- `created_at` / `updated_at` on every mutable table.
- Enums live in the database for closed sets (role, stage kind, activity type, source).
- Uniqueness that depends on a nullable column is a partial index in raw SQL, because
  Prisma cannot express it: `(organization_id, phone) WHERE deleted_at IS NULL`.

## Still open (not decided in this phase)

- Documents, projects, units, campaigns and custom fields from the 22-table ERD.
- Whether a customer may exist in two organizations (today: yes, they are separate rows;
  there is no cross-tenant customer identity).
- Whether a lead may be re-assigned across teams with an approval step.
- Retention and purge policy for soft-deleted rows and for audit logs.
