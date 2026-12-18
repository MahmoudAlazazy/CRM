-- The app no longer connects a WhatsApp number: a thread is a text thread.
ALTER TABLE "conversations" DROP CONSTRAINT "conversations_channel_check";
UPDATE "conversations" SET "channel" = 'text' WHERE "channel" = 'whatsapp';
ALTER TABLE "conversations" ALTER COLUMN "channel" SET DEFAULT 'text';
ALTER TABLE "conversations"
  ADD CONSTRAINT "conversations_channel_check" CHECK ("channel" IN ('text', 'sms', 'email'));
