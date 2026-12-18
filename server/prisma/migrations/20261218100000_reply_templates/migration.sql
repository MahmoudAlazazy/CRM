CREATE TABLE "reply_templates" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "title" text NOT NULL,
  "body" text NOT NULL,
  "shortcut" text,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  "deleted_at" timestamptz(6),
  CONSTRAINT "reply_templates_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "reply_templates_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE
);
CREATE UNIQUE INDEX "reply_templates_tenant_id_id_key" ON "reply_templates"("tenant_id", "id");
CREATE INDEX "reply_templates_tenant_id_deleted_at_idx" ON "reply_templates"("tenant_id", "deleted_at");

ALTER TABLE "reply_templates" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "reply_templates_tenant_isolation" ON "reply_templates"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
