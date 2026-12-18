-- Rows a new company gets as realistic starter data. They carry a mark so they
-- can be removed exactly, without touching anything the team typed itself.
ALTER TABLE "leads" ADD COLUMN "is_seed" boolean NOT NULL DEFAULT false;
ALTER TABLE "tasks" ADD COLUMN "is_seed" boolean NOT NULL DEFAULT false;
ALTER TABLE "appointments" ADD COLUMN "is_seed" boolean NOT NULL DEFAULT false;
ALTER TABLE "deals" ADD COLUMN "is_seed" boolean NOT NULL DEFAULT false;
ALTER TABLE "activities" ADD COLUMN "is_seed" boolean NOT NULL DEFAULT false;

CREATE INDEX "leads_tenant_id_is_seed_idx" ON "leads"("tenant_id", "is_seed");
CREATE INDEX "tasks_tenant_id_is_seed_idx" ON "tasks"("tenant_id", "is_seed");
CREATE INDEX "appointments_tenant_id_is_seed_idx" ON "appointments"("tenant_id", "is_seed");
CREATE INDEX "deals_tenant_id_is_seed_idx" ON "deals"("tenant_id", "is_seed");
CREATE INDEX "activities_tenant_id_is_seed_idx" ON "activities"("tenant_id", "is_seed");
