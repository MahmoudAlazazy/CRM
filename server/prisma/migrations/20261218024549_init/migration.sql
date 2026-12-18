-- Sakna CRM — initial schema.
-- Generated from prisma/schema.prisma, then extended by hand with the rules Prisma
-- cannot express: the uuidv7() default function, closed-vocabulary CHECKs, partial
-- unique indexes, Row Level Security and the restricted application role.

CREATE SCHEMA IF NOT EXISTS app;

-- Time-ordered UUIDv7 (ERD §1: non-guessable ids with good index locality).
CREATE OR REPLACE FUNCTION app.uuidv7() RETURNS uuid AS $$
SELECT encode(
  set_bit(set_bit(overlay(uuid_send(gen_random_uuid())
    PLACING substring(int8send((extract(epoch from clock_timestamp()) * 1000)::bigint) FROM 3)
    FROM 1 FOR 6), 52, 1), 53, 1), 'hex')::uuid;
$$ LANGUAGE sql VOLATILE;

-- CreateTable
CREATE TABLE "tenants" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "legal_name" TEXT,
    "industry_code" TEXT,
    "country_code" CHAR(2) NOT NULL DEFAULT 'EG',
    "default_currency" CHAR(3) NOT NULL DEFAULT 'EGP',
    "timezone" TEXT NOT NULL DEFAULT 'Africa/Cairo',
    "locale" TEXT NOT NULL DEFAULT 'ar-EG',
    "status" TEXT NOT NULL DEFAULT 'trial',
    "plan_code" TEXT,
    "trial_ends_at" TIMESTAMPTZ(6),
    "settings" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "tenants_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "email" TEXT NOT NULL,
    "email_verified_at" TIMESTAMPTZ(6),
    "password_hash" TEXT,
    "full_name" TEXT NOT NULL,
    "phone_e164" TEXT,
    "avatar_file_id" UUID,
    "locale" TEXT NOT NULL DEFAULT 'ar-EG',
    "timezone" TEXT NOT NULL DEFAULT 'Africa/Cairo',
    "status" TEXT NOT NULL DEFAULT 'active',
    "last_login_at" TIMESTAMPTZ(6),
    "failed_login_count" SMALLINT NOT NULL DEFAULT 0,
    "locked_until" TIMESTAMPTZ(6),
    "is_platform_owner" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "roles" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "key" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "is_system" BOOLEAN NOT NULL DEFAULT false,
    "is_assignable" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "roles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permissions" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "key" TEXT NOT NULL,
    "module" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "is_dangerous" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "permissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "role_permissions" (
    "tenant_id" UUID NOT NULL,
    "role_id" UUID NOT NULL,
    "permission_id" UUID NOT NULL,
    "granted_by" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "role_permissions_pkey" PRIMARY KEY ("tenant_id","role_id","permission_id")
);

-- CreateTable
CREATE TABLE "memberships" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "role_id" UUID NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'active',
    "job_title" TEXT,
    "manager_membership_id" UUID,
    "invited_by" UUID,
    "invited_at" TIMESTAMPTZ(6),
    "accepted_at" TIMESTAMPTZ(6),
    "last_seen_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "memberships_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "invitations" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "email" TEXT NOT NULL,
    "role_id" UUID NOT NULL,
    "token_hash" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'pending',
    "invited_by" UUID,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "accepted_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "invitations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sessions" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "user_id" UUID NOT NULL,
    "tenant_id" UUID,
    "membership_id" UUID,
    "family_id" UUID NOT NULL,
    "refresh_token_hash" TEXT NOT NULL,
    "replaced_by_session_id" UUID,
    "revoked_at" TIMESTAMPTZ(6),
    "revoked_reason" TEXT,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "ip_address" TEXT,
    "user_agent" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_used_at" TIMESTAMPTZ(6),

    CONSTRAINT "sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tenant_counters" (
    "tenant_id" UUID NOT NULL,
    "key" TEXT NOT NULL,
    "value" INTEGER NOT NULL DEFAULT 0,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "tenant_counters_pkey" PRIMARY KEY ("tenant_id","key")
);

-- CreateTable
CREATE TABLE "pipelines" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "entity_type" TEXT NOT NULL DEFAULT 'lead',
    "is_default" BOOLEAN NOT NULL DEFAULT false,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "position" SMALLINT NOT NULL DEFAULT 0,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "pipelines_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pipeline_stages" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "pipeline_id" UUID NOT NULL,
    "key" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "position" SMALLINT NOT NULL,
    "category" TEXT NOT NULL DEFAULT 'open',
    "probability" SMALLINT NOT NULL DEFAULT 0,
    "sla_hours" INTEGER,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "pipeline_stages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "leads" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "reference" TEXT NOT NULL,
    "full_name" TEXT NOT NULL,
    "phone_e164" TEXT,
    "phone_raw" TEXT,
    "phone_secondary_e164" TEXT,
    "email" TEXT,
    "source" TEXT NOT NULL DEFAULT 'manual',
    "source_detail" TEXT,
    "owner_membership_id" UUID,
    "pipeline_id" UUID NOT NULL,
    "stage_id" UUID NOT NULL,
    "stage_entered_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status" TEXT NOT NULL DEFAULT 'open',
    "score" SMALLINT,
    "budget_amount" DECIMAL(14,2),
    "budget_currency" CHAR(3),
    "requirement" TEXT,
    "unit_type" TEXT,
    "project_name" TEXT,
    "lost_reason" TEXT,
    "converted_contact_id" UUID,
    "converted_deal_id" UUID,
    "last_activity_at" TIMESTAMPTZ(6),
    "created_by" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "leads_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contacts" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "full_name" TEXT NOT NULL,
    "first_name" TEXT,
    "last_name" TEXT,
    "email" TEXT,
    "phone_e164" TEXT,
    "company_id" UUID,
    "job_title" TEXT,
    "owner_membership_id" UUID,
    "tags" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "source_lead_id" UUID,
    "is_primary_contact" BOOLEAN NOT NULL DEFAULT false,
    "created_by" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "contacts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "companies" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "domain" TEXT,
    "industry" TEXT,
    "size_band" TEXT,
    "phone_e164" TEXT,
    "website" TEXT,
    "address_line1" TEXT,
    "address_line2" TEXT,
    "city" TEXT,
    "region" TEXT,
    "postal_code" TEXT,
    "country_code" CHAR(2),
    "owner_membership_id" UUID,
    "notes_summary" TEXT,
    "created_by" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "companies_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "deals" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "reference" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "pipeline_id" UUID NOT NULL,
    "stage_id" UUID NOT NULL,
    "stage_entered_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "amount" DECIMAL(14,2),
    "currency" CHAR(3) NOT NULL,
    "probability" SMALLINT NOT NULL DEFAULT 0,
    "expected_close_date" DATE,
    "status" TEXT NOT NULL DEFAULT 'open',
    "owner_membership_id" UUID,
    "company_id" UUID,
    "primary_contact_id" UUID,
    "lead_id" UUID,
    "lost_reason" TEXT,
    "won_at" TIMESTAMPTZ(6),
    "lost_at" TIMESTAMPTZ(6),
    "closed_at" TIMESTAMPTZ(6),
    "created_by" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "deals_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "activities" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "type" TEXT NOT NULL,
    "subject" TEXT,
    "body" TEXT,
    "direction" TEXT,
    "outcome" TEXT,
    "duration_seconds" INTEGER,
    "occurred_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lead_id" UUID,
    "contact_id" UUID,
    "company_id" UUID,
    "deal_id" UUID,
    "task_id" UUID,
    "owner_membership_id" UUID NOT NULL,
    "created_by" UUID,
    "source" TEXT NOT NULL DEFAULT 'manual',
    "external_ref" TEXT,
    "metadata" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "activities_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tasks" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "type" TEXT NOT NULL DEFAULT 'task',
    "status" TEXT NOT NULL DEFAULT 'open',
    "priority" TEXT NOT NULL DEFAULT 'normal',
    "due_at" TIMESTAMPTZ(6),
    "remind_at" TIMESTAMPTZ(6),
    "completed_at" TIMESTAMPTZ(6),
    "assigned_membership_id" UUID NOT NULL,
    "created_by" UUID,
    "lead_id" UUID,
    "contact_id" UUID,
    "company_id" UUID,
    "deal_id" UUID,
    "parent_task_id" UUID,
    "recurrence_rule" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "tasks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notes" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "visibility" TEXT NOT NULL DEFAULT 'team',
    "is_pinned" BOOLEAN NOT NULL DEFAULT false,
    "author_membership_id" UUID NOT NULL,
    "lead_id" UUID,
    "contact_id" UUID,
    "company_id" UUID,
    "deal_id" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "notes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "custom_fields" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "entity_type" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "label_ar" TEXT NOT NULL,
    "label_en" TEXT,
    "data_type" TEXT NOT NULL,
    "options" JSONB,
    "relationship_entity" TEXT,
    "is_required" BOOLEAN NOT NULL DEFAULT false,
    "is_unique" BOOLEAN NOT NULL DEFAULT false,
    "default_value" JSONB,
    "position" SMALLINT NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_by" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "custom_fields_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "custom_field_values" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "custom_field_id" UUID NOT NULL,
    "entity_type" TEXT NOT NULL,
    "entity_id" UUID NOT NULL,
    "value_text" TEXT,
    "value_number" DECIMAL(18,4),
    "value_boolean" BOOLEAN,
    "value_date" DATE,
    "value_timestamptz" TIMESTAMPTZ(6),
    "value_jsonb" JSONB,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "custom_field_values_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workflows" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "entity_type" TEXT NOT NULL,
    "trigger_type" TEXT NOT NULL,
    "trigger_config" JSONB NOT NULL DEFAULT '{}',
    "conditions" JSONB NOT NULL DEFAULT '{}',
    "actions" JSONB NOT NULL DEFAULT '[]',
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "max_runs_per_record" SMALLINT,
    "created_by" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "workflows_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workflow_runs" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "workflow_id" UUID NOT NULL,
    "entity_type" TEXT NOT NULL,
    "entity_id" UUID NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'queued',
    "attempt" SMALLINT NOT NULL DEFAULT 1,
    "trigger_event_key" TEXT NOT NULL,
    "snapshot" JSONB NOT NULL DEFAULT '{}',
    "started_at" TIMESTAMPTZ(6),
    "finished_at" TIMESTAMPTZ(6),
    "error_code" TEXT,
    "error_message" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "workflow_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "recipient_membership_id" UUID NOT NULL,
    "type" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "body" TEXT,
    "entity_type" TEXT,
    "entity_id" UUID,
    "channel" TEXT NOT NULL DEFAULT 'in_app',
    "status" TEXT NOT NULL DEFAULT 'unread',
    "read_at" TIMESTAMPTZ(6),
    "dedupe_key" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "files" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID NOT NULL,
    "storage_key" TEXT NOT NULL,
    "original_name" TEXT NOT NULL,
    "mime_type" TEXT NOT NULL,
    "byte_size" BIGINT NOT NULL,
    "checksum_sha256" CHAR(64) NOT NULL,
    "entity_type" TEXT,
    "entity_id" UUID,
    "visibility" TEXT NOT NULL DEFAULT 'tenant',
    "scan_status" TEXT NOT NULL DEFAULT 'pending',
    "uploaded_by" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMPTZ(6),

    CONSTRAINT "files_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_events" (
    "id" UUID NOT NULL DEFAULT app.uuidv7(),
    "tenant_id" UUID,
    "actor_user_id" UUID,
    "actor_membership_id" UUID,
    "actor_kind" TEXT NOT NULL DEFAULT 'user',
    "action" TEXT NOT NULL,
    "entity_type" TEXT,
    "entity_id" UUID,
    "before" JSONB,
    "after" JSONB,
    "changed_fields" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "request_id" TEXT,
    "ip" TEXT,
    "user_agent" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_events_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "tenants_slug_key" ON "tenants"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "roles_tenant_id_key_key" ON "roles"("tenant_id", "key");

-- CreateIndex
CREATE UNIQUE INDEX "roles_tenant_id_id_key" ON "roles"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "permissions_key_key" ON "permissions"("key");

-- CreateIndex
CREATE INDEX "role_permissions_permission_id_idx" ON "role_permissions"("permission_id");

-- CreateIndex
CREATE INDEX "memberships_user_id_status_idx" ON "memberships"("user_id", "status");

-- CreateIndex
CREATE INDEX "memberships_tenant_id_status_idx" ON "memberships"("tenant_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "memberships_tenant_id_user_id_key" ON "memberships"("tenant_id", "user_id");

-- CreateIndex
CREATE UNIQUE INDEX "memberships_tenant_id_id_key" ON "memberships"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "invitations_token_hash_key" ON "invitations"("token_hash");

-- CreateIndex
CREATE INDEX "invitations_tenant_id_status_idx" ON "invitations"("tenant_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "invitations_tenant_id_id_key" ON "invitations"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "sessions_refresh_token_hash_key" ON "sessions"("refresh_token_hash");

-- CreateIndex
CREATE INDEX "sessions_user_id_idx" ON "sessions"("user_id");

-- CreateIndex
CREATE INDEX "sessions_family_id_idx" ON "sessions"("family_id");

-- CreateIndex
CREATE INDEX "pipelines_tenant_id_entity_type_position_idx" ON "pipelines"("tenant_id", "entity_type", "position");

-- CreateIndex
CREATE UNIQUE INDEX "pipelines_tenant_id_id_key" ON "pipelines"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "pipelines_tenant_id_name_key" ON "pipelines"("tenant_id", "name");

-- CreateIndex
CREATE INDEX "pipeline_stages_tenant_id_pipeline_id_position_idx" ON "pipeline_stages"("tenant_id", "pipeline_id", "position");

-- CreateIndex
CREATE UNIQUE INDEX "pipeline_stages_tenant_id_id_key" ON "pipeline_stages"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "pipeline_stages_tenant_id_pipeline_id_key_key" ON "pipeline_stages"("tenant_id", "pipeline_id", "key");

-- CreateIndex
CREATE INDEX "leads_tenant_id_stage_id_stage_entered_at_idx" ON "leads"("tenant_id", "stage_id", "stage_entered_at");

-- CreateIndex
CREATE INDEX "leads_tenant_id_owner_membership_id_last_activity_at_idx" ON "leads"("tenant_id", "owner_membership_id", "last_activity_at");

-- CreateIndex
CREATE INDEX "leads_tenant_id_phone_e164_idx" ON "leads"("tenant_id", "phone_e164");

-- CreateIndex
CREATE INDEX "leads_tenant_id_deleted_at_idx" ON "leads"("tenant_id", "deleted_at");

-- CreateIndex
CREATE UNIQUE INDEX "leads_tenant_id_id_key" ON "leads"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "leads_tenant_id_reference_key" ON "leads"("tenant_id", "reference");

-- CreateIndex
CREATE INDEX "contacts_tenant_id_company_id_idx" ON "contacts"("tenant_id", "company_id");

-- CreateIndex
CREATE INDEX "contacts_tenant_id_phone_e164_idx" ON "contacts"("tenant_id", "phone_e164");

-- CreateIndex
CREATE INDEX "contacts_tenant_id_deleted_at_idx" ON "contacts"("tenant_id", "deleted_at");

-- CreateIndex
CREATE UNIQUE INDEX "contacts_tenant_id_id_key" ON "contacts"("tenant_id", "id");

-- CreateIndex
CREATE INDEX "companies_tenant_id_deleted_at_idx" ON "companies"("tenant_id", "deleted_at");

-- CreateIndex
CREATE UNIQUE INDEX "companies_tenant_id_id_key" ON "companies"("tenant_id", "id");

-- CreateIndex
CREATE INDEX "deals_tenant_id_stage_id_expected_close_date_idx" ON "deals"("tenant_id", "stage_id", "expected_close_date");

-- CreateIndex
CREATE INDEX "deals_tenant_id_owner_membership_id_status_idx" ON "deals"("tenant_id", "owner_membership_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "deals_tenant_id_id_key" ON "deals"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "deals_tenant_id_reference_key" ON "deals"("tenant_id", "reference");

-- CreateIndex
CREATE INDEX "activities_tenant_id_lead_id_occurred_at_idx" ON "activities"("tenant_id", "lead_id", "occurred_at");

-- CreateIndex
CREATE INDEX "activities_tenant_id_owner_membership_id_occurred_at_idx" ON "activities"("tenant_id", "owner_membership_id", "occurred_at");

-- CreateIndex
CREATE INDEX "activities_tenant_id_type_occurred_at_idx" ON "activities"("tenant_id", "type", "occurred_at");

-- CreateIndex
CREATE UNIQUE INDEX "activities_tenant_id_id_key" ON "activities"("tenant_id", "id");

-- CreateIndex
CREATE INDEX "tasks_tenant_id_assigned_membership_id_status_due_at_idx" ON "tasks"("tenant_id", "assigned_membership_id", "status", "due_at");

-- CreateIndex
CREATE INDEX "tasks_tenant_id_lead_id_idx" ON "tasks"("tenant_id", "lead_id");

-- CreateIndex
CREATE UNIQUE INDEX "tasks_tenant_id_id_key" ON "tasks"("tenant_id", "id");

-- CreateIndex
CREATE INDEX "notes_tenant_id_lead_id_created_at_idx" ON "notes"("tenant_id", "lead_id", "created_at");

-- CreateIndex
CREATE INDEX "notes_tenant_id_author_membership_id_idx" ON "notes"("tenant_id", "author_membership_id");

-- CreateIndex
CREATE UNIQUE INDEX "notes_tenant_id_id_key" ON "notes"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "custom_fields_tenant_id_id_key" ON "custom_fields"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "custom_fields_tenant_id_entity_type_key_key" ON "custom_fields"("tenant_id", "entity_type", "key");

-- CreateIndex
CREATE INDEX "custom_field_values_tenant_id_entity_type_entity_id_idx" ON "custom_field_values"("tenant_id", "entity_type", "entity_id");

-- CreateIndex
CREATE UNIQUE INDEX "custom_field_values_tenant_id_custom_field_id_entity_id_key" ON "custom_field_values"("tenant_id", "custom_field_id", "entity_id");

-- CreateIndex
CREATE UNIQUE INDEX "workflows_tenant_id_id_key" ON "workflows"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "workflows_tenant_id_name_key" ON "workflows"("tenant_id", "name");

-- CreateIndex
CREATE INDEX "workflow_runs_tenant_id_status_created_at_idx" ON "workflow_runs"("tenant_id", "status", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "workflow_runs_tenant_id_workflow_id_trigger_event_key_key" ON "workflow_runs"("tenant_id", "workflow_id", "trigger_event_key");

-- CreateIndex
CREATE INDEX "notifications_tenant_id_recipient_membership_id_status_crea_idx" ON "notifications"("tenant_id", "recipient_membership_id", "status", "created_at");

-- CreateIndex
CREATE INDEX "files_tenant_id_entity_type_entity_id_idx" ON "files"("tenant_id", "entity_type", "entity_id");

-- CreateIndex
CREATE UNIQUE INDEX "files_tenant_id_id_key" ON "files"("tenant_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "files_tenant_id_storage_key_key" ON "files"("tenant_id", "storage_key");

-- CreateIndex
CREATE INDEX "audit_events_tenant_id_created_at_idx" ON "audit_events"("tenant_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_events_tenant_id_entity_type_entity_id_created_at_idx" ON "audit_events"("tenant_id", "entity_type", "entity_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_events_actor_membership_id_created_at_idx" ON "audit_events"("actor_membership_id", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "audit_events_id_created_at_key" ON "audit_events"("id", "created_at");

-- AddForeignKey
ALTER TABLE "roles" ADD CONSTRAINT "roles_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_tenant_id_role_id_fkey" FOREIGN KEY ("tenant_id", "role_id") REFERENCES "roles"("tenant_id", "id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_permission_id_fkey" FOREIGN KEY ("permission_id") REFERENCES "permissions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_tenant_id_role_id_fkey" FOREIGN KEY ("tenant_id", "role_id") REFERENCES "roles"("tenant_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "invitations" ADD CONSTRAINT "invitations_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tenant_counters" ADD CONSTRAINT "tenant_counters_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pipelines" ADD CONSTRAINT "pipelines_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pipeline_stages" ADD CONSTRAINT "pipeline_stages_tenant_id_pipeline_id_fkey" FOREIGN KEY ("tenant_id", "pipeline_id") REFERENCES "pipelines"("tenant_id", "id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "leads" ADD CONSTRAINT "leads_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "leads" ADD CONSTRAINT "leads_tenant_id_pipeline_id_fkey" FOREIGN KEY ("tenant_id", "pipeline_id") REFERENCES "pipelines"("tenant_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "leads" ADD CONSTRAINT "leads_tenant_id_stage_id_fkey" FOREIGN KEY ("tenant_id", "stage_id") REFERENCES "pipeline_stages"("tenant_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "leads" ADD CONSTRAINT "leads_owner_membership_id_fkey" FOREIGN KEY ("owner_membership_id") REFERENCES "memberships"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "leads" ADD CONSTRAINT "leads_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "memberships"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "contacts_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "contacts_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "companies"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "contacts_owner_membership_id_fkey" FOREIGN KEY ("owner_membership_id") REFERENCES "memberships"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "contacts_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "memberships"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "contacts_source_lead_id_fkey" FOREIGN KEY ("source_lead_id") REFERENCES "leads"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companies" ADD CONSTRAINT "companies_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companies" ADD CONSTRAINT "companies_owner_membership_id_fkey" FOREIGN KEY ("owner_membership_id") REFERENCES "memberships"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "companies" ADD CONSTRAINT "companies_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "memberships"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deals" ADD CONSTRAINT "deals_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deals" ADD CONSTRAINT "deals_tenant_id_pipeline_id_fkey" FOREIGN KEY ("tenant_id", "pipeline_id") REFERENCES "pipelines"("tenant_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deals" ADD CONSTRAINT "deals_tenant_id_stage_id_fkey" FOREIGN KEY ("tenant_id", "stage_id") REFERENCES "pipeline_stages"("tenant_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deals" ADD CONSTRAINT "deals_owner_membership_id_fkey" FOREIGN KEY ("owner_membership_id") REFERENCES "memberships"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deals" ADD CONSTRAINT "deals_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "companies"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deals" ADD CONSTRAINT "deals_primary_contact_id_fkey" FOREIGN KEY ("primary_contact_id") REFERENCES "contacts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "deals" ADD CONSTRAINT "deals_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES "leads"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activities" ADD CONSTRAINT "activities_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activities" ADD CONSTRAINT "activities_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES "leads"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activities" ADD CONSTRAINT "activities_contact_id_fkey" FOREIGN KEY ("contact_id") REFERENCES "contacts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activities" ADD CONSTRAINT "activities_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "companies"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activities" ADD CONSTRAINT "activities_deal_id_fkey" FOREIGN KEY ("deal_id") REFERENCES "deals"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activities" ADD CONSTRAINT "activities_task_id_fkey" FOREIGN KEY ("task_id") REFERENCES "tasks"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activities" ADD CONSTRAINT "activities_owner_membership_id_fkey" FOREIGN KEY ("owner_membership_id") REFERENCES "memberships"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activities" ADD CONSTRAINT "activities_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "memberships"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tasks" ADD CONSTRAINT "tasks_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tasks" ADD CONSTRAINT "tasks_assigned_membership_id_fkey" FOREIGN KEY ("assigned_membership_id") REFERENCES "memberships"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tasks" ADD CONSTRAINT "tasks_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "memberships"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tasks" ADD CONSTRAINT "tasks_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES "leads"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tasks" ADD CONSTRAINT "tasks_contact_id_fkey" FOREIGN KEY ("contact_id") REFERENCES "contacts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tasks" ADD CONSTRAINT "tasks_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "companies"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tasks" ADD CONSTRAINT "tasks_deal_id_fkey" FOREIGN KEY ("deal_id") REFERENCES "deals"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tasks" ADD CONSTRAINT "tasks_parent_task_id_fkey" FOREIGN KEY ("parent_task_id") REFERENCES "tasks"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notes" ADD CONSTRAINT "notes_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notes" ADD CONSTRAINT "notes_author_membership_id_fkey" FOREIGN KEY ("author_membership_id") REFERENCES "memberships"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notes" ADD CONSTRAINT "notes_lead_id_fkey" FOREIGN KEY ("lead_id") REFERENCES "leads"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notes" ADD CONSTRAINT "notes_contact_id_fkey" FOREIGN KEY ("contact_id") REFERENCES "contacts"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notes" ADD CONSTRAINT "notes_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "companies"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notes" ADD CONSTRAINT "notes_deal_id_fkey" FOREIGN KEY ("deal_id") REFERENCES "deals"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "custom_field_values" ADD CONSTRAINT "custom_field_values_tenant_id_custom_field_id_fkey" FOREIGN KEY ("tenant_id", "custom_field_id") REFERENCES "custom_fields"("tenant_id", "id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workflow_runs" ADD CONSTRAINT "workflow_runs_tenant_id_workflow_id_fkey" FOREIGN KEY ("tenant_id", "workflow_id") REFERENCES "workflows"("tenant_id", "id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "files" ADD CONSTRAINT "files_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_events" ADD CONSTRAINT "audit_events_tenant_id_fkey" FOREIGN KEY ("tenant_id") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;


-- ---------------------------------------------------------------------------
-- Closed vocabularies (ERD §1: text + CHECK, never a PG enum)
-- ---------------------------------------------------------------------------
ALTER TABLE tenants ADD CONSTRAINT tenants_status_check CHECK (status IN ('trial','active','suspended','closed'));
ALTER TABLE tenants ADD CONSTRAINT tenants_country_check CHECK (country_code ~ '^[A-Z]{2}$');
ALTER TABLE tenants ADD CONSTRAINT tenants_currency_check CHECK (default_currency ~ '^[A-Z]{3}$');
ALTER TABLE tenants ADD CONSTRAINT tenants_slug_check CHECK (slug ~ '^[a-z0-9](?:[a-z0-9-]{1,38}[a-z0-9])$');

ALTER TABLE users ADD CONSTRAINT users_status_check CHECK (status IN ('invited','active','disabled'));
ALTER TABLE users ADD CONSTRAINT users_phone_check CHECK (phone_e164 IS NULL OR phone_e164 ~ '^\+[1-9][0-9]{7,14}$');
ALTER TABLE users ADD CONSTRAINT users_email_check CHECK (email = lower(email));

ALTER TABLE memberships ADD CONSTRAINT memberships_status_check CHECK (status IN ('invited','active','suspended','removed'));

ALTER TABLE roles ADD CONSTRAINT roles_key_check CHECK (key ~ '^[a-z][a-z0-9_]{1,40}$');
ALTER TABLE role_permissions ADD CONSTRAINT role_permissions_pk_guard CHECK (true);

ALTER TABLE pipelines ADD CONSTRAINT pipelines_entity_check CHECK (entity_type IN ('lead','deal'));

ALTER TABLE pipeline_stages ADD CONSTRAINT stages_category_check CHECK (category IN ('open','won','lost'));
ALTER TABLE pipeline_stages ADD CONSTRAINT stages_probability_check CHECK (probability BETWEEN 0 AND 100);
ALTER TABLE pipeline_stages ADD CONSTRAINT stages_position_check CHECK (position >= 0);

ALTER TABLE leads ADD CONSTRAINT leads_source_check CHECK (source IN ('website','whatsapp','facebook','instagram','referral','walk_in','call','import','manual'));
ALTER TABLE leads ADD CONSTRAINT leads_status_check CHECK (status IN ('open','converted','lost','archived'));
ALTER TABLE leads ADD CONSTRAINT leads_score_check CHECK (score IS NULL OR score BETWEEN 0 AND 100);
ALTER TABLE leads ADD CONSTRAINT leads_budget_check CHECK (budget_amount IS NULL OR budget_amount >= 0);
ALTER TABLE leads ADD CONSTRAINT leads_budget_currency_check CHECK (budget_amount IS NULL OR budget_currency IS NOT NULL);
ALTER TABLE leads ADD CONSTRAINT leads_currency_check CHECK (budget_currency IS NULL OR budget_currency ~ '^[A-Z]{3}$');
ALTER TABLE leads ADD CONSTRAINT leads_unit_type_check CHECK (unit_type IS NULL OR unit_type IN ('apartment','villa','office','shop','land'));
ALTER TABLE leads ADD CONSTRAINT leads_phone_check CHECK (phone_e164 IS NULL OR phone_e164 ~ '^\+[1-9][0-9]{7,14}$');

ALTER TABLE contacts ADD CONSTRAINT contacts_phone_check CHECK (phone_e164 IS NULL OR phone_e164 ~ '^\+[1-9][0-9]{7,14}$');

ALTER TABLE companies ADD CONSTRAINT companies_size_check CHECK (size_band IS NULL OR size_band IN ('1-10','11-50','51-200','201+'));

ALTER TABLE deals ADD CONSTRAINT deals_status_check CHECK (status IN ('open','won','lost'));
ALTER TABLE deals ADD CONSTRAINT deals_probability_check CHECK (probability BETWEEN 0 AND 100);
ALTER TABLE deals ADD CONSTRAINT deals_amount_check CHECK (amount IS NULL OR amount >= 0);
ALTER TABLE deals ADD CONSTRAINT deals_currency_check CHECK (currency ~ '^[A-Z]{3}$');
ALTER TABLE deals ADD CONSTRAINT deals_won_check CHECK (status <> 'won' OR won_at IS NOT NULL);
ALTER TABLE deals ADD CONSTRAINT deals_lost_check CHECK (status <> 'lost' OR lost_at IS NOT NULL);

ALTER TABLE activities ADD CONSTRAINT activities_type_check CHECK (type IN ('call','whatsapp','sms','email','meeting','viewing','note','stage_change','assignment','system'));
ALTER TABLE activities ADD CONSTRAINT activities_direction_check CHECK (direction IS NULL OR direction IN ('inbound','outbound','internal'));
ALTER TABLE activities ADD CONSTRAINT activities_source_check CHECK (source IN ('manual','whatsapp','import','workflow','api'));
ALTER TABLE activities ADD CONSTRAINT activities_attached_check CHECK (num_nonnulls(lead_id, contact_id, company_id, deal_id, task_id) >= 1);
ALTER TABLE activities ADD CONSTRAINT activities_duration_check CHECK (duration_seconds IS NULL OR duration_seconds >= 0);

ALTER TABLE tasks ADD CONSTRAINT tasks_type_check CHECK (type IN ('task','call','follow_up','meeting','viewing'));
ALTER TABLE tasks ADD CONSTRAINT tasks_status_check CHECK (status IN ('open','in_progress','done','cancelled'));
ALTER TABLE tasks ADD CONSTRAINT tasks_priority_check CHECK (priority IN ('low','normal','high','urgent'));
ALTER TABLE tasks ADD CONSTRAINT tasks_single_parent_check CHECK (num_nonnulls(lead_id, contact_id, company_id, deal_id) <= 1);
ALTER TABLE tasks ADD CONSTRAINT tasks_done_check CHECK (status <> 'done' OR completed_at IS NOT NULL);

ALTER TABLE notes ADD CONSTRAINT notes_visibility_check CHECK (visibility IN ('team','private'));
ALTER TABLE notes ADD CONSTRAINT notes_single_parent_check CHECK (num_nonnulls(lead_id, contact_id, company_id, deal_id) = 1);

ALTER TABLE custom_fields ADD CONSTRAINT custom_fields_type_check CHECK (data_type IN ('text','long_text','number','decimal','boolean','date','datetime','email','phone','url','single_select','multi_select','relationship'));
ALTER TABLE custom_fields ADD CONSTRAINT custom_fields_entity_check CHECK (entity_type IN ('lead','contact','company','deal','task'));
ALTER TABLE custom_fields ADD CONSTRAINT custom_fields_options_check CHECK (data_type NOT IN ('single_select','multi_select') OR options IS NOT NULL);
ALTER TABLE custom_field_values ADD CONSTRAINT custom_field_values_one_value_check CHECK (num_nonnulls(value_text, value_number, value_boolean, value_date, value_timestamptz, value_jsonb) = 1);

ALTER TABLE workflows ADD CONSTRAINT workflows_trigger_check CHECK (trigger_type IN ('record_created','record_updated','stage_changed','field_changed','schedule','inactivity','inbound_message'));
ALTER TABLE workflow_runs ADD CONSTRAINT workflow_runs_status_check CHECK (status IN ('queued','running','succeeded','failed','skipped','cancelled'));

ALTER TABLE notifications ADD CONSTRAINT notifications_channel_check CHECK (channel IN ('in_app','email','push','whatsapp'));
ALTER TABLE notifications ADD CONSTRAINT notifications_status_check CHECK (status IN ('unread','read','archived'));

ALTER TABLE files ADD CONSTRAINT files_size_check CHECK (byte_size > 0 AND byte_size <= 26214400);
ALTER TABLE files ADD CONSTRAINT files_scan_check CHECK (scan_status IN ('pending','clean','infected','failed'));
ALTER TABLE files ADD CONSTRAINT files_visibility_check CHECK (visibility IN ('tenant','private'));

ALTER TABLE audit_events ADD CONSTRAINT audit_actor_check CHECK (actor_kind IN ('user','system','platform_admin','workflow'));

-- ---------------------------------------------------------------------------
-- Uniqueness that Prisma cannot model (case-insensitive, partial)
-- ---------------------------------------------------------------------------
CREATE UNIQUE INDEX users_email_lower_key ON users (lower(email));
CREATE UNIQUE INDEX tenants_slug_lower_key ON tenants (lower(slug));

-- Exactly one default pipeline per tenant and entity type.
CREATE UNIQUE INDEX pipelines_one_default_key
  ON pipelines (tenant_id, entity_type) WHERE is_default AND deleted_at IS NULL;

-- A lead converts to at most one contact.
CREATE UNIQUE INDEX contacts_source_lead_key
  ON contacts (tenant_id, source_lead_id) WHERE source_lead_id IS NOT NULL AND deleted_at IS NULL;

-- Company identity inside a tenant.
CREATE UNIQUE INDEX companies_domain_key
  ON companies (tenant_id, lower(domain)) WHERE domain IS NOT NULL AND deleted_at IS NULL;
CREATE UNIQUE INDEX companies_name_key
  ON companies (tenant_id, lower(name)) WHERE deleted_at IS NULL;

-- Duplicate detection on the lead phone number: an index, not a constraint. The ERD
-- decision (D-06) is warn-and-allow, so the API returns candidates instead of blocking.
CREATE INDEX leads_tenant_phone_key
  ON leads (tenant_id, phone_e164) WHERE phone_e164 IS NOT NULL AND deleted_at IS NULL;

-- Idempotent webhook ingestion.
CREATE UNIQUE INDEX activities_external_ref_key
  ON activities (tenant_id, source, external_ref) WHERE external_ref IS NOT NULL;

-- ---------------------------------------------------------------------------
-- Tenant isolation: RLS for the application role
-- ---------------------------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'crm_app') THEN
    -- Development default. Rotate in every real environment:
    --   ALTER ROLE crm_app PASSWORD '<secret>';
    CREATE ROLE crm_app LOGIN PASSWORD 'crm_app';
  END IF;
END $$;

GRANT USAGE ON SCHEMA public TO crm_app;
GRANT USAGE ON SCHEMA app TO crm_app;
GRANT EXECUTE ON FUNCTION app.uuidv7() TO crm_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO crm_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO crm_app;

-- The audit trail is append-only for the application role.
REVOKE UPDATE, DELETE ON audit_events FROM crm_app;

DO $$
DECLARE
  tbl text;
  tenant_tables text[] := ARRAY[
    'memberships','roles','role_permissions','tenant_counters',
    'pipelines','pipeline_stages','leads','contacts','companies','deals',
    'activities','tasks','notes','custom_fields','custom_field_values',
    'workflows','workflow_runs','notifications','files','audit_events'
  ];
BEGIN
  FOREACH tbl IN ARRAY tenant_tables LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', tbl);
    EXECUTE format($f$
      CREATE POLICY tenant_isolation ON %I
        USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
        WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
    $f$, tbl);
  END LOOP;
END $$;

-- Membership discovery during login happens before a tenant is known: a person may
-- read their own memberships. Everything else still needs the tenant setting.
CREATE POLICY membership_self ON memberships
  USING (user_id = NULLIF(current_setting('app.user_id', true), '')::uuid);


-- Server-side defaults so raw SQL and seeds behave like the API (Prisma's @updatedAt
-- is client-side; the database must not accept a row without them).
DO $$
DECLARE
  col record;
BEGIN
  FOR col IN
    SELECT table_name, column_name FROM information_schema.columns
    WHERE table_schema = 'public' AND column_name IN ('created_at','updated_at')
  LOOP
    EXECUTE format('ALTER TABLE %I ALTER COLUMN %I SET DEFAULT now()', col.table_name, col.column_name);
  END LOOP;
END $$;

-- The tenant registry itself: a tenant row is visible only to that tenant's requests.
ALTER TABLE tenants ENABLE ROW LEVEL SECURITY;
CREATE POLICY tenant_isolation ON tenants
  USING (id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

-- sessions and invitations are deliberately outside RLS: they are read by token hash
-- before a tenant context exists (refresh, invitation acceptance). Both store only
-- hashes and expiry, and every tenant-scoped read of them is filtered in the service.
