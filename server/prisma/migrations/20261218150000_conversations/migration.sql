CREATE TABLE "conversations" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "lead_id" uuid,
  "channel" text NOT NULL DEFAULT 'whatsapp',
  "phone_e164" text NOT NULL,
  "contact_name" text,
  "status" text NOT NULL DEFAULT 'open',
  "unread_count" integer NOT NULL DEFAULT 0,
  "last_message_at" timestamptz(6),
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  "deleted_at" timestamptz(6),
  CONSTRAINT "conversations_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "conversations_channel_check" CHECK ("channel" IN ('whatsapp', 'sms', 'email')),
  CONSTRAINT "conversations_status_check" CHECK ("status" IN ('open', 'closed', 'archived')),
  CONSTRAINT "conversations_phone_check" CHECK ("phone_e164" ~ '^\+[1-9][0-9]{7,14}$'),
  CONSTRAINT "conversations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE,
  CONSTRAINT "conversations_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES "leads"("id") ON DELETE SET NULL
);
CREATE UNIQUE INDEX "conversations_tenant_id_phone_e164_key" ON "conversations"("tenant_id", "phone_e164");
CREATE INDEX "conversations_tenant_id_idx" ON "conversations"("tenant_id");
CREATE INDEX "conversations_lead_id_idx" ON "conversations"("lead_id");

CREATE TABLE "messages" (
  "id" uuid NOT NULL DEFAULT app.uuidv7(),
  "tenant_id" uuid NOT NULL,
  "conversation_id" uuid NOT NULL,
  "direction" text NOT NULL,
  "body" text NOT NULL,
  "status" text NOT NULL DEFAULT 'sent',
  "sent_at" timestamptz(6) NOT NULL DEFAULT now(),
  "author_membership_id" uuid,
  "created_at" timestamptz(6) NOT NULL DEFAULT now(),
  CONSTRAINT "messages_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "messages_direction_check" CHECK ("direction" IN ('in', 'out')),
  CONSTRAINT "messages_status_check" CHECK ("status" IN ('queued', 'sent', 'delivered', 'read', 'failed')),
  CONSTRAINT "messages_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE,
  CONSTRAINT "messages_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES "conversations"("id") ON DELETE CASCADE
);
CREATE INDEX "messages_tenant_id_idx" ON "messages"("tenant_id");
CREATE INDEX "messages_conversation_id_idx" ON "messages"("conversation_id");

ALTER TABLE "conversations" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "conversations_tenant_isolation" ON "conversations"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

ALTER TABLE "messages" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "messages_tenant_isolation" ON "messages"
  USING ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK ("tenant_id" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
