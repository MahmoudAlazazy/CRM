# Sakna CRM — server

The server tier for the Sakna CRM Flutter app: NestJS + PostgreSQL, modular monolith,
multi-tenant, with real authentication, server-enforced RBAC and a tested API for
organizations, users, leads, customers, pipelines, activities and notes.

The Flutter client is unchanged in this phase. This repository is the API the client
will be wired to next.

## Quick start

```bash
cp .env.example .env          # then set DATABASE_URL and JWT_SECRET
npm install
npm run db:up                 # optional: local PostgreSQL via embedded binaries
# or: docker compose up -d
npm run migrate:deploy
npm run seed
npm run start:dev
```

- API: `http://localhost:3000/api/v1`
- Swagger UI: `http://localhost:3000/api/docs`
- Health: `GET /api/v1/health`

Seed accounts (the seed prints the development password it generated; set `SEED_PASSWORD` to choose one):

| Email | Role |
|---|---|
| owner@sakna.dev | OWNER |
| manager@sakna.dev | TEAM_MANAGER |
| sales@sakna.dev | SALES |
| assistant@sakna.dev | ASSISTANT |
| platform@sakna.dev | platform owner (owner of the Sakna Platform org) |
| owner@nile-estates.dev | OWNER of the second organization (Nile Estates) |

## Tests

```bash
createdb crm_test          # or: docker compose exec db createdb -U crm crm_test
npm test
```

`test/setup.ts` reads `TEST_DATABASE_URL` from `.env.test`; export it in the shell to
point the suite at a different database (an exported value wins over the file). The
suite truncates the tables it owns, so never point it at a database you care about.

The suite runs against a real PostgreSQL database (it truncates the tables it owns) and
covers authentication and session lifecycle, the per-role permission matrix, tenant
isolation across every resource, request validation and the domain behaviour of leads,
customers, activities and notes.

## Layout

```
prisma/schema.prisma          data model and migrations
src/common                    guards, filters, pagination, error envelope
src/prisma                    Prisma service + the tenant-scope extension
src/modules/auth              login, refresh rotation, sessions, invitations, RBAC map
src/modules/{leads,customers,pipelines,activities,notes,users,organizations,audit,health}
test                          integration suite (supertest against the real app)
docs/SCHEMA_DECISIONS.md      the schema decisions the ERD left open, and why
docs/API.md                   endpoint list with the permission each one requires
```

## How tenancy and permissions are enforced

1. The organization comes from the access token, never from a path, body or query
   parameter. `organizationId` in a request body is rejected by validation.
2. `JwtAuthGuard` verifies the token, then re-reads the session, the user and the
   membership on every request, so logout, suspension or a role change apply immediately.
3. `PrismaService.db` is a Prisma client extended with a tenant guard: any query on a
   tenant-owned model that does not name its organization throws before reaching SQL.
4. Tenant-owned foreign keys are composite `(organization_id, id)` keys in PostgreSQL,
   so a row physically cannot reference another organization's data.
5. `@RequirePermissions()` on a route plus `PermissionsGuard` decide authorization from
   the server-side role bundle. The client is never trusted for a role or a permission.
