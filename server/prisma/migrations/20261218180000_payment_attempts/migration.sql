CREATE TABLE "payment_attempts" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "plan_id" uuid NOT NULL,
  "billing_cycle" text NOT NULL DEFAULT 'monthly',
  "amount" numeric(14,2) NOT NULL,
  "currency" char(3) NOT NULL DEFAULT 'EGP',
  "status" text NOT NULL DEFAULT 'pending',
  "provider" text NOT NULL DEFAULT 'paymob',
  "provider_ref" text,
  "failure_reason" text,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  CONSTRAINT "payment_attempts_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "payment_attempts_status_check" CHECK ("status" IN ('pending', 'paid', 'failed')),
  CONSTRAINT "payment_attempts_cycle_check" CHECK ("billing_cycle" IN ('monthly', 'yearly')),
  CONSTRAINT "payment_attempts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE,
  CONSTRAINT "payment_attempts_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "plans"("id") ON DELETE RESTRICT
);
CREATE INDEX "payment_attempts_tenant_id_idx" ON "payment_attempts"("tenant_id");
CREATE INDEX "payment_attempts_provider_ref_idx" ON "payment_attempts"("provider_ref");

ALTER TABLE "payment_attempts" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "payment_attempts_tenant_isolation" ON "payment_attempts"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
