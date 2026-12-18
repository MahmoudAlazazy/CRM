CREATE TABLE "branches" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "name" text NOT NULL,
  "city" text,
  "address" text,
  "phone" text,
  "is_main" boolean NOT NULL DEFAULT false,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  "deleted_at" timestamptz(6),
  CONSTRAINT "branches_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "branches_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE
);
CREATE UNIQUE INDEX "branches_tenant_id_id_key" ON "branches"("tenant_id", "id");
CREATE INDEX "branches_tenant_id_deleted_at_idx" ON "branches"("tenant_id", "deleted_at");

CREATE TABLE "file_blobs" (
  "storage_key" text NOT NULL,
  "tenant_id" uuid NOT NULL,
  "data" bytea NOT NULL,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  CONSTRAINT "file_blobs_pkey" PRIMARY KEY ("storage_key")
);
CREATE INDEX "file_blobs_tenant_id_idx" ON "file_blobs"("tenant_id");

ALTER TABLE "branches" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "branches_tenant_isolation" ON "branches"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

ALTER TABLE "file_blobs" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "file_blobs_tenant_isolation" ON "file_blobs"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
