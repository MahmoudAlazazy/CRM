-- A company goal for a period, measured from won deals.
CREATE TABLE "goals" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "amount" numeric(14,2) NOT NULL,
  "currency" char(3) NOT NULL DEFAULT 'EGP',
  "period_start" date NOT NULL,
  "period_end" date NOT NULL,
  "created_by" uuid,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  CONSTRAINT "goals_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "goals_amount_check" CHECK ("amount" >= 0),
  CONSTRAINT "goals_period_check" CHECK ("period_end" >= "period_start"),
  CONSTRAINT "goals_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE
);
CREATE UNIQUE INDEX "goals_tenant_id_id_key" ON "goals"("tenant_id", "id");
CREATE INDEX "goals_tenant_id_period_start_idx" ON "goals"("tenant_id", "period_start");
ALTER TABLE "goals" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "goals_tenant_isolation" ON "goals"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

-- Employees added during signup are invitations, and an invitation carries a name.
-- No RLS here on purpose: accepting an invitation happens by token before any
-- tenant context exists, so a tenant policy would lock the invitee out.
ALTER TABLE "invitations" ADD COLUMN "full_name" text;
