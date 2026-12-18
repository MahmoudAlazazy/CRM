CREATE TABLE "projects" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "name" text NOT NULL,
  "city" text,
  "developer" text,
  "description" text,
  "status" text NOT NULL DEFAULT 'active',
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  "deleted_at" timestamptz(6),
  CONSTRAINT "projects_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "projects_status_check" CHECK ("status" IN ('active', 'completed', 'paused')),
  CONSTRAINT "projects_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE
);
CREATE INDEX "projects_tenant_id_idx" ON "projects"("tenant_id");
CREATE INDEX "projects_tenant_id_deleted_at_idx" ON "projects"("tenant_id", "deleted_at");

CREATE TABLE "units" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "project_id" uuid NOT NULL,
  "code" text NOT NULL,
  "unit_type" text,
  "bedrooms" smallint,
  "bathrooms" smallint,
  "area_sqm" numeric(8,2),
  "price" numeric(14,2) NOT NULL,
  "down_payment" numeric(14,2),
  "installment_years" smallint,
  "status" text NOT NULL DEFAULT 'available',
  "floor" text,
  "notes" text,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  "deleted_at" timestamptz(6),
  CONSTRAINT "units_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "units_status_check" CHECK ("status" IN ('available', 'reserved', 'sold')),
  CONSTRAINT "units_unit_type_check" CHECK ("unit_type" IS NULL OR "unit_type" IN ('apartment', 'villa', 'office', 'shop', 'land')),
  CONSTRAINT "units_price_check" CHECK ("price" >= 0),
  CONSTRAINT "units_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE,
  CONSTRAINT "units_project_id_fkey" FOREIGN KEY ("project_id") REFERENCES "projects"("id") ON DELETE CASCADE
);
CREATE UNIQUE INDEX "units_tenant_id_code_key" ON "units"("tenant_id", "code");
CREATE INDEX "units_tenant_id_idx" ON "units"("tenant_id");
CREATE INDEX "units_project_id_idx" ON "units"("project_id");
CREATE INDEX "units_tenant_id_deleted_at_idx" ON "units"("tenant_id", "deleted_at");

ALTER TABLE "projects" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "projects_tenant_isolation" ON "projects"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

ALTER TABLE "units" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "units_tenant_isolation" ON "units"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
