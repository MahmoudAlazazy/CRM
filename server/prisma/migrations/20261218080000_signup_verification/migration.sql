-- CreateTable
CREATE TABLE "signup_verifications" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "email" TEXT NOT NULL,
    "code_hash" TEXT NOT NULL,
    "payload" JSONB NOT NULL,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "consumed_at" TIMESTAMPTZ(6),
    "attempts" SMALLINT NOT NULL DEFAULT 0,
    "requested_ip" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "signup_verifications_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "signup_verifications_email_created_at_idx" ON "signup_verifications"("email", "created_at");
