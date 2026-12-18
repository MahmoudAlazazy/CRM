-- Sales teams inside a company: a name, a manager, and its members. Deleting a
-- team removes the grouping only; nobody loses their membership in the company.
CREATE TABLE "teams" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "name" text NOT NULL,
  "manager_membership_id" uuid,
  "created_by" uuid,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  "deleted_at" timestamptz(6),
  CONSTRAINT "teams_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "teams_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE,
  CONSTRAINT "teams_manager_fkey" FOREIGN KEY ("manager_membership_id") REFERENCES "memberships"("id") ON DELETE SET NULL
);
CREATE UNIQUE INDEX "teams_tenant_id_id_key" ON "teams"("tenant_id", "id");
CREATE UNIQUE INDEX "teams_tenant_id_name_key" ON "teams"("tenant_id", "name") WHERE "deleted_at" IS NULL;
ALTER TABLE "teams" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "teams_tenant_isolation" ON "teams"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

CREATE TABLE "team_members" (
  "team_id" uuid NOT NULL,
  "tenant_id" uuid NOT NULL,
  "membership_id" uuid NOT NULL,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  CONSTRAINT "team_members_pkey" PRIMARY KEY ("team_id", "membership_id"),
  CONSTRAINT "team_members_team_fkey" FOREIGN KEY ("team_id") REFERENCES "teams"("id") ON DELETE CASCADE,
  CONSTRAINT "team_members_membership_fkey" FOREIGN KEY ("membership_id") REFERENCES "memberships"("id") ON DELETE CASCADE
);
CREATE INDEX "team_members_membership_idx" ON "team_members"("membership_id");
CREATE INDEX "team_members_tenant_idx" ON "team_members"("tenant_id");
ALTER TABLE "team_members" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "team_members_tenant_isolation" ON "team_members"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

-- An invitation can name the team the person joins when they accept.
ALTER TABLE "invitations" ADD COLUMN "team_id" uuid;
