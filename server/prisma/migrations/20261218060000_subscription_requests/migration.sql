-- A company asks for a plan; the platform owner approves or rejects it.
-- No online payment: approval is what moves the subscription (user decision).
CREATE TABLE "subscription_requests" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "plan_id" uuid NOT NULL,
  "requested_by" uuid NOT NULL,
  "status" text NOT NULL DEFAULT 'pending',
  "note" text,
  "decided_by" uuid,
  "decided_at" timestamptz(6),
  "decision_note" text,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  CONSTRAINT "subscription_requests_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "subscription_requests_status_check" CHECK ("status" IN ('pending','approved','rejected','canceled')),
  CONSTRAINT "subscription_requests_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE,
  CONSTRAINT "subscription_requests_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "plans"("id")
);

CREATE INDEX "subscription_requests_tenant_id_status_idx" ON "subscription_requests" ("tenant_id", "status");
CREATE UNIQUE INDEX "subscription_requests_one_pending" ON "subscription_requests" ("tenant_id")
  WHERE "status" = 'pending';

ALTER TABLE "subscription_requests" ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON "subscription_requests"
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
CREATE POLICY platform_read ON "subscription_requests"
  FOR SELECT USING (current_setting('app.is_platform', true) = 'true');

GRANT SELECT, INSERT, UPDATE ON "subscription_requests" TO crm_app;
