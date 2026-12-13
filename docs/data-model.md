# Data Model

PostgreSQL stores identity, tenant/project, crawl/page, keyword/SERP/competitor, audit,
content, link, ranking/analytics, workflow, and infrastructure domains.

Historical provider and analytics data is append-only. Flexible third-party payloads use JSONB.
Every diagnostic and recommendation carries rule or model provenance, source timestamp, and evidence.
