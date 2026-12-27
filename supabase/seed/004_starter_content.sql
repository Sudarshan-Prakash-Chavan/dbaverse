
-- DBAverse starter catalog.
-- Safe to run again for existing provider/service/blog/incident keys.
-- Uses source_references from the corrected core schema.

-- =====================================================
-- 1. DATABASE TECHNOLOGIES
-- =====================================================

insert into public.database_systems (
  code, name, category, description, sort_order, is_published
)
values
(
  'postgresql',
  'PostgreSQL',
  'relational',
  'Open-source relational database with extensibility and advanced SQL features.',
  10,
  true
),
(
  'mysql',
  'MySQL',
  'relational',
  'Popular open-source relational database used in web and enterprise applications.',
  20,
  true
),
(
  'sqlserver',
  'Microsoft SQL Server',
  'relational',
  'Microsoft relational database platform for transactional and analytical workloads.',
  30,
  true
),
(
  'oracle',
  'Oracle Database',
  'relational',
  'Enterprise relational database platform.',
  40,
  true
)
on conflict (code) do nothing;


-- =====================================================
-- 2. CLOUD PROVIDERS
-- =====================================================

insert into public.cloud_providers (
  code, name, tagline, description,
  website_url, documentation_url,
  sort_order, is_published
)
values
(
  'aws',
  'Amazon Web Services',
  'Build and operate databases on AWS',
  'Cloud infrastructure and managed database services from Amazon.',
  'https://aws.amazon.com/',
  'https://docs.aws.amazon.com/',
  10,
  true
),
(
  'azure',
  'Microsoft Azure',
  'Microsoft cloud database platform',
  'Managed database, SQL Server and open-source database services on Azure.',
  'https://azure.microsoft.com/',
  'https://learn.microsoft.com/azure/',
  20,
  true
),
(
  'oci',
  'Oracle Cloud Infrastructure',
  'Oracle cloud database services',
  'Oracle cloud infrastructure and managed database offerings.',
  'https://www.oracle.com/cloud/',
  'https://docs.oracle.com/en-us/iaas/',
  30,
  true
),
(
  'gcp',
  'Google Cloud',
  'Data and database services on Google Cloud',
  'Managed relational, distributed and analytics database services.',
  'https://cloud.google.com/',
  'https://cloud.google.com/docs',
  40,
  true
)
on conflict (code) do nothing;


-- =====================================================
-- 3. CLOUD DATABASE SERVICES
-- =====================================================

insert into public.cloud_services (
  provider_code,
  code,
  name,
  category,
  short_description,
  full_description,
  purpose,
  use_cases,
  dba_responsibilities,
  architecture,
  documentation_url,
  difficulty,
  sort_order,
  is_published
)
values

-- AWS RDS
(
  'aws',
  'rds',
  'Amazon RDS',
  'managed-relational',
  'Managed relational database service for supported engines.',
  'Amazon RDS automates many routine database administration tasks for supported relational engines.',
  'Run managed relational databases without managing the underlying database host operating system.',
  '["Application databases","Development and test environments","Managed relational workloads"]'::jsonb,
  '["Plan capacity and instance sizing","Configure backups and retention","Monitor performance and storage","Manage users, access and network rules","Test restore and failover procedures"]'::jsonb,
  '{"flow":["Application","VPC network","DB subnet group","RDS database","Storage and backups"],"conceptual":true}'::jsonb,
  'https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Welcome.html',
  'beginner',
  10,
  true
),

-- AWS AURORA
(
  'aws',
  'aurora',
  'Amazon Aurora',
  'managed-relational',
  'MySQL- and PostgreSQL-compatible relational database built for the AWS cloud.',
  'Amazon Aurora is a managed relational database offering with architecture and operational characteristics that differ from standard RDS engine deployments.',
  'Operate compatible relational workloads using Aurora cluster architecture.',
  '["High-availability application backends","Read scaling patterns","Cloud-native relational workloads"]'::jsonb,
  '["Understand cluster and instance roles","Monitor writer and reader behavior","Plan backups and recovery","Review engine compatibility","Test failover and application reconnection"]'::jsonb,
  '{"flow":["Application","VPC","Aurora writer endpoint","Writer instance","Cluster storage","Reader instances"],"conceptual":true}'::jsonb,
  'https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/Welcome.html',
  'intermediate',
  20,
  true
),

-- AWS DMS
(
  'aws',
  'dms',
  'AWS Database Migration Service',
  'migration',
  'Migrate supported databases and replicate changes during migration.',
  'AWS DMS supports database migration and ongoing data replication for supported source and target combinations. Schema conversion is a separate concern and tooling path.',
  'Move data between supported database platforms and environments.',
  '["Homogeneous migration","Heterogeneous migration with schema conversion planning","Initial load plus change data capture"]'::jsonb,
  '["Assess source and target compatibility","Size replication resources","Monitor task state and latency","Validate row counts and consistency","Plan cutover and rollback"]'::jsonb,
  '{"flow":["Source database","DMS replication instance or serverless","Full load and CDC","Target database","Validation and cutover"],"conceptual":true}'::jsonb,
  'https://docs.aws.amazon.com/dms/',
  'intermediate',
  30,
  true
),

-- AZURE SQL MANAGED INSTANCE
(
  'azure',
  'sqlmi',
  'Azure SQL Managed Instance',
  'managed-relational',
  'Managed SQL Server database service with broad SQL Server compatibility.',
  'Azure SQL Managed Instance is a managed PaaS offering intended for workloads that need many SQL Server instance-level capabilities. Confirm feature support for the chosen tier and region.',
  'Modernize SQL Server workloads while reducing infrastructure administration.',
  '["SQL Server application modernization","Lift-and-shift style database migration","Enterprise workloads requiring instance features"]'::jsonb,
  '["Assess feature compatibility","Plan vCore and storage sizing","Configure networking and identity","Monitor waits, queries and storage","Test backup, restore and failover"]'::jsonb,
  '{"flow":["Application","Azure virtual network","Managed instance endpoint","SQL Managed Instance","Automated backups"],"conceptual":true}'::jsonb,
  'https://learn.microsoft.com/azure/azure-sql/managed-instance/',
  'intermediate',
  10,
  true
),

-- AZURE POSTGRESQL
(
  'azure',
  'postgres-flex',
  'Azure Database for PostgreSQL Flexible Server',
  'managed-relational',
  'Managed PostgreSQL service with configurable compute and availability options.',
  'Azure Database for PostgreSQL Flexible Server provides a managed PostgreSQL environment. Supported versions, extensions and HA behavior depend on configuration and region.',
  'Run PostgreSQL without managing the database host operating system.',
  '["Web and SaaS applications","PostgreSQL modernization","Managed development and production databases"]'::jsonb,
  '["Review PostgreSQL version and extension support","Configure compute, storage and networking","Manage backups and maintenance windows","Monitor connections, locks and replication","Test restore and HA behavior"]'::jsonb,
  '{"flow":["Application","Private or public network access","Flexible Server","Managed storage","Backups and monitoring"],"conceptual":true}'::jsonb,
  'https://learn.microsoft.com/azure/postgresql/flexible-server/',
  'beginner',
  20,
  true
),

-- AZURE MONITOR
(
  'azure',
  'azure-monitor',
  'Azure Monitor',
  'monitoring',
  'Platform for collecting and analyzing telemetry across Azure resources.',
  'Azure Monitor collects metrics and logs and supports alerting and diagnostic workflows for Azure resources.',
  'Observe database health, performance and platform events.',
  '["Database alerting","Centralized diagnostics","Capacity and performance trend analysis"]'::jsonb,
  '["Define actionable alerts","Review metrics and diagnostic logs","Set retention appropriate to cost","Correlate database and application telemetry"]'::jsonb,
  '{"flow":["Database service","Metrics and diagnostic logs","Azure Monitor","Alerts and workbooks"],"conceptual":true}'::jsonb,
  'https://learn.microsoft.com/azure/azure-monitor/',
  'beginner',
  30,
  true
),

-- OCI BASE DATABASE
(
  'oci',
  'base-db',
  'OCI Base Database Service',
  'managed-relational',
  'Run Oracle Database on OCI-managed compute infrastructure.',
  'Base Database Service provides Oracle Database deployments with varying levels of infrastructure control and management. Exact capabilities depend on shape and configuration.',
  'Run Oracle Database workloads on OCI while using cloud infrastructure services.',
  '["Oracle application databases","Enterprise Oracle workloads","Database modernization to OCI"]'::jsonb,
  '["Choose database system shape and storage","Configure backup and recovery","Monitor database and infrastructure metrics","Manage patching and access","Test Data Guard and recovery plans where configured"]'::jsonb,
  '{"flow":["Application","VCN and subnet","DB system","Oracle Database","Block storage and backups"],"conceptual":true}'::jsonb,
  'https://docs.oracle.com/en-us/iaas/base-database/',
  'intermediate',
  10,
  true
),

-- OCI AUTONOMOUS DATABASE
(
  'oci',
  'autonomous-db',
  'Autonomous Database',
  'managed-relational',
  'Oracle-managed autonomous database service.',
  'Autonomous Database automates many database management tasks. Workload type, deployment mode and available features depend on the selected offering.',
  'Reduce routine database administration for supported Oracle workloads.',
  '["Transactional workloads","Analytics workloads","Application development"]'::jsonb,
  '["Select workload type","Configure access and network controls","Monitor workload and resource usage","Understand service-managed maintenance","Validate backup and recovery requirements"]'::jsonb,
  '{"flow":["Application","Private endpoint or access path","Autonomous Database","Managed storage and automation"],"conceptual":true}'::jsonb,
  'https://docs.oracle.com/en/cloud/paas/autonomous-database/',
  'beginner',
  20,
  true
),

-- OCI DATABASE MIGRATION
(
  'oci',
  'database-migration',
  'OCI Database Migration',
  'migration',
  'Service for migrating supported databases to Oracle Cloud Infrastructure.',
  'OCI Database Migration provides migration workflows for supported source and target configurations. Validate current engine and version support before planning.',
  'Plan and execute supported database migrations into OCI.',
  '["On-premises to OCI","Oracle database migration","Migration assessment and execution"]'::jsonb,
  '["Assess source database","Choose migration method","Prepare connectivity and credentials","Monitor migration progress","Validate and cut over"]'::jsonb,
  '{"flow":["Source database","Connectivity and migration workflow","OCI Database Migration","Target database","Validation and cutover"],"conceptual":true}'::jsonb,
  'https://docs.oracle.com/en-us/iaas/database-migration/',
  'intermediate',
  30,
  true
),

-- GCP CLOUD SQL
(
  'gcp',
  'cloud-sql',
  'Cloud SQL',
  'managed-relational',
  'Managed relational database service for supported MySQL, PostgreSQL and SQL Server editions.',
  'Cloud SQL provides managed relational database instances. Engine feature support and operational behavior vary by database engine and configuration.',
  'Run common relational database engines as managed services.',
  '["Web applications","Business applications","Managed MySQL and PostgreSQL workloads"]'::jsonb,
  '["Configure instance sizing and storage","Plan backups and maintenance","Manage connectivity and IAM","Monitor database metrics and logs","Test restore and HA configuration"]'::jsonb,
  '{"flow":["Application","VPC connectivity","Cloud SQL instance","Managed storage","Backups and monitoring"],"conceptual":true}'::jsonb,
  'https://cloud.google.com/sql/docs',
  'beginner',
  10,
  true
),

-- GCP ALLOYDB
(
  'gcp',
  'alloydb',
  'AlloyDB for PostgreSQL',
  'managed-relational',
  'PostgreSQL-compatible managed database service for demanding workloads.',
  'AlloyDB is a managed PostgreSQL-compatible database service with architecture and performance characteristics beyond standard community PostgreSQL. Validate feature compatibility.',
  'Operate demanding PostgreSQL-compatible workloads on Google Cloud.',
  '["High-performance PostgreSQL applications","Transactional workloads","Read-heavy workloads"]'::jsonb,
  '["Assess PostgreSQL compatibility","Monitor cluster and instance health","Plan backup and recovery","Review read pool and scaling design","Test application behavior during maintenance"]'::jsonb,
  '{"flow":["Application","VPC","AlloyDB cluster","Primary instance","Read pool instances","Managed storage"],"conceptual":true}'::jsonb,
  'https://cloud.google.com/alloydb/docs',
  'intermediate',
  20,
  true
),

-- GCP DATABASE MIGRATION SERVICE
(
  'gcp',
  'database-migration',
  'Database Migration Service',
  'migration',
  'Managed database migration service for supported source and destination paths.',
  'Google Cloud Database Migration Service supports selected migration paths, especially into supported Cloud SQL and AlloyDB targets. Compatibility and migration method depend on source and destination.',
  'Migrate supported database workloads to Google Cloud.',
  '["MySQL migration","PostgreSQL migration","Supported SQL Server migration paths"]'::jsonb,
  '["Check migration path support","Assess source configuration","Prepare network and permissions","Monitor migration job and replication lag","Validate and complete cutover"]'::jsonb,
  '{"flow":["Source database","Connectivity and migration job","Initial load and replication","Cloud SQL or AlloyDB","Validation and cutover"],"conceptual":true}'::jsonb,
  'https://cloud.google.com/database-migration',
  'intermediate',
  30,
  true
),

-- GCP DATASTREAM
(
  'gcp',
  'datastream',
  'Datastream',
  'migration',
  'Serverless change data capture and replication service.',
  'Datastream captures change data from supported sources and delivers it to supported destinations. It is not the same product or workflow as every Database Migration Service path.',
  'Stream database changes for replication and data integration.',
  '["CDC pipelines","Change replication","Analytics and data integration"]'::jsonb,
  '["Review source log requirements","Configure connectivity and permissions","Monitor stream lag and errors","Validate destination consistency","Plan retention and recovery"]'::jsonb,
  '{"flow":["Source database logs","Datastream CDC","Destination such as supported storage or BigQuery","Monitoring and validation"],"conceptual":true}'::jsonb,
  'https://cloud.google.com/datastream/docs',
  'intermediate',
  40,
  true
)

on conflict (provider_code, code) do nothing;


-- =====================================================
-- 4. STARTER TECHNICAL BLOG
-- =====================================================

insert into public.blog_posts (
  title,
  slug,
  excerpt,
  body,
  category,
  tags,
  difficulty,
  reading_minutes,
  status,
  published_at
)
values (
  'Database Migration: Full Load vs Change Data Capture',
  'database-migration-full-load-vs-cdc',
  'Understand the difference between an initial data copy and ongoing change replication during a migration.',
  '[
    {
      "type":"heading",
      "text":"The two stages"
    },
    {
      "type":"paragraph",
      "text":"A full load copies the existing dataset from source to target. Change Data Capture (CDC) captures ongoing changes so the target can catch up while the source remains active."
    },
    {
      "type":"heading",
      "text":"Why DBAs combine them"
    },
    {
      "type":"paragraph",
      "text":"For supported migration paths, an initial load followed by CDC can reduce the final cutover window. The exact behavior depends on the migration tool, engine, configuration and workload."
    },
    {
      "type":"heading",
      "text":"Validation checklist"
    },
    {
      "type":"list",
      "items":[
        "Confirm source and target compatibility.",
        "Check table and schema mapping.",
        "Monitor full-load completion and CDC latency.",
        "Validate row counts and critical business data.",
        "Agree on write freeze, final sync and rollback criteria."
      ]
    }
  ]'::jsonb,
  'Migration',
  array['migration','full-load','CDC','DBA'],
  'beginner',
  7,
  'published',
  now()
)
on conflict (slug) do nothing;


-- =====================================================
-- 5. STARTER TROUBLESHOOTING INCIDENT
-- =====================================================

insert into public.incident_articles (
  code,
  title,
  slug,
  database_code,
  severity,
  difficulty,
  problem_statement,
  symptoms,
  diagnostic_commands,
  expected_observations,
  root_cause,
  resolution_steps,
  verification_steps,
  prevention,
  source_type,
  source_references,
  status,
  published_at
)
values (
  'PG-CONN-001',
  'PostgreSQL Connection Exhaustion',
  'postgresql-connection-exhaustion',
  'postgresql',
  'high',
  'intermediate',
  'Applications report connection failures because the PostgreSQL instance has reached or is approaching its configured connection capacity.',

  '[
    "Applications receive too many connections errors",
    "Connection pool waits increase",
    "New sessions fail while existing sessions remain connected"
  ]'::jsonb,

  '[
    {
      "label":"Count sessions by state",
      "sql":"SELECT state, count(*) FROM pg_stat_activity GROUP BY state ORDER BY count(*) DESC;"
    },
    {
      "label":"Inspect session age and wait events",
      "sql":"SELECT pid, usename, application_name, state, wait_event_type, wait_event, now() - state_change AS state_duration FROM pg_stat_activity ORDER BY state_change;"
    }
  ]'::jsonb,

  '[
    "A large number of sessions may be idle, active or idle in transaction. Compare observed usage with the configured connection limit and inspect application/pool behavior."
  ]'::jsonb,

  'Common causes include oversized application pools, leaked connections, long-lived idle sessions, connection storms or missing pooling. Confirm the actual cause from evidence; do not assume one cause.',

  '[
    "Measure current sessions and identify the largest application or role contributors.",
    "Check application pool maximums, timeouts and connection reuse.",
    "Investigate long-running and idle-in-transaction sessions before terminating anything.",
    "Restore safe capacity through controlled pool adjustments or approved session cleanup.",
    "Only consider changing server connection limits after evaluating memory and workload impact."
  ]'::jsonb,

  '[
    "Confirm new application connections succeed.",
    "Re-run session counts and compare with baseline.",
    "Monitor pool wait time, errors and database memory.",
    "Verify no critical transaction was interrupted."
  ]'::jsonb,

  '[
    "Set sensible pool limits across all application instances.",
    "Alert on connection utilization and idle-in-transaction sessions.",
    "Use connection pooling where appropriate.",
    "Load-test connection behavior before releases."
  ]'::jsonb,

  'dba_simulation',

  '[]'::jsonb,

  'published',
  now()
)
on conflict (code) do nothing;


-- =====================================================
-- 6. STARTER CONTENT COMPLETE
-- =====================================================

-- Seeded database systems:
-- PostgreSQL, MySQL, Microsoft SQL Server, Oracle.

-- Seeded cloud providers:
-- AWS, Azure, OCI, Google Cloud.

-- Seeded cloud services:
-- RDS, Aurora, DMS, SQL Managed Instance,
-- PostgreSQL Flexible Server, Azure Monitor,
-- OCI Base Database, Autonomous Database,
-- OCI Database Migration, Cloud SQL,
-- AlloyDB, Google Database Migration Service,
-- Datastream.

-- Seeded starter blog and troubleshooting incident.
