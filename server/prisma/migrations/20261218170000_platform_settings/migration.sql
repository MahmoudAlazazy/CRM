CREATE TABLE "platform_settings" (
  "key" text NOT NULL,
  "value" jsonb NOT NULL,
  "updated_by" uuid,
  "updated_at" timestamptz(6) NOT NULL DEFAULT now(),
  CONSTRAINT "platform_settings_pkey" PRIMARY KEY ("key")
);

INSERT INTO "platform_settings" ("key", "value")
VALUES ('paymentMode', '"manual"'::jsonb)
ON CONFLICT ("key") DO NOTHING;
