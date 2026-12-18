CREATE TABLE "appointments" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "title" text NOT NULL,
  "lead_name" text NOT NULL,
  "type" text NOT NULL DEFAULT 'viewing',
  "starts_at" timestamptz(6) NOT NULL,
  "duration_minutes" integer NOT NULL DEFAULT 30,
  "place" text NOT NULL,
  "owner_name" text NOT NULL,
  "confirmation_sent" boolean NOT NULL DEFAULT false,
  "remind_customer" boolean NOT NULL DEFAULT false,
  "remind_employee" boolean NOT NULL DEFAULT false,
  "outcome" text,
  "interest" text,
  "notes" text,
  "lead_id" uuid,
  "unit_id" uuid,
  "assigned_membership_id" uuid,
  "created_by" uuid,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  "deleted_at" timestamptz(6),
  CONSTRAINT "appointments_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "appointments_type_check" CHECK ("type" IN ('viewing', 'onlineMeeting', 'call', 'office')),
  CONSTRAINT "appointments_outcome_check" CHECK ("outcome" IS NULL OR "outcome" IN ('attended', 'noShow', 'postponed')),
  CONSTRAINT "appointments_interest_check" CHECK ("interest" IS NULL OR "interest" IN ('interested', 'notInterested')),
  CONSTRAINT "appointments_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE,
  CONSTRAINT "appointments_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES "leads"("id") ON DELETE SET NULL,
  CONSTRAINT "appointments_unit_id_fkey" FOREIGN KEY ("unit_id") REFERENCES "units"("id") ON DELETE SET NULL
);
CREATE INDEX "appointments_tenant_id_idx" ON "appointments"("tenant_id");
CREATE INDEX "appointments_tenant_id_starts_at_idx" ON "appointments"("tenant_id", "starts_at");

ALTER TABLE "appointments" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "appointments_tenant_isolation" ON "appointments"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
