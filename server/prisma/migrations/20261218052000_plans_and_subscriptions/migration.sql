-- Billing: plans, limits, subscriptions (user decision, 2026-12-18).
-- Prices and limits are rows, never constants in the code.

CREATE TABLE "plans" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "code" text NOT NULL,
  "name" text NOT NULL,
  "tagline" text,
  "price_monthly" numeric(12,2) NOT NULL,
  "price_yearly" numeric(12,2),
  "currency" char(3) NOT NULL DEFAULT 'EGP',
  "trial_days" integer NOT NULL DEFAULT 0,
  "features" jsonb NOT NULL DEFAULT '[]',
  "is_active" boolean NOT NULL DEFAULT true,
  "is_public" boolean NOT NULL DEFAULT true,
  "position" integer NOT NULL DEFAULT 0,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  CONSTRAINT "plans_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "plans_code_key" UNIQUE ("code"),
  CONSTRAINT "plans_price_monthly_check" CHECK ("price_monthly" >= 0),
  CONSTRAINT "plans_price_yearly_check" CHECK ("price_yearly" IS NULL OR "price_yearly" >= 0),
  CONSTRAINT "plans_trial_days_check" CHECK ("trial_days" >= 0 AND "trial_days" <= 365)
);

CREATE TABLE "plan_limits" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "plan_id" uuid NOT NULL,
  "key" text NOT NULL,
  "limit_value" integer,
  "period" text NOT NULL DEFAULT 'total',
  CONSTRAINT "plan_limits_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "plan_limits_plan_id_key_key" UNIQUE ("plan_id", "key"),
  CONSTRAINT "plan_limits_key_check" CHECK ("key" IN ('users','leads','messages','projects','storage_gb')),
  CONSTRAINT "plan_limits_period_check" CHECK ("period" IN ('total','monthly')),
  CONSTRAINT "plan_limits_value_check" CHECK ("limit_value" IS NULL OR "limit_value" >= 0),
  CONSTRAINT "plan_limits_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "plans"("id") ON DELETE CASCADE
);

CREATE TABLE "subscriptions" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "plan_id" uuid NOT NULL,
  "status" text NOT NULL DEFAULT 'active',
  "started_at" timestamptz(6) NOT NULL DEFAULT now(),
  "trial_ends_at" timestamptz(6),
  "current_period_end" timestamptz(6),
  "discount_percent" numeric(5,2) NOT NULL DEFAULT 0,
  "price_override" numeric(12,2),
  "note" text,
  "created_by" uuid,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  CONSTRAINT "subscriptions_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "subscriptions_status_check" CHECK ("status" IN ('trial','active','past_due','canceled')),
  CONSTRAINT "subscriptions_discount_check" CHECK ("discount_percent" >= 0 AND "discount_percent" <= 100),
  CONSTRAINT "subscriptions_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE,
  CONSTRAINT "subscriptions_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "plans"("id")
);

CREATE INDEX "subscriptions_tenant_id_status_idx" ON "subscriptions" ("tenant_id", "status");
CREATE UNIQUE INDEX "subscriptions_one_live_per_tenant" ON "subscriptions" ("tenant_id")
  WHERE "status" IN ('trial', 'active', 'past_due');

-- A company may read its own subscription; the platform routes write with the
-- target tenant set, so the same policy covers both directions.
ALTER TABLE "subscriptions" ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON "subscriptions"
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

-- plans and plan_limits are the platform's catalogue: no tenant column, read by
-- every signed-in company, written only behind system.console.view.
GRANT SELECT, INSERT, UPDATE ON "plans", "plan_limits" TO crm_app;
GRANT SELECT, INSERT, UPDATE ON "subscriptions" TO crm_app;
