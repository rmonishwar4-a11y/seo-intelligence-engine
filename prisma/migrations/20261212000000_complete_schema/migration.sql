-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "RoleName" AS ENUM ('ADMIN', 'SEO_MANAGER', 'CONTENT_EDITOR', 'ANALYST', 'VIEWER');

-- CreateEnum
CREATE TYPE "JobStatus" AS ENUM ('QUEUED', 'RUNNING', 'COMPLETED', 'FAILED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "OutboxStatus" AS ENUM ('PENDING', 'PUBLISHED', 'FAILED');

-- CreateEnum
CREATE TYPE "SearchIntent" AS ENUM ('INFORMATIONAL', 'NAVIGATIONAL', 'COMMERCIAL', 'TRANSACTIONAL');

-- CreateEnum
CREATE TYPE "IssueStatus" AS ENUM ('OPEN', 'ACKNOWLEDGED', 'FIXED', 'REGRESSED', 'IGNORED');

-- CreateEnum
CREATE TYPE "BriefStatus" AS ENUM ('DRAFT', 'REVIEW', 'APPROVED', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "BacklinkChangeType" AS ENUM ('NEW', 'LOST', 'CHANGED', 'UNCHANGED');

-- CreateEnum
CREATE TYPE "TaskStatus" AS ENUM ('OPEN', 'IN_PROGRESS', 'IN_REVIEW', 'DONE', 'CANCELLED');

-- CreateEnum
CREATE TYPE "CrawlScopeMode" AS ENUM ('HOST', 'DOMAIN', 'ALLOWLIST');

-- CreateEnum
CREATE TYPE "DeviceType" AS ENUM ('DESKTOP', 'MOBILE', 'TABLET');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "email" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "display_name" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "organizations" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "organizations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "roles" (
    "id" UUID NOT NULL,
    "name" "RoleName" NOT NULL,
    "description" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "roles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permissions" (
    "id" UUID NOT NULL,
    "key" TEXT NOT NULL,
    "description" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "permissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "role_permissions" (
    "role_id" UUID NOT NULL,
    "permission_id" UUID NOT NULL,

    CONSTRAINT "role_permissions_pkey" PRIMARY KEY ("role_id","permission_id")
);

-- CreateTable
CREATE TABLE "memberships" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "role_id" UUID NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "memberships_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "refresh_tokens" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "token_hash" TEXT NOT NULL,
    "expires_at" TIMESTAMP(3) NOT NULL,
    "revoked_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "refresh_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_logs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "actor_id" UUID,
    "action" TEXT NOT NULL,
    "resource_type" TEXT NOT NULL,
    "resource_id" UUID NOT NULL,
    "metadata" JSONB NOT NULL DEFAULT '{}',
    "request_id" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "seo_projects" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "hostname" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "seo_projects_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "verified_domains" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "hostname" TEXT NOT NULL,
    "verification_method" TEXT NOT NULL,
    "verified_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "verified_domains_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "project_settings" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "timezone" TEXT NOT NULL DEFAULT 'UTC',
    "locale" TEXT NOT NULL DEFAULT 'en-US',
    "settings" JSONB NOT NULL DEFAULT '{}',
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "project_settings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "crawl_configs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "scope_mode" "CrawlScopeMode" NOT NULL DEFAULT 'HOST',
    "allowlist" JSONB NOT NULL DEFAULT '[]',
    "exclusions" JSONB NOT NULL DEFAULT '[]',
    "max_depth" INTEGER NOT NULL DEFAULT 3,
    "max_pages" INTEGER NOT NULL DEFAULT 1000,
    "concurrency" INTEGER NOT NULL DEFAULT 4,
    "timeout_ms" INTEGER NOT NULL DEFAULT 15000,
    "rate_limit_rps" DECIMAL(8,2) NOT NULL DEFAULT 2,
    "respect_robots" BOOLEAN NOT NULL DEFAULT true,
    "redirect_cap" INTEGER NOT NULL DEFAULT 5,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "crawl_configs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "crawl_runs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "status" "JobStatus" NOT NULL DEFAULT 'QUEUED',
    "configSnapshot" JSONB NOT NULL,
    "started_at" TIMESTAMP(3),
    "completed_at" TIMESTAMP(3),
    "error" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "crawl_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "crawled_pages" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "crawl_run_id" UUID NOT NULL,
    "url" TEXT NOT NULL,
    "status_code" INTEGER,
    "content_type" TEXT,
    "canonical_url" TEXT,
    "title" TEXT,
    "description" TEXT,
    "h1" TEXT,
    "word_count" INTEGER,
    "language" TEXT,
    "crawled_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "crawled_pages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "page_resources" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "page_id" UUID NOT NULL,
    "resource_url" TEXT NOT NULL,
    "resource_type" TEXT NOT NULL,
    "status_code" INTEGER,
    "byte_size" INTEGER,
    "fetched_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "page_resources_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "crawl_errors" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "crawl_run_id" UUID NOT NULL,
    "url" TEXT NOT NULL,
    "error_code" TEXT NOT NULL,
    "message" TEXT NOT NULL,
    "occurred_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "crawl_errors_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "keywords" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "term" TEXT NOT NULL,
    "locale" TEXT NOT NULL DEFAULT 'en-US',
    "language" TEXT NOT NULL DEFAULT 'en',
    "intent" "SearchIntent",
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "keywords_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "keyword_metrics" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "keyword_id" UUID NOT NULL,
    "provider" TEXT NOT NULL,
    "search_volume" INTEGER,
    "difficulty" DECIMAL(5,2),
    "cpc" DECIMAL(12,4),
    "currency" TEXT,
    "unit" TEXT NOT NULL DEFAULT 'count',
    "source_version" TEXT NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "captured_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "payload" JSONB,

    CONSTRAINT "keyword_metrics_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "keyword_clusters" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "algorithm" TEXT NOT NULL,
    "model_version" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "keyword_clusters_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cluster_memberships" (
    "cluster_id" UUID NOT NULL,
    "keyword_id" UUID NOT NULL,
    "score" DECIMAL(5,4) NOT NULL,

    CONSTRAINT "cluster_memberships_pkey" PRIMARY KEY ("cluster_id","keyword_id")
);

-- CreateTable
CREATE TABLE "keyword_sources" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "keyword_id" UUID NOT NULL,
    "provider" TEXT NOT NULL,
    "source_url" TEXT,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "payload" JSONB,

    CONSTRAINT "keyword_sources_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "competitor_domains" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "domain" TEXT NOT NULL,
    "source" TEXT NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "competitor_domains_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "serp_snapshots" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "keyword_id" UUID NOT NULL,
    "locale" TEXT NOT NULL,
    "language" TEXT NOT NULL,
    "device" "DeviceType" NOT NULL,
    "provider" TEXT NOT NULL,
    "provider_version" TEXT NOT NULL,
    "fetched_at" TIMESTAMP(3) NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "payload" JSONB NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "serp_snapshots_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "serp_results" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "snapshot_id" UUID NOT NULL,
    "competitor_id" UUID,
    "position" INTEGER NOT NULL,
    "url" TEXT NOT NULL,
    "title" TEXT,
    "snippet" TEXT,
    "result_type" TEXT NOT NULL DEFAULT 'organic',
    "features" JSONB NOT NULL DEFAULT '{}',

    CONSTRAINT "serp_results_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "competitor_keyword_gaps" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "competitor_id" UUID NOT NULL,
    "keyword_id" UUID NOT NULL,
    "gap_score" DECIMAL(5,2) NOT NULL,
    "capture_timestamp" TIMESTAMP(3) NOT NULL,
    "source_version" TEXT NOT NULL,
    "evidence" JSONB NOT NULL DEFAULT '{}',

    CONSTRAINT "competitor_keyword_gaps_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_rules" (
    "id" UUID NOT NULL,
    "organization_id" UUID,
    "seo_project_id" UUID,
    "rule_key" TEXT NOT NULL,
    "rule_version" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "severity" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "config" JSONB NOT NULL DEFAULT '{}',

    CONSTRAINT "audit_rules_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_runs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "crawl_run_id" UUID,
    "status" "JobStatus" NOT NULL DEFAULT 'QUEUED',
    "rule_set_version" TEXT NOT NULL,
    "score" INTEGER,
    "summary" JSONB,
    "started_at" TIMESTAMP(3),
    "completed_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "seo_issues" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "audit_run_id" UUID NOT NULL,
    "rule_key" TEXT NOT NULL,
    "rule_version" TEXT NOT NULL,
    "status" "IssueStatus" NOT NULL DEFAULT 'OPEN',
    "severity" TEXT NOT NULL,
    "page_url" TEXT,
    "recommendation" JSONB NOT NULL,
    "first_seen_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_seen_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "seo_issues_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "issue_evidence" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "issue_id" UUID NOT NULL,
    "evidence" JSONB NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "rule_version" TEXT NOT NULL,

    CONSTRAINT "issue_evidence_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "issue_status_history" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "issue_id" UUID NOT NULL,
    "from_status" "IssueStatus",
    "to_status" "IssueStatus" NOT NULL,
    "changed_by" UUID,
    "reason" TEXT,
    "changed_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "issue_status_history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "page_analysis_runs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "page_url" TEXT NOT NULL,
    "status" "JobStatus" NOT NULL DEFAULT 'QUEUED',
    "rule_set_version" TEXT NOT NULL,
    "fetched_at" TIMESTAMP(3),
    "completed_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "page_analysis_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "page_elements" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "run_id" UUID NOT NULL,
    "element_type" TEXT NOT NULL,
    "value" TEXT,
    "attributes" JSONB NOT NULL DEFAULT '{}',
    "position" INTEGER,

    CONSTRAINT "page_elements_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "onpage_findings" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "run_id" UUID NOT NULL,
    "rule_key" TEXT NOT NULL,
    "rule_version" TEXT NOT NULL,
    "severity" TEXT NOT NULL,
    "evidence" JSONB NOT NULL,
    "recommendation" JSONB NOT NULL,

    CONSTRAINT "onpage_findings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "onpage_score_history" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "page_url" TEXT NOT NULL,
    "score" DECIMAL(5,2) NOT NULL,
    "rubric_version" TEXT NOT NULL,
    "captured_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "onpage_score_history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "scoring_rubrics" (
    "id" UUID NOT NULL,
    "organization_id" UUID,
    "seo_project_id" UUID,
    "name" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "factors" JSONB NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "scoring_rubrics_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "prompt_versions" (
    "id" UUID NOT NULL,
    "organization_id" UUID,
    "seo_project_id" UUID,
    "key" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "template_text" TEXT NOT NULL,
    "model_target" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "prompt_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "content_briefs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "target_keyword" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "status" "BriefStatus" NOT NULL DEFAULT 'DRAFT',
    "brief_payload" JSONB NOT NULL,
    "prompt_version" TEXT NOT NULL,
    "model_version" TEXT NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "content_briefs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "content_brief_sections" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "brief_id" UUID NOT NULL,
    "heading" TEXT NOT NULL,
    "instructions" TEXT NOT NULL,
    "position" INTEGER NOT NULL,
    "evidence" JSONB NOT NULL DEFAULT '{}',

    CONSTRAINT "content_brief_sections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "brief_sources" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "brief_id" UUID NOT NULL,
    "source_url" TEXT NOT NULL,
    "source_type" TEXT NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "evidence" JSONB NOT NULL,

    CONSTRAINT "brief_sources_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "brief_versions" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "brief_id" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "payload" JSONB NOT NULL,
    "prompt_version" TEXT NOT NULL,
    "model_version" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "brief_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "content_drafts" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "brief_id" UUID,
    "status" "TaskStatus" NOT NULL DEFAULT 'OPEN',
    "title" TEXT NOT NULL,
    "body_markdown" TEXT NOT NULL,
    "prompt_version" TEXT NOT NULL,
    "model_version" TEXT NOT NULL,
    "provenance" JSONB NOT NULL,
    "approved_at" TIMESTAMP(3),
    "published_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "content_drafts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "content_sections" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "draft_id" UUID NOT NULL,
    "heading" TEXT,
    "body_markdown" TEXT NOT NULL,
    "position" INTEGER NOT NULL,
    "provenance" JSONB NOT NULL,

    CONSTRAINT "content_sections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "content_reviews" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "draft_id" UUID NOT NULL,
    "reviewer_id" UUID NOT NULL,
    "decision" TEXT NOT NULL,
    "comments" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "content_reviews_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ai_requests" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "provider" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "prompt_version" TEXT NOT NULL,
    "request_payload" JSONB NOT NULL,
    "response_payload" JSONB,
    "status" "JobStatus" NOT NULL DEFAULT 'QUEUED',
    "input_tokens" INTEGER,
    "output_tokens" INTEGER,
    "requested_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completed_at" TIMESTAMP(3),

    CONSTRAINT "ai_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "optimization_runs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "content_draft_id" UUID NOT NULL,
    "rubric_version" TEXT NOT NULL,
    "score" DECIMAL(5,2) NOT NULL,
    "status" "JobStatus" NOT NULL DEFAULT 'QUEUED',
    "started_at" TIMESTAMP(3),
    "completed_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "optimization_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "optimization_factors" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "run_id" UUID NOT NULL,
    "factor_key" TEXT NOT NULL,
    "score" DECIMAL(5,2) NOT NULL,
    "weight" DECIMAL(5,4) NOT NULL,
    "evidence" JSONB NOT NULL,

    CONSTRAINT "optimization_factors_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "content_recommendations" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "run_id" UUID NOT NULL,
    "recommendation" TEXT NOT NULL,
    "evidence" JSONB NOT NULL,
    "priority" INTEGER NOT NULL,
    "rule_version" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "content_recommendations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "internal_link_nodes" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "url" TEXT NOT NULL,
    "node_type" TEXT NOT NULL,
    "first_seen_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_seen_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "internal_link_nodes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "internal_link_edges" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "source_url" TEXT NOT NULL,
    "target_url" TEXT NOT NULL,
    "anchor_text" TEXT NOT NULL,
    "nofollow" BOOLEAN NOT NULL DEFAULT false,
    "first_seen_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_seen_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "internal_link_edges_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "link_opportunities" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "source_url" TEXT NOT NULL,
    "target_url" TEXT NOT NULL,
    "anchor_text" TEXT NOT NULL,
    "score" DECIMAL(5,2) NOT NULL,
    "evidence" JSONB NOT NULL,
    "rule_version" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "link_opportunities_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "link_change_reviews" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "opportunity_id" UUID NOT NULL,
    "reviewer_id" UUID,
    "decision" TEXT NOT NULL,
    "reason" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "link_change_reviews_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "backlink_sources" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "provider" TEXT NOT NULL,
    "domain" TEXT NOT NULL,
    "source_version" TEXT NOT NULL,
    "connected_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "backlink_sources_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "backlink_snapshots" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "source_id" UUID NOT NULL,
    "fetched_at" TIMESTAMP(3) NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "provider_version" TEXT NOT NULL,
    "payload" JSONB NOT NULL,

    CONSTRAINT "backlink_snapshots_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "backlinks" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "snapshot_id" UUID NOT NULL,
    "source_domain" TEXT NOT NULL,
    "source_url" TEXT NOT NULL,
    "target_url" TEXT NOT NULL,
    "anchor_text" TEXT,
    "dofollow" BOOLEAN NOT NULL DEFAULT true,
    "first_seen_at" TIMESTAMP(3) NOT NULL,
    "last_seen_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "backlinks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "backlink_changes" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "backlink_id" UUID NOT NULL,
    "change_type" "BacklinkChangeType" NOT NULL,
    "observed_at" TIMESTAMP(3) NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "evidence" JSONB NOT NULL,

    CONSTRAINT "backlink_changes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "backlink_reviews" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "backlink_id" UUID NOT NULL,
    "reviewer_id" UUID,
    "decision" TEXT NOT NULL,
    "reason" TEXT,
    "reviewed_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "backlink_reviews_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rank_tracking_sets" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "locale" TEXT NOT NULL,
    "language" TEXT NOT NULL,
    "device" "DeviceType" NOT NULL,
    "search_engine" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rank_tracking_sets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rank_observations" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "tracking_set_id" UUID NOT NULL,
    "keyword_id" UUID NOT NULL,
    "position" DECIMAL(6,2),
    "url" TEXT,
    "provider" TEXT NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "captured_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "payload" JSONB,

    CONSTRAINT "rank_observations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rank_alert_rules" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "tracking_set_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "threshold" DECIMAL(6,2) NOT NULL,
    "direction" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rank_alert_rules_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rank_alerts" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "rule_id" UUID NOT NULL,
    "observation_id" UUID NOT NULL,
    "status" "TaskStatus" NOT NULL DEFAULT 'OPEN',
    "evidence" JSONB NOT NULL,
    "triggered_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rank_alerts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "search_console_connections" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "property_url" TEXT NOT NULL,
    "provider" TEXT NOT NULL DEFAULT 'google',
    "credential_ref" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "last_synced_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "search_console_connections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "organic_metrics" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "metric_name" TEXT NOT NULL,
    "value" DECIMAL(20,4) NOT NULL,
    "unit" TEXT NOT NULL,
    "source" TEXT NOT NULL,
    "source_version" TEXT NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "captured_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "organic_metrics_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "analytics_dimensions" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "data_type" TEXT NOT NULL,
    "description" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "analytics_dimensions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "analytics_snapshots" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "connection_id" UUID,
    "dimension_id" UUID,
    "metric_name" TEXT NOT NULL,
    "dimensions" JSONB NOT NULL,
    "value" DECIMAL(20,4) NOT NULL,
    "unit" TEXT NOT NULL,
    "locale" TEXT,
    "source" TEXT NOT NULL,
    "provider_version" TEXT NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "captured_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "analytics_snapshots_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_runs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "report_type" TEXT NOT NULL,
    "status" "JobStatus" NOT NULL DEFAULT 'QUEUED',
    "parameters" JSONB NOT NULL,
    "started_at" TIMESTAMP(3),
    "completed_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "report_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "dashboard_views" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "layout" JSONB NOT NULL,
    "is_default" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "dashboard_views_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_definitions" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID,
    "name" TEXT NOT NULL,
    "query_definition" JSONB NOT NULL,
    "version" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "report_definitions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "report_exports" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "run_id" UUID NOT NULL,
    "format" TEXT NOT NULL,
    "storage_ref" TEXT NOT NULL,
    "file_size" INTEGER,
    "checksum" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "report_exports_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "seo_recommendations" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "type" TEXT NOT NULL,
    "priority" INTEGER NOT NULL,
    "status" "TaskStatus" NOT NULL DEFAULT 'OPEN',
    "proposed_action" JSONB NOT NULL,
    "rule_version" TEXT NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,
    "approved_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "seo_recommendations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "recommendation_evidence" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "recommendation_id" UUID NOT NULL,
    "evidence" JSONB NOT NULL,
    "rule_version" TEXT NOT NULL,
    "source_timestamp" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "recommendation_evidence_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "seo_tasks" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "recommendation_id" UUID,
    "title" TEXT NOT NULL,
    "status" "TaskStatus" NOT NULL DEFAULT 'OPEN',
    "assignee_id" UUID,
    "due_at" TIMESTAMP(3),
    "metadata" JSONB NOT NULL DEFAULT '{}',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "seo_tasks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workflow_definitions" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID,
    "name" TEXT NOT NULL,
    "version" TEXT NOT NULL,
    "states" JSONB NOT NULL,
    "transitions" JSONB NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "workflow_definitions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workflow_runs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "seo_project_id" UUID NOT NULL,
    "definition_id" UUID NOT NULL,
    "aggregate_type" TEXT NOT NULL,
    "aggregate_id" UUID NOT NULL,
    "current_state" TEXT NOT NULL,
    "payload" JSONB NOT NULL,
    "started_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completed_at" TIMESTAMP(3),

    CONSTRAINT "workflow_runs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "outbox_events" (
    "id" UUID NOT NULL,
    "event_id" UUID NOT NULL,
    "event_type" TEXT NOT NULL,
    "aggregate_id" UUID NOT NULL,
    "schema_version" INTEGER NOT NULL,
    "correlation_id" UUID NOT NULL,
    "payload" JSONB NOT NULL,
    "occurred_at" TIMESTAMP(3) NOT NULL,
    "status" "OutboxStatus" NOT NULL DEFAULT 'PENDING',
    "published_at" TIMESTAMP(3),
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "last_error" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "outbox_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "processed_events" (
    "id" UUID NOT NULL,
    "event_id" UUID NOT NULL,
    "consumer_name" TEXT NOT NULL,
    "idempotency_key" TEXT NOT NULL,
    "processed_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "processed_events_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "organizations_slug_key" ON "organizations"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "roles_name_key" ON "roles"("name");

-- CreateIndex
CREATE UNIQUE INDEX "permissions_key_key" ON "permissions"("key");

-- CreateIndex
CREATE INDEX "role_permissions_permission_id_idx" ON "role_permissions"("permission_id");

-- CreateIndex
CREATE INDEX "memberships_organization_id_role_id_idx" ON "memberships"("organization_id", "role_id");

-- CreateIndex
CREATE INDEX "memberships_user_id_idx" ON "memberships"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "memberships_organization_id_user_id_key" ON "memberships"("organization_id", "user_id");

-- CreateIndex
CREATE UNIQUE INDEX "refresh_tokens_token_hash_key" ON "refresh_tokens"("token_hash");

-- CreateIndex
CREATE INDEX "refresh_tokens_user_id_revoked_at_idx" ON "refresh_tokens"("user_id", "revoked_at");

-- CreateIndex
CREATE INDEX "audit_logs_organization_id_created_at_idx" ON "audit_logs"("organization_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_logs_actor_id_created_at_idx" ON "audit_logs"("actor_id", "created_at");

-- CreateIndex
CREATE INDEX "seo_projects_organization_id_is_active_idx" ON "seo_projects"("organization_id", "is_active");

-- CreateIndex
CREATE INDEX "seo_projects_organization_id_created_at_idx" ON "seo_projects"("organization_id", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "seo_projects_organization_id_hostname_key" ON "seo_projects"("organization_id", "hostname");

-- CreateIndex
CREATE INDEX "verified_domains_organization_id_seo_project_id_idx" ON "verified_domains"("organization_id", "seo_project_id");

-- CreateIndex
CREATE UNIQUE INDEX "verified_domains_seo_project_id_hostname_key" ON "verified_domains"("seo_project_id", "hostname");

-- CreateIndex
CREATE UNIQUE INDEX "project_settings_seo_project_id_key" ON "project_settings"("seo_project_id");

-- CreateIndex
CREATE INDEX "project_settings_organization_id_seo_project_id_idx" ON "project_settings"("organization_id", "seo_project_id");

-- CreateIndex
CREATE INDEX "crawl_configs_organization_id_seo_project_id_is_active_idx" ON "crawl_configs"("organization_id", "seo_project_id", "is_active");

-- CreateIndex
CREATE INDEX "crawl_runs_organization_id_seo_project_id_created_at_idx" ON "crawl_runs"("organization_id", "seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "crawl_runs_seo_project_id_status_created_at_idx" ON "crawl_runs"("seo_project_id", "status", "created_at");

-- CreateIndex
CREATE INDEX "crawled_pages_organization_id_seo_project_id_crawled_at_idx" ON "crawled_pages"("organization_id", "seo_project_id", "crawled_at");

-- CreateIndex
CREATE INDEX "crawled_pages_seo_project_id_status_code_idx" ON "crawled_pages"("seo_project_id", "status_code");

-- CreateIndex
CREATE UNIQUE INDEX "crawled_pages_crawl_run_id_url_key" ON "crawled_pages"("crawl_run_id", "url");

-- CreateIndex
CREATE INDEX "page_resources_organization_id_seo_project_id_fetched_at_idx" ON "page_resources"("organization_id", "seo_project_id", "fetched_at");

-- CreateIndex
CREATE INDEX "page_resources_page_id_resource_type_idx" ON "page_resources"("page_id", "resource_type");

-- CreateIndex
CREATE INDEX "crawl_errors_organization_id_seo_project_id_occurred_at_idx" ON "crawl_errors"("organization_id", "seo_project_id", "occurred_at");

-- CreateIndex
CREATE INDEX "crawl_errors_crawl_run_id_error_code_idx" ON "crawl_errors"("crawl_run_id", "error_code");

-- CreateIndex
CREATE INDEX "keywords_organization_id_seo_project_id_intent_idx" ON "keywords"("organization_id", "seo_project_id", "intent");

-- CreateIndex
CREATE UNIQUE INDEX "keywords_seo_project_id_term_locale_key" ON "keywords"("seo_project_id", "term", "locale");

-- CreateIndex
CREATE INDEX "keyword_metrics_organization_id_seo_project_id_captured_at_idx" ON "keyword_metrics"("organization_id", "seo_project_id", "captured_at");

-- CreateIndex
CREATE INDEX "keyword_metrics_keyword_id_provider_source_timestamp_idx" ON "keyword_metrics"("keyword_id", "provider", "source_timestamp");

-- CreateIndex
CREATE INDEX "keyword_clusters_organization_id_seo_project_id_created_at_idx" ON "keyword_clusters"("organization_id", "seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "keyword_sources_organization_id_seo_project_id_source_times_idx" ON "keyword_sources"("organization_id", "seo_project_id", "source_timestamp");

-- CreateIndex
CREATE INDEX "keyword_sources_keyword_id_provider_idx" ON "keyword_sources"("keyword_id", "provider");

-- CreateIndex
CREATE INDEX "competitor_domains_organization_id_seo_project_id_idx" ON "competitor_domains"("organization_id", "seo_project_id");

-- CreateIndex
CREATE UNIQUE INDEX "competitor_domains_seo_project_id_domain_key" ON "competitor_domains"("seo_project_id", "domain");

-- CreateIndex
CREATE INDEX "serp_snapshots_organization_id_seo_project_id_fetched_at_idx" ON "serp_snapshots"("organization_id", "seo_project_id", "fetched_at");

-- CreateIndex
CREATE INDEX "serp_snapshots_keyword_id_locale_device_fetched_at_idx" ON "serp_snapshots"("keyword_id", "locale", "device", "fetched_at");

-- CreateIndex
CREATE UNIQUE INDEX "serp_snapshots_keyword_id_locale_device_provider_source_tim_key" ON "serp_snapshots"("keyword_id", "locale", "device", "provider", "source_timestamp");

-- CreateIndex
CREATE INDEX "serp_results_organization_id_seo_project_id_position_idx" ON "serp_results"("organization_id", "seo_project_id", "position");

-- CreateIndex
CREATE INDEX "serp_results_snapshot_id_position_idx" ON "serp_results"("snapshot_id", "position");

-- CreateIndex
CREATE INDEX "competitor_keyword_gaps_organization_id_seo_project_id_capt_idx" ON "competitor_keyword_gaps"("organization_id", "seo_project_id", "capture_timestamp");

-- CreateIndex
CREATE UNIQUE INDEX "competitor_keyword_gaps_competitor_id_keyword_id_capture_ti_key" ON "competitor_keyword_gaps"("competitor_id", "keyword_id", "capture_timestamp");

-- CreateIndex
CREATE INDEX "audit_rules_organization_id_is_active_idx" ON "audit_rules"("organization_id", "is_active");

-- CreateIndex
CREATE INDEX "audit_rules_seo_project_id_is_active_idx" ON "audit_rules"("seo_project_id", "is_active");

-- CreateIndex
CREATE UNIQUE INDEX "audit_rules_rule_key_rule_version_key" ON "audit_rules"("rule_key", "rule_version");

-- CreateIndex
CREATE INDEX "audit_runs_organization_id_seo_project_id_created_at_idx" ON "audit_runs"("organization_id", "seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_runs_seo_project_id_status_idx" ON "audit_runs"("seo_project_id", "status");

-- CreateIndex
CREATE INDEX "seo_issues_organization_id_seo_project_id_status_idx" ON "seo_issues"("organization_id", "seo_project_id", "status");

-- CreateIndex
CREATE INDEX "seo_issues_audit_run_id_rule_key_idx" ON "seo_issues"("audit_run_id", "rule_key");

-- CreateIndex
CREATE INDEX "issue_evidence_organization_id_seo_project_id_source_timest_idx" ON "issue_evidence"("organization_id", "seo_project_id", "source_timestamp");

-- CreateIndex
CREATE INDEX "issue_status_history_organization_id_seo_project_id_changed_idx" ON "issue_status_history"("organization_id", "seo_project_id", "changed_at");

-- CreateIndex
CREATE INDEX "page_analysis_runs_organization_id_seo_project_id_created_a_idx" ON "page_analysis_runs"("organization_id", "seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "page_elements_organization_id_seo_project_id_run_id_idx" ON "page_elements"("organization_id", "seo_project_id", "run_id");

-- CreateIndex
CREATE INDEX "onpage_findings_organization_id_seo_project_id_run_id_idx" ON "onpage_findings"("organization_id", "seo_project_id", "run_id");

-- CreateIndex
CREATE INDEX "onpage_score_history_organization_id_seo_project_id_page_ur_idx" ON "onpage_score_history"("organization_id", "seo_project_id", "page_url", "captured_at");

-- CreateIndex
CREATE INDEX "scoring_rubrics_organization_id_is_active_idx" ON "scoring_rubrics"("organization_id", "is_active");

-- CreateIndex
CREATE INDEX "scoring_rubrics_seo_project_id_is_active_idx" ON "scoring_rubrics"("seo_project_id", "is_active");

-- CreateIndex
CREATE UNIQUE INDEX "scoring_rubrics_name_version_key" ON "scoring_rubrics"("name", "version");

-- CreateIndex
CREATE INDEX "prompt_versions_organization_id_key_is_active_idx" ON "prompt_versions"("organization_id", "key", "is_active");

-- CreateIndex
CREATE INDEX "prompt_versions_seo_project_id_key_is_active_idx" ON "prompt_versions"("seo_project_id", "key", "is_active");

-- CreateIndex
CREATE UNIQUE INDEX "prompt_versions_key_version_key" ON "prompt_versions"("key", "version");

-- CreateIndex
CREATE INDEX "content_briefs_organization_id_seo_project_id_status_idx" ON "content_briefs"("organization_id", "seo_project_id", "status");

-- CreateIndex
CREATE INDEX "content_briefs_seo_project_id_created_at_idx" ON "content_briefs"("seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "content_brief_sections_organization_id_seo_project_id_brief_idx" ON "content_brief_sections"("organization_id", "seo_project_id", "brief_id");

-- CreateIndex
CREATE INDEX "brief_sources_organization_id_seo_project_id_brief_id_idx" ON "brief_sources"("organization_id", "seo_project_id", "brief_id");

-- CreateIndex
CREATE INDEX "brief_versions_organization_id_seo_project_id_created_at_idx" ON "brief_versions"("organization_id", "seo_project_id", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "brief_versions_brief_id_version_key" ON "brief_versions"("brief_id", "version");

-- CreateIndex
CREATE INDEX "content_drafts_organization_id_seo_project_id_status_idx" ON "content_drafts"("organization_id", "seo_project_id", "status");

-- CreateIndex
CREATE INDEX "content_drafts_seo_project_id_created_at_idx" ON "content_drafts"("seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "content_sections_organization_id_seo_project_id_draft_id_idx" ON "content_sections"("organization_id", "seo_project_id", "draft_id");

-- CreateIndex
CREATE INDEX "content_reviews_organization_id_seo_project_id_created_at_idx" ON "content_reviews"("organization_id", "seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "ai_requests_organization_id_seo_project_id_requested_at_idx" ON "ai_requests"("organization_id", "seo_project_id", "requested_at");

-- CreateIndex
CREATE INDEX "ai_requests_seo_project_id_status_idx" ON "ai_requests"("seo_project_id", "status");

-- CreateIndex
CREATE INDEX "optimization_runs_organization_id_seo_project_id_created_at_idx" ON "optimization_runs"("organization_id", "seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "optimization_runs_content_draft_id_created_at_idx" ON "optimization_runs"("content_draft_id", "created_at");

-- CreateIndex
CREATE INDEX "optimization_factors_organization_id_seo_project_id_run_id_idx" ON "optimization_factors"("organization_id", "seo_project_id", "run_id");

-- CreateIndex
CREATE INDEX "content_recommendations_organization_id_seo_project_id_prio_idx" ON "content_recommendations"("organization_id", "seo_project_id", "priority");

-- CreateIndex
CREATE INDEX "internal_link_nodes_organization_id_seo_project_id_last_see_idx" ON "internal_link_nodes"("organization_id", "seo_project_id", "last_seen_at");

-- CreateIndex
CREATE UNIQUE INDEX "internal_link_nodes_seo_project_id_url_key" ON "internal_link_nodes"("seo_project_id", "url");

-- CreateIndex
CREATE INDEX "internal_link_edges_organization_id_seo_project_id_target_u_idx" ON "internal_link_edges"("organization_id", "seo_project_id", "target_url");

-- CreateIndex
CREATE UNIQUE INDEX "internal_link_edges_seo_project_id_source_url_target_url_an_key" ON "internal_link_edges"("seo_project_id", "source_url", "target_url", "anchor_text");

-- CreateIndex
CREATE INDEX "link_opportunities_organization_id_seo_project_id_score_idx" ON "link_opportunities"("organization_id", "seo_project_id", "score");

-- CreateIndex
CREATE INDEX "link_change_reviews_organization_id_seo_project_id_opportun_idx" ON "link_change_reviews"("organization_id", "seo_project_id", "opportunity_id");

-- CreateIndex
CREATE INDEX "backlink_sources_organization_id_seo_project_id_idx" ON "backlink_sources"("organization_id", "seo_project_id");

-- CreateIndex
CREATE UNIQUE INDEX "backlink_sources_seo_project_id_provider_domain_key" ON "backlink_sources"("seo_project_id", "provider", "domain");

-- CreateIndex
CREATE INDEX "backlink_snapshots_organization_id_seo_project_id_fetched_a_idx" ON "backlink_snapshots"("organization_id", "seo_project_id", "fetched_at");

-- CreateIndex
CREATE INDEX "backlink_snapshots_source_id_fetched_at_idx" ON "backlink_snapshots"("source_id", "fetched_at");

-- CreateIndex
CREATE INDEX "backlinks_organization_id_seo_project_id_source_domain_idx" ON "backlinks"("organization_id", "seo_project_id", "source_domain");

-- CreateIndex
CREATE UNIQUE INDEX "backlinks_snapshot_id_source_url_target_url_key" ON "backlinks"("snapshot_id", "source_url", "target_url");

-- CreateIndex
CREATE INDEX "backlink_changes_organization_id_seo_project_id_observed_at_idx" ON "backlink_changes"("organization_id", "seo_project_id", "observed_at");

-- CreateIndex
CREATE UNIQUE INDEX "backlink_changes_backlink_id_observed_at_change_type_key" ON "backlink_changes"("backlink_id", "observed_at", "change_type");

-- CreateIndex
CREATE INDEX "backlink_reviews_organization_id_seo_project_id_reviewed_at_idx" ON "backlink_reviews"("organization_id", "seo_project_id", "reviewed_at");

-- CreateIndex
CREATE INDEX "backlink_reviews_backlink_id_reviewed_at_idx" ON "backlink_reviews"("backlink_id", "reviewed_at");

-- CreateIndex
CREATE INDEX "rank_tracking_sets_organization_id_seo_project_id_is_active_idx" ON "rank_tracking_sets"("organization_id", "seo_project_id", "is_active");

-- CreateIndex
CREATE INDEX "rank_observations_organization_id_seo_project_id_captured_a_idx" ON "rank_observations"("organization_id", "seo_project_id", "captured_at");

-- CreateIndex
CREATE INDEX "rank_observations_keyword_id_captured_at_idx" ON "rank_observations"("keyword_id", "captured_at");

-- CreateIndex
CREATE UNIQUE INDEX "rank_observations_tracking_set_id_keyword_id_source_timesta_key" ON "rank_observations"("tracking_set_id", "keyword_id", "source_timestamp");

-- CreateIndex
CREATE INDEX "rank_alert_rules_organization_id_seo_project_id_is_active_idx" ON "rank_alert_rules"("organization_id", "seo_project_id", "is_active");

-- CreateIndex
CREATE INDEX "rank_alerts_organization_id_seo_project_id_status_idx" ON "rank_alerts"("organization_id", "seo_project_id", "status");

-- CreateIndex
CREATE INDEX "rank_alerts_rule_id_triggered_at_idx" ON "rank_alerts"("rule_id", "triggered_at");

-- CreateIndex
CREATE INDEX "search_console_connections_organization_id_seo_project_id_i_idx" ON "search_console_connections"("organization_id", "seo_project_id", "is_active");

-- CreateIndex
CREATE UNIQUE INDEX "search_console_connections_seo_project_id_property_url_key" ON "search_console_connections"("seo_project_id", "property_url");

-- CreateIndex
CREATE INDEX "organic_metrics_organization_id_seo_project_id_metric_name__idx" ON "organic_metrics"("organization_id", "seo_project_id", "metric_name", "source_timestamp");

-- CreateIndex
CREATE INDEX "organic_metrics_seo_project_id_captured_at_idx" ON "organic_metrics"("seo_project_id", "captured_at");

-- CreateIndex
CREATE INDEX "analytics_dimensions_organization_id_seo_project_id_idx" ON "analytics_dimensions"("organization_id", "seo_project_id");

-- CreateIndex
CREATE UNIQUE INDEX "analytics_dimensions_seo_project_id_name_key" ON "analytics_dimensions"("seo_project_id", "name");

-- CreateIndex
CREATE INDEX "analytics_snapshots_organization_id_seo_project_id_metric_n_idx" ON "analytics_snapshots"("organization_id", "seo_project_id", "metric_name", "captured_at");

-- CreateIndex
CREATE INDEX "analytics_snapshots_seo_project_id_source_timestamp_idx" ON "analytics_snapshots"("seo_project_id", "source_timestamp");

-- CreateIndex
CREATE INDEX "report_runs_organization_id_seo_project_id_created_at_idx" ON "report_runs"("organization_id", "seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "dashboard_views_organization_id_seo_project_id_is_default_idx" ON "dashboard_views"("organization_id", "seo_project_id", "is_default");

-- CreateIndex
CREATE INDEX "report_definitions_organization_id_is_active_idx" ON "report_definitions"("organization_id", "is_active");

-- CreateIndex
CREATE UNIQUE INDEX "report_definitions_seo_project_id_name_version_key" ON "report_definitions"("seo_project_id", "name", "version");

-- CreateIndex
CREATE INDEX "report_exports_organization_id_seo_project_id_created_at_idx" ON "report_exports"("organization_id", "seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "seo_recommendations_organization_id_seo_project_id_status_p_idx" ON "seo_recommendations"("organization_id", "seo_project_id", "status", "priority");

-- CreateIndex
CREATE INDEX "seo_recommendations_seo_project_id_created_at_idx" ON "seo_recommendations"("seo_project_id", "created_at");

-- CreateIndex
CREATE INDEX "recommendation_evidence_organization_id_seo_project_id_reco_idx" ON "recommendation_evidence"("organization_id", "seo_project_id", "recommendation_id");

-- CreateIndex
CREATE INDEX "seo_tasks_organization_id_seo_project_id_status_idx" ON "seo_tasks"("organization_id", "seo_project_id", "status");

-- CreateIndex
CREATE INDEX "seo_tasks_assignee_id_status_idx" ON "seo_tasks"("assignee_id", "status");

-- CreateIndex
CREATE INDEX "workflow_definitions_organization_id_seo_project_id_is_acti_idx" ON "workflow_definitions"("organization_id", "seo_project_id", "is_active");

-- CreateIndex
CREATE UNIQUE INDEX "workflow_definitions_organization_id_name_version_key" ON "workflow_definitions"("organization_id", "name", "version");

-- CreateIndex
CREATE INDEX "workflow_runs_organization_id_seo_project_id_current_state_idx" ON "workflow_runs"("organization_id", "seo_project_id", "current_state");

-- CreateIndex
CREATE INDEX "workflow_runs_definition_id_aggregate_id_idx" ON "workflow_runs"("definition_id", "aggregate_id");

-- CreateIndex
CREATE UNIQUE INDEX "outbox_events_event_id_key" ON "outbox_events"("event_id");

-- CreateIndex
CREATE INDEX "outbox_events_status_created_at_idx" ON "outbox_events"("status", "created_at");

-- CreateIndex
CREATE INDEX "outbox_events_event_type_aggregate_id_idx" ON "outbox_events"("event_type", "aggregate_id");

-- CreateIndex
CREATE INDEX "processed_events_processed_at_idx" ON "processed_events"("processed_at");

-- CreateIndex
CREATE UNIQUE INDEX "processed_events_consumer_name_event_id_key" ON "processed_events"("consumer_name", "event_id");

-- CreateIndex
CREATE UNIQUE INDEX "processed_events_consumer_name_idempotency_key_key" ON "processed_events"("consumer_name", "idempotency_key");

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "roles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_permission_id_fkey" FOREIGN KEY ("permission_id") REFERENCES "permissions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "memberships" ADD CONSTRAINT "memberships_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "refresh_tokens" ADD CONSTRAINT "refresh_tokens_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "seo_projects" ADD CONSTRAINT "seo_projects_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "verified_domains" ADD CONSTRAINT "verified_domains_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "project_settings" ADD CONSTRAINT "project_settings_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "crawl_configs" ADD CONSTRAINT "crawl_configs_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "crawl_runs" ADD CONSTRAINT "crawl_runs_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "crawled_pages" ADD CONSTRAINT "crawled_pages_crawl_run_id_fkey" FOREIGN KEY ("crawl_run_id") REFERENCES "crawl_runs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "page_resources" ADD CONSTRAINT "page_resources_page_id_fkey" FOREIGN KEY ("page_id") REFERENCES "crawled_pages"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "crawl_errors" ADD CONSTRAINT "crawl_errors_crawl_run_id_fkey" FOREIGN KEY ("crawl_run_id") REFERENCES "crawl_runs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "keywords" ADD CONSTRAINT "keywords_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "keyword_metrics" ADD CONSTRAINT "keyword_metrics_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "keyword_metrics" ADD CONSTRAINT "keyword_metrics_keyword_id_fkey" FOREIGN KEY ("keyword_id") REFERENCES "keywords"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "keyword_clusters" ADD CONSTRAINT "keyword_clusters_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cluster_memberships" ADD CONSTRAINT "cluster_memberships_cluster_id_fkey" FOREIGN KEY ("cluster_id") REFERENCES "keyword_clusters"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cluster_memberships" ADD CONSTRAINT "cluster_memberships_keyword_id_fkey" FOREIGN KEY ("keyword_id") REFERENCES "keywords"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "keyword_sources" ADD CONSTRAINT "keyword_sources_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "keyword_sources" ADD CONSTRAINT "keyword_sources_keyword_id_fkey" FOREIGN KEY ("keyword_id") REFERENCES "keywords"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "competitor_domains" ADD CONSTRAINT "competitor_domains_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "serp_snapshots" ADD CONSTRAINT "serp_snapshots_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "serp_snapshots" ADD CONSTRAINT "serp_snapshots_keyword_id_fkey" FOREIGN KEY ("keyword_id") REFERENCES "keywords"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "serp_results" ADD CONSTRAINT "serp_results_snapshot_id_fkey" FOREIGN KEY ("snapshot_id") REFERENCES "serp_snapshots"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "serp_results" ADD CONSTRAINT "serp_results_competitor_id_fkey" FOREIGN KEY ("competitor_id") REFERENCES "competitor_domains"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "competitor_keyword_gaps" ADD CONSTRAINT "competitor_keyword_gaps_competitor_id_fkey" FOREIGN KEY ("competitor_id") REFERENCES "competitor_domains"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "competitor_keyword_gaps" ADD CONSTRAINT "competitor_keyword_gaps_keyword_id_fkey" FOREIGN KEY ("keyword_id") REFERENCES "keywords"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_rules" ADD CONSTRAINT "audit_rules_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_runs" ADD CONSTRAINT "audit_runs_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_runs" ADD CONSTRAINT "audit_runs_crawl_run_id_fkey" FOREIGN KEY ("crawl_run_id") REFERENCES "crawl_runs"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "seo_issues" ADD CONSTRAINT "seo_issues_audit_run_id_fkey" FOREIGN KEY ("audit_run_id") REFERENCES "audit_runs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "issue_evidence" ADD CONSTRAINT "issue_evidence_issue_id_fkey" FOREIGN KEY ("issue_id") REFERENCES "seo_issues"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "issue_status_history" ADD CONSTRAINT "issue_status_history_issue_id_fkey" FOREIGN KEY ("issue_id") REFERENCES "seo_issues"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "page_elements" ADD CONSTRAINT "page_elements_run_id_fkey" FOREIGN KEY ("run_id") REFERENCES "page_analysis_runs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "onpage_findings" ADD CONSTRAINT "onpage_findings_run_id_fkey" FOREIGN KEY ("run_id") REFERENCES "page_analysis_runs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_briefs" ADD CONSTRAINT "content_briefs_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_brief_sections" ADD CONSTRAINT "content_brief_sections_brief_id_fkey" FOREIGN KEY ("brief_id") REFERENCES "content_briefs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "brief_sources" ADD CONSTRAINT "brief_sources_brief_id_fkey" FOREIGN KEY ("brief_id") REFERENCES "content_briefs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "brief_versions" ADD CONSTRAINT "brief_versions_brief_id_fkey" FOREIGN KEY ("brief_id") REFERENCES "content_briefs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_drafts" ADD CONSTRAINT "content_drafts_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_drafts" ADD CONSTRAINT "content_drafts_brief_id_fkey" FOREIGN KEY ("brief_id") REFERENCES "content_briefs"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_sections" ADD CONSTRAINT "content_sections_draft_id_fkey" FOREIGN KEY ("draft_id") REFERENCES "content_drafts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_reviews" ADD CONSTRAINT "content_reviews_draft_id_fkey" FOREIGN KEY ("draft_id") REFERENCES "content_drafts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_reviews" ADD CONSTRAINT "content_reviews_reviewer_id_fkey" FOREIGN KEY ("reviewer_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ai_requests" ADD CONSTRAINT "ai_requests_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "optimization_runs" ADD CONSTRAINT "optimization_runs_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "optimization_factors" ADD CONSTRAINT "optimization_factors_run_id_fkey" FOREIGN KEY ("run_id") REFERENCES "optimization_runs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_recommendations" ADD CONSTRAINT "content_recommendations_run_id_fkey" FOREIGN KEY ("run_id") REFERENCES "optimization_runs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "internal_link_nodes" ADD CONSTRAINT "internal_link_nodes_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "internal_link_edges" ADD CONSTRAINT "internal_link_edges_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "link_opportunities" ADD CONSTRAINT "link_opportunities_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "backlink_sources" ADD CONSTRAINT "backlink_sources_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "backlink_snapshots" ADD CONSTRAINT "backlink_snapshots_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "backlink_sources"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "backlinks" ADD CONSTRAINT "backlinks_snapshot_id_fkey" FOREIGN KEY ("snapshot_id") REFERENCES "backlink_snapshots"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "backlink_changes" ADD CONSTRAINT "backlink_changes_backlink_id_fkey" FOREIGN KEY ("backlink_id") REFERENCES "backlinks"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rank_tracking_sets" ADD CONSTRAINT "rank_tracking_sets_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rank_observations" ADD CONSTRAINT "rank_observations_tracking_set_id_fkey" FOREIGN KEY ("tracking_set_id") REFERENCES "rank_tracking_sets"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rank_observations" ADD CONSTRAINT "rank_observations_keyword_id_fkey" FOREIGN KEY ("keyword_id") REFERENCES "keywords"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rank_alert_rules" ADD CONSTRAINT "rank_alert_rules_tracking_set_id_fkey" FOREIGN KEY ("tracking_set_id") REFERENCES "rank_tracking_sets"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rank_alerts" ADD CONSTRAINT "rank_alerts_rule_id_fkey" FOREIGN KEY ("rule_id") REFERENCES "rank_alert_rules"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "search_console_connections" ADD CONSTRAINT "search_console_connections_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "organic_metrics" ADD CONSTRAINT "organic_metrics_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "analytics_snapshots" ADD CONSTRAINT "analytics_snapshots_connection_id_fkey" FOREIGN KEY ("connection_id") REFERENCES "search_console_connections"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "analytics_snapshots" ADD CONSTRAINT "analytics_snapshots_dimension_id_fkey" FOREIGN KEY ("dimension_id") REFERENCES "analytics_dimensions"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report_runs" ADD CONSTRAINT "report_runs_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "report_exports" ADD CONSTRAINT "report_exports_run_id_fkey" FOREIGN KEY ("run_id") REFERENCES "report_runs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "seo_recommendations" ADD CONSTRAINT "seo_recommendations_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "recommendation_evidence" ADD CONSTRAINT "recommendation_evidence_recommendation_id_fkey" FOREIGN KEY ("recommendation_id") REFERENCES "seo_recommendations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "seo_tasks" ADD CONSTRAINT "seo_tasks_seo_project_id_fkey" FOREIGN KEY ("seo_project_id") REFERENCES "seo_projects"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "seo_tasks" ADD CONSTRAINT "seo_tasks_recommendation_id_fkey" FOREIGN KEY ("recommendation_id") REFERENCES "seo_recommendations"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "seo_tasks" ADD CONSTRAINT "seo_tasks_assignee_id_fkey" FOREIGN KEY ("assignee_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;
