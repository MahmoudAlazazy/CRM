# API surface

Base path: `/api/v1`. All endpoints except the four marked *public* require
`Authorization: Bearer <access token>`.

Pagination on list endpoints: `?page=1&limit=20&order=desc&q=` (limit max 100).
Responses are `{ data: [...], meta: { page, limit, total, totalPages, hasNext } }`.

Errors are always:

```json
{ "statusCode": 404, "code": "NOT_FOUND", "message": "Lead not found", "path": "/api/v1/leads/…", "timestamp": "…" }
```

Validation errors add `details: ["…"]`. A cross-tenant id answers `404 NOT_FOUND`
(never `403`), so the API does not confirm that the record exists elsewhere.

## Auth

| Method | Path | Permission | Notes |
|---|---|---|---|
| POST | `/auth/login` | public | email + password (+ `organizationId` when the account has several) |
| POST | `/auth/refresh` | public | rotates the refresh token, revokes the old one |
| POST | `/auth/accept-invitation` | public | token + optional fullName/password for a new account |
| POST | `/auth/logout` | any session | revokes the current session |
| POST | `/auth/logout-all` | any session | revokes every session of the user |
| POST | `/auth/change-password` | any session | revokes the other sessions |
| GET | `/auth/me` | any session | user, organization, role, permission bundle |

## Organizations

| Method | Path | Permission |
|---|---|---|
| GET | `/organizations/current` | any member |
| PATCH | `/organizations/current` | `company.settings.manage` (owner, team manager) |
| GET | `/organizations` | `platform.organizations.read` (platform owner) |
| POST | `/organizations` | `platform.organizations.manage` |
| PATCH | `/organizations/:id/status` | `platform.organizations.manage` |

## Users and invitations

| Method | Path | Permission |
|---|---|---|
| GET | `/users` | `users.read` |
| GET | `/users/:id` | `users.read` |
| PATCH | `/users/:id/role` | `roles.manage` (owner only) |
| PATCH | `/users/:id/status` | `users.manage` |
| DELETE | `/users/:id` | `users.manage` |
| GET | `/users/invitations` | `users.read` |
| POST | `/users/invitations` | `users.invite` |
| DELETE | `/users/invitations/:id` | `users.invite` |

## Leads

| Method | Path | Permission |
|---|---|---|
| GET | `/leads` | `leads.read` |
| POST | `/leads` | `leads.create` |
| GET | `/leads/:id` | `leads.read` |
| PATCH | `/leads/:id` | `leads.update` |
| DELETE | `/leads/:id` | `leads.delete` |
| POST | `/leads/:id/stage` | `leads.update` |
| POST | `/leads/:id/convert` | `customers.create` |

Filters: `stageId`, `ownerMembershipId`, `source`, `stageKind` (OPEN/WON/LOST), `q`
(name, phone, email), `sort` (createdAt, updatedAt, name, valueAmount).

## Customers

| Method | Path | Permission |
|---|---|---|
| GET | `/customers` | `customers.read` |
| POST | `/customers` | `customers.create` |
| GET | `/customers/:id` | `customers.read` |
| PATCH | `/customers/:id` | `customers.update` |
| DELETE | `/customers/:id` | `customers.delete` |

## Pipelines and stages

| Method | Path | Permission |
|---|---|---|
| GET | `/pipelines` | `pipeline.read` |
| POST | `/pipelines` | `pipeline.manage` |
| PATCH | `/pipelines/:id` | `pipeline.manage` |
| DELETE | `/pipelines/:id` | `pipeline.manage` |
| POST | `/pipelines/:id/stages` | `pipeline.manage` |
| PATCH | `/pipelines/stages/:stageId` | `pipeline.manage` |
| DELETE | `/pipelines/stages/:stageId` | `pipeline.manage` |

## Activities

| Method | Path | Permission |
|---|---|---|
| GET | `/activities` | `activities.read` |
| POST | `/activities` | `activities.create` |
| GET | `/activities/:id` | `activities.read` |
| PATCH | `/activities/:id` | `activities.update` |
| POST | `/activities/:id/complete` | `activities.update` |
| DELETE | `/activities/:id` | `activities.delete` |

Filters: `type`, `status` (open/completed/overdue), `leadId`, `customerId`,
`ownerMembershipId`, `dueBefore`, `dueAfter`, `q`.

## Notes

| Method | Path | Permission |
|---|---|---|
| GET | `/notes` | `notes.read` |
| POST | `/notes` | `notes.create` |
| GET | `/notes/:id` | `notes.read` |
| PATCH | `/notes/:id` | `notes.update` |
| DELETE | `/notes/:id` | `notes.delete` |

A note must belong to exactly one lead or customer (enforced by validation and by a
database CHECK constraint).

## Audit and health

| Method | Path | Permission |
|---|---|---|
| GET | `/audit-logs` | `audit.read` (owner only) |
| GET | `/health` | public |

## Role bundles

| Permission group | OWNER | TEAM_MANAGER | SALES | ASSISTANT |
|---|---|---|---|---|
| company settings (read) | yes | yes | yes | yes |
| company settings (manage) | yes | yes | no | no |
| billing | yes | no | no | no |
| roles and permissions | yes | no | no | no |
| users read / invite / manage | yes | yes | read | read |
| leads | full | full | read, create, update | read |
| customers | full | full | read, create, update | read |
| pipeline | full | full | read | read |
| activities | full | full | read, create, update | read, create, update |
| notes | full | full | read, create, update | read, create, update |
| audit log | yes | no | no | no |
| platform organizations | only with the platform-owner flag | no | no | no |
