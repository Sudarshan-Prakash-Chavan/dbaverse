-- Part 3I, Chunk 1
-- PostgreSQL Routine Maintenance and Index Maintenance

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Maintenance, Upgrades and Patching'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Routine Maintenance and Index Maintenance'::text AS title,
        'postgresql-routine-maintenance-index-maintenance'::text AS slug,
        'Learn how to plan and execute PostgreSQL routine maintenance, maintain indexes and statistics, monitor maintenance health, and verify maintenance operations safely in production.'::text AS summary,
        60::integer AS estimated_minutes,
        'intermediate'::text AS difficulty,
        $json$
[
  {
    "type": "concept",
    "title": "1. Why PostgreSQL maintenance matters",
    "body": "PostgreSQL maintenance keeps database objects healthy, statistics useful, storage utilization controlled, and application performance predictable. Maintenance is not limited to running VACUUM. It includes ANALYZE, monitoring autovacuum, index health assessment, object ownership reviews, extension checks, backup validation, and maintenance documentation."
  },
  {
    "type": "concept",
    "title": "2. Build a maintenance strategy",
    "body": "A DBA should define maintenance activities based on workload, table size, write volume, business criticality, and availability requirements. Separate routine automated maintenance from controlled manual maintenance. Define ownership, frequency, execution windows, expected duration, monitoring, rollback or recovery procedures, and success criteria."
  },
  {
    "type": "concept",
    "title": "3. Understand VACUUM and dead tuples",
    "body": "PostgreSQL uses MVCC. UPDATE and DELETE operations can leave obsolete row versions that are no longer visible to transactions. VACUUM makes their space reusable and helps maintain visibility information. Ordinary VACUUM generally does not return all reclaimed space to the operating system, but it helps PostgreSQL reuse space within the relation."
  },
  {
    "type": "command",
    "title": "4. Run routine VACUUM safely",
    "body": "VACUUM can be run on a specific table or database. Ordinary VACUUM allows normal reads and writes to continue, although it consumes resources. Schedule manual operations according to workload and monitor their impact.",
    "code": "VACUUM (VERBOSE, ANALYZE) public.orders;\n\n-- Database-wide maintenance:\nVACUUM (ANALYZE, VERBOSE);"
  },
  {
    "type": "concept",
    "title": "5. Understand ANALYZE and planner statistics",
    "body": "ANALYZE collects statistics used by the PostgreSQL query planner to estimate row counts and choose execution plans. Stale or insufficient statistics can lead to poor plans. Autovacuum normally performs automatic analysis, but manual ANALYZE may be appropriate after significant data changes or bulk loads."
  },
  {
    "type": "command",
    "title": "6. Analyze tables after major data changes",
    "body": "Run ANALYZE after a large data load or significant data distribution change when automatic statistics collection has not yet caught up. Consider analyzing selected tables rather than unnecessarily scanning the entire database.",
    "code": "ANALYZE public.orders;\n\n-- Analyze selected columns:\nANALYZE public.orders (customer_id, order_status, created_at);"
  },
  {
    "type": "command",
    "title": "7. Monitor dead tuples and vacuum activity",
    "body": "Use pg_stat_user_tables to review estimated dead tuples, live tuples, vacuum timestamps, and automatic maintenance activity. These counters are monitoring indicators, not exact physical measurements of table bloat.",
    "code": "SELECT schemaname, relname,\n       n_live_tup,\n       n_dead_tup,\n       last_vacuum,\n       last_autovacuum,\n       last_analyze,\n       last_autoanalyze,\n       vacuum_count,\n       autovacuum_count\nFROM pg_stat_user_tables\nORDER BY n_dead_tup DESC\nLIMIT 30;"
  },
  {
    "type": "concept",
    "title": "8. Autovacuum configuration and operational responsibilities",
    "body": "Autovacuum automatically performs VACUUM and ANALYZE based on configured thresholds and table activity. Important settings include autovacuum, autovacuum_vacuum_threshold, autovacuum_vacuum_scale_factor, autovacuum_analyze_threshold, autovacuum_analyze_scale_factor, and autovacuum_max_workers. Tune these settings based on observed workload and table behavior rather than applying one aggressive setting everywhere."
  },
  {
    "type": "command",
    "title": "9. Review effective autovacuum settings",
    "body": "Inspect the effective configuration and identify whether a setting requires a reload or restart. Some settings are context-dependent and may be overridden at database, role, or table level.",
    "code": "SELECT name, setting, unit,\n       context, source, pending_restart\nFROM pg_settings\nWHERE name LIKE 'autovacuum%'\nORDER BY name;"
  },
  {
    "type": "concept",
    "title": "10. Table-level autovacuum tuning",
    "body": "Large or frequently updated tables may need table-specific autovacuum settings. Per-table storage parameters can lower vacuum thresholds or scale factors for busy relations. Measure the impact and document each exception. Avoid disabling autovacuum without a carefully designed and monitored alternative."
  },
  {
    "type": "command",
    "title": "11. Inspect table storage parameters",
    "body": "Review relation-level storage parameters to understand whether a table has custom autovacuum or fillfactor settings.",
    "code": "SELECT n.nspname AS schema_name,\n       c.relname AS table_name,\n       c.reloptions\nFROM pg_class c\nJOIN pg_namespace n ON n.oid = c.relnamespace\nWHERE c.relkind IN ('r', 'm')\n  AND c.reloptions IS NOT NULL\nORDER BY n.nspname, c.relname;"
  },
  {
    "type": "concept",
    "title": "12. Index maintenance fundamentals",
    "body": "Indexes accelerate data access but add storage and write overhead. Index maintenance should be driven by evidence such as index size, usage, query plans, write workload, and index health. A large index is not automatically a bad index, and low scan counts alone do not prove that an index is unused."
  },
  {
    "type": "command",
    "title": "13. Review index size and usage statistics",
    "body": "Use index statistics and relation size functions to identify large indexes and review their recorded scan activity. Interpret results over a representative workload period and consider statistics reset times.",
    "code": "SELECT schemaname, relname AS table_name,\n       indexrelname AS index_name,\n       idx_scan,\n       idx_tup_read,\n       idx_tup_fetch,\n       pg_size_pretty(pg_relation_size(indexrelid)) AS index_size\nFROM pg_stat_user_indexes\nORDER BY pg_relation_size(indexrelid) DESC\nLIMIT 30;"
  },
  {
    "type": "concept",
    "title": "14. REINDEX and when to use it",
    "body": "REINDEX rebuilds an index. It may be appropriate for index corruption recovery, significant index bloat, or other documented maintenance requirements. Rebuilding indexes consumes I/O, CPU, and temporary storage. Assess locks, workload impact, free space, and recovery arrangements before proceeding."
  },
  {
    "type": "command",
    "title": "15. REINDEX CONCURRENTLY",
    "body": "For supported PostgreSQL versions, REINDEX INDEX CONCURRENTLY can rebuild an index while allowing ordinary table writes to continue. It takes longer and has additional operational considerations. It cannot be executed inside a transaction block. Confirm version support and inspect the official documentation before scheduling.",
    "code": "REINDEX INDEX CONCURRENTLY public.orders_customer_id_idx;"
  },
  {
    "type": "concept",
    "title": "16. Understand index maintenance risks",
    "body": "Concurrent index rebuilding can create additional temporary index storage and may leave invalid indexes after interrupted operations. Check index validity after the operation. Do not automatically drop an invalid index without understanding dependencies and the cause of the failure."
  },
  {
    "type": "command",
    "title": "17. Verify index validity",
    "body": "Inspect index validity and readiness using PostgreSQL catalog information after index maintenance.",
    "code": "SELECT ns.nspname AS schema_name,\n       tbl.relname AS table_name,\n       idx.relname AS index_name,\n       i.indisvalid,\n       i.indisready,\n       i.indislive\nFROM pg_index i\nJOIN pg_class idx ON idx.oid = i.indexrelid\nJOIN pg_class tbl ON tbl.oid = i.indrelid\nJOIN pg_namespace ns ON ns.oid = tbl.relnamespace\nORDER BY ns.nspname, tbl.relname, idx.relname;"
  },
  {
    "type": "exercise",
    "title": "18. Maintenance planning exercise",
    "body": "A production database has a large orders table with frequent updates, growing dead tuple estimates, and increasing index storage. Design a maintenance plan. Review vacuum statistics, autovacuum settings, index usage, table size, query plans, and available disk space. Decide whether ANALYZE, ordinary VACUUM, or index rebuilding is justified. Define a maintenance window, monitoring plan, success criteria, and post-maintenance verification. Do not perform disruptive operations on a production database without approval."
  }
]
$json$::jsonb AS content
    FROM target_module tm
)
INSERT INTO public.lessons (
    module_id,
    title,
    slug,
    summary,
    content,
    estimated_minutes,
    difficulty,
    is_published
)
SELECT
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

-- Verification
SELECT
    lp.code AS learning_path,
    lm.title AS module,
    l.title AS lesson,
    l.slug,
    l.difficulty,
    l.estimated_minutes,
    l.is_published,
    jsonb_array_length(l.content) AS content_sections
FROM public.lessons l
JOIN public.learning_modules lm ON lm.id = l.module_id
JOIN public.learning_paths lp ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-routine-maintenance-index-maintenance';

-- Part 3I, Chunk 2
-- PostgreSQL Major and Minor Version Upgrades

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Maintenance, Upgrades and Patching'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Major and Minor Version Upgrades'::text AS title,
        'postgresql-major-minor-version-upgrades'::text AS slug,
        'Understand PostgreSQL release management, major and minor upgrades, pg_upgrade, compatibility assessment, upgrade planning, validation, and production rollback strategies.'::text AS summary,
        70::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        $json$
[
  {
    "type": "concept",
    "title": "1. PostgreSQL release versioning",
    "body": "PostgreSQL uses major and minor release versions. A major release introduces new features and may require a database upgrade procedure. Minor releases deliver bug fixes and security fixes within a supported major release. Understand the release numbering used by the installed PostgreSQL version before planning maintenance."
  },
  {
    "type": "concept",
    "title": "2. Major upgrade versus minor upgrade",
    "body": "A major upgrade moves a database cluster between major PostgreSQL versions, such as PostgreSQL 15 to PostgreSQL 16. A minor upgrade stays within the same major release series. Major upgrades require compatibility checks and a supported migration method. Minor upgrades generally replace PostgreSQL binaries and restart the server according to the operating-system or managed-service procedure."
  },
  {
    "type": "concept",
    "title": "3. Upgrade planning and ownership",
    "body": "Create an upgrade plan containing the source and target versions, business justification, compatibility assessment, maintenance window, application owner, DBA owner, backup status, storage requirements, testing results, communication plan, recovery strategy, and success criteria. Obtain approval before production execution."
  },
  {
    "type": "command",
    "title": "4. Identify the current PostgreSQL version",
    "body": "Capture the exact server version and version number before beginning an upgrade assessment.",
    "code": "SELECT version();\n\nSHOW server_version;\n\nSHOW server_version_num;"
  },
  {
    "type": "concept",
    "title": "5. Review release notes and compatibility",
    "body": "Read release notes for every relevant target major version and intervening releases. Identify removed or changed features, SQL behavior changes, configuration changes, extension compatibility requirements, authentication changes, and deprecated functionality. Review application drivers, connection poolers, monitoring agents, backup tools, and operational automation."
  },
  {
    "type": "concept",
    "title": "6. PostgreSQL upgrade methods",
    "body": "Common approaches include pg_upgrade, logical dump and restore, logical replication-based migration, and provider-managed upgrade workflows. Select the method according to downtime tolerance, database size, compatibility, available storage, rollback requirements, and managed-service restrictions."
  },
  {
    "type": "concept",
    "title": "7. Understand pg_upgrade",
    "body": "pg_upgrade upgrades an existing PostgreSQL data directory to a newer major version using compatible old and new binaries. It checks upgrade compatibility and can use copy, link, or supported clone methods depending on platform capabilities. Review the official documentation for the exact version combination and operating-system requirements."
  },
  {
    "type": "command",
    "title": "8. pg_upgrade pre-upgrade checks",
    "body": "A typical pre-upgrade check uses the target version's pg_upgrade binary with the old and new data directories. Directory paths and binary locations are installation-specific. Execute this only in a planned upgrade environment.",
    "code": "pg_upgrade \\\n  --check \\\n  --old-datadir=/path/to/old/data \\\n  --new-datadir=/path/to/new/data \\\n  --old-bindir=/path/to/old/bin \\\n  --new-bindir=/path/to/new/bin"
  },
  {
    "type": "concept",
    "title": "9. Backup and recovery preparation",
    "body": "Before a major upgrade, take a verified backup and ensure that the recovery procedure is understood. Record backup timestamps, backup location, WAL availability where relevant, recovery credentials, and restore-test evidence. A backup that has not been tested should not be treated as a guaranteed rollback mechanism."
  },
  {
    "type": "concept",
    "title": "10. Extension compatibility assessment",
    "body": "Extensions may require compatible binaries for the target PostgreSQL version. Inventory installed extensions, their versions, availability, and dependencies. Confirm that the target environment supports each required extension and that any extension-specific upgrade procedure is documented."
  },
  {
    "type": "command",
    "title": "11. Inventory installed extensions",
    "body": "Capture the installed extension inventory and available extension versions before upgrading.",
    "code": "SELECT e.extname,\n       e.extversion,\n       n.nspname AS schema_name\nFROM pg_extension e\nJOIN pg_namespace n ON n.oid = e.extnamespace\nORDER BY e.extname;\n\nSELECT name, default_version, installed_version\nFROM pg_available_extensions\nORDER BY name;"
  },
  {
    "type": "concept",
    "title": "12. Configuration review during upgrades",
    "body": "Review configuration parameters that may have changed between major versions. Compare the existing configuration with the target version's defaults and supported settings. Pay particular attention to memory, WAL, replication, authentication, logging, planner, and autovacuum settings. Do not blindly copy an old configuration file into a new installation."
  },
  {
    "type": "command",
    "title": "13. Capture important configuration parameters",
    "body": "Export the effective values of important settings for comparison and change tracking.",
    "code": "SELECT name, setting, unit,\n       source, context, pending_restart\nFROM pg_settings\nWHERE name IN (\n  'max_connections',\n  'shared_buffers',\n  'work_mem',\n  'maintenance_work_mem',\n  'wal_level',\n  'max_wal_size',\n  'archive_mode',\n  'autovacuum'\n)\nORDER BY name;"
  },
  {
    "type": "concept",
    "title": "14. Application compatibility testing",
    "body": "Test application connections, authentication, critical SQL statements, stored procedures, extensions, drivers, ORM behavior, scheduled jobs, reporting, backup tools, and monitoring integrations. Use representative workloads and compare execution plans and response times against the existing version."
  },
  {
    "type": "concept",
    "title": "15. Upgrade execution and change control",
    "body": "Follow the approved runbook. Confirm that application traffic is handled according to the maintenance plan, backups are available, monitoring is active, and the source environment is preserved as required. Record execution timestamps and command results. Do not improvise destructive steps during a production upgrade."
  },
  {
    "type": "concept",
    "title": "16. Post-upgrade statistics and validation",
    "body": "After a major upgrade, validate database availability, application connectivity, roles, privileges, extensions, scheduled jobs, replication, backups, and critical queries. Refresh planner statistics using the recommended post-upgrade procedure. Review query performance because changed planner behavior or statistics may affect execution plans."
  },
  {
    "type": "command",
    "title": "17. Post-upgrade database validation",
    "body": "Run basic read-only checks after the upgraded database is available.",
    "code": "SELECT version();\n\nSELECT datname,\n       pg_size_pretty(pg_database_size(datname)) AS size\nFROM pg_database\nWHERE datistemplate = false\nORDER BY pg_database_size(datname) DESC;\n\nSELECT extname, extversion\nFROM pg_extension\nORDER BY extname;\n\nSELECT pg_is_in_recovery();"
  },
  {
    "type": "concept",
    "title": "18. Rollback and recovery strategy",
    "body": "A major upgrade rollback is not always a simple downgrade. The rollback strategy may require restoring the pre-upgrade backup, switching traffic back to the preserved source environment, or using a migration architecture that supports controlled reverse synchronization. Define the rollback decision point, acceptable data-loss window, and responsibilities before starting."
  },
  {
    "type": "troubleshooting",
    "title": "19. Troubleshooting common upgrade failures",
    "body": "Common problems include incompatible extensions, unsupported data types or features, insufficient disk space, missing shared libraries, incorrect directory permissions, incompatible locale or collation settings, and configuration errors. Read the complete upgrade logs, identify the first meaningful error, resolve the underlying issue in a test environment, and repeat validation before production execution."
  },
  {
    "type": "exercise",
    "title": "20. Upgrade planning exercise",
    "body": "Scenario: a business application currently runs PostgreSQL 15 and must move to PostgreSQL 17. Prepare an upgrade assessment. Identify release notes, extension compatibility, application driver support, backup and restore evidence, disk requirements, upgrade method, maintenance window, testing plan, rollback approach, and post-upgrade checks. Explain why a major upgrade must be rehearsed before production."
  },
  {
    "type": "interview",
    "title": "21. PostgreSQL upgrade interview questions",
    "body": "Questions: What is the difference between a major and minor upgrade? How does pg_upgrade work? When would you choose logical migration instead? Why must extensions be checked? What happens to planner statistics after an upgrade? Why is rollback not always a simple downgrade? Strong answers should connect technical compatibility with business downtime, recoverability, and controlled change management."
  }
]
$json$::jsonb AS content
    FROM target_module tm
)
INSERT INTO public.lessons (
    module_id,
    title,
    slug,
    summary,
    content,
    estimated_minutes,
    difficulty,
    is_published
)
SELECT
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

-- Verification
SELECT
    lp.code AS learning_path,
    lm.title AS module,
    l.title AS lesson,
    l.slug,
    l.difficulty,
    l.estimated_minutes,
    l.is_published,
    jsonb_array_length(l.content) AS content_sections
FROM public.lessons l
JOIN public.learning_modules lm ON lm.id = l.module_id
JOIN public.learning_paths lp ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-major-minor-version-upgrades';

-- Part 3I, Chunk 3
-- PostgreSQL pg_upgrade Deep Dive and Upgrade Execution

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Maintenance, Upgrades and Patching'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL pg_upgrade Deep Dive and Upgrade Execution'::text AS title,
        'postgresql-pg-upgrade-deep-dive-execution'::text AS slug,
        'Master pg_upgrade architecture, prechecks, compatibility validation, upgrade modes, execution planning, troubleshooting, post-upgrade tasks, and production verification.'::text AS summary,
        75::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        $json$
[
  {
    "type": "concept",
    "title": "1. What pg_upgrade does",
    "body": "pg_upgrade transfers database cluster metadata and data files into a new PostgreSQL major-version installation using supported upgrade mechanisms. It avoids the need to export and reload every database object through logical SQL. The source and target PostgreSQL installations must meet the compatibility requirements documented for the selected upgrade."
  },
  {
    "type": "concept",
    "title": "2. Understand old and new cluster requirements",
    "body": "The old cluster must be accessible using the old PostgreSQL binaries, and the new cluster must be initialized using the target version's initdb. Both clusters need compatible operating-system environments, locale and encoding considerations, and required extension libraries. Never point an upgrade command at an arbitrary or unverified data directory."
  },
  {
    "type": "concept",
    "title": "3. Plan the upgrade directory structure",
    "body": "Document the old binary directory, new binary directory, old data directory, new data directory, socket or connection settings, ownership, permissions, and disk layout. Confirm that the target data directory is a correctly initialized empty cluster. Use the official version-specific pg_upgrade documentation to validate the exact command options."
  },
  {
    "type": "command",
    "title": "4. Locate PostgreSQL binaries",
    "body": "On Linux installations, binary locations vary by distribution and installation method. The following commands help identify the active client and server utilities. They do not prove which data directory is currently serving production.",
    "code": "which psql\nwhich pg_upgrade\nwhich initdb\npsql --version\npg_upgrade --version"
  },
  {
    "type": "concept",
    "title": "5. Verify cluster identity before upgrading",
    "body": "Identify the running server's version, data directory, configuration file, port, and service ownership. This prevents accidental upgrades of the wrong cluster. Confirm these details with the operating-system service configuration and PostgreSQL runtime information."
  },
  {
    "type": "command",
    "title": "6. Inspect running cluster configuration",
    "body": "Run these SQL queries on the existing cluster to identify important paths and runtime settings.",
    "code": "SELECT version();\n\nSHOW data_directory;\nSHOW config_file;\nSHOW hba_file;\nSHOW port;\nSHOW archive_mode;\n\nSELECT pg_postmaster_start_time();"
  },
  {
    "type": "concept",
    "title": "7. Initialize the target cluster",
    "body": "The new PostgreSQL installation requires a target data directory initialized with the target version's initdb. Initialization parameters such as encoding and locale should be compatible with the source cluster and the upgrade method. Never initialize over an existing production data directory."
  },
  {
    "type": "command",
    "title": "8. Example target cluster initialization",
    "body": "This is an illustrative Linux command. Replace the paths and operating-system account with values from the approved upgrade plan. Execute only in the designated target environment.",
    "code": "initdb -D /path/to/new/data"
  },
  {
    "type": "concept",
    "title": "9. pg_upgrade compatibility checks",
    "body": "The check mode validates important upgrade prerequisites without performing the actual upgrade. It can identify unsupported data types, incompatible extensions, missing libraries, and other issues. Review the complete generated output and resolve every blocking issue before the actual upgrade."
  },
  {
    "type": "command",
    "title": "10. Execute pg_upgrade check mode",
    "body": "An example command for separate old and new binary and data directories is shown below. Exact arguments may differ by PostgreSQL release and installation layout.",
    "code": "pg_upgrade --check \\\n  --old-datadir=/path/to/old/data \\\n  --new-datadir=/path/to/new/data \\\n  --old-bindir=/path/to/old/bin \\\n  --new-bindir=/path/to/new/bin"
  },
  {
    "type": "concept",
    "title": "11. Understand copy mode",
    "body": "Copy mode copies database files into the new cluster. It generally requires additional disk capacity and can take longer for large databases. Its operational advantage is that the original source data files remain separate from the new cluster's files."
  },
  {
    "type": "concept",
    "title": "12. Understand link mode",
    "body": "Link mode uses hard links to avoid copying the underlying data files. It can significantly reduce upgrade time and additional storage requirements, but the old and new clusters become dependent on shared file contents. Once the new cluster starts and modifies linked files, the old cluster must not be treated as a safe independent rollback copy."
  },
  {
    "type": "concept",
    "title": "13. Understand clone mode",
    "body": "Where supported by the platform and filesystem, clone mode can use copy-on-write capabilities to create the new cluster efficiently. Confirm that the filesystem and PostgreSQL version support the required behavior. Never assume clone mode is available on every Linux or storage platform."
  },
  {
    "type": "concept",
    "title": "14. Upgrade execution and operational sequence",
    "body": "A controlled upgrade normally includes application traffic coordination, stopping the old server, confirming the target cluster state, executing the approved upgrade, reviewing logs, applying required configuration, starting the new server, and performing validation. The precise sequence depends on the selected upgrade method and platform."
  },
  {
    "type": "concept",
    "title": "15. Analyze generated upgrade scripts",
    "body": "pg_upgrade may generate scripts for post-upgrade tasks such as rebuilding statistics and updating extension-related objects. Review the generated scripts and their purpose before execution. Execute required tasks using the correct target-version binaries and approved database permissions."
  },
  {
    "type": "command",
    "title": "16. Rebuild optimizer statistics",
    "body": "After a major upgrade, use the generated analyze_new_cluster script when provided by pg_upgrade. It is designed for the upgrade environment and should be reviewed before execution. An alternative controlled approach is to analyze databases individually using the target version's utilities.",
    "code": "vacuumdb --all --analyze-in-stages"
  },
  {
    "type": "troubleshooting",
    "title": "17. Troubleshooting pg_upgrade failures",
    "body": "Common failures include incorrect data directory paths, mismatched binary versions, unsupported extensions, missing shared libraries, permission problems, incompatible collations, and insufficient disk space. Start with the first meaningful error in the pg_upgrade output and logs. Resolve the issue in a test environment and repeat the check mode before attempting production execution."
  },
  {
    "type": "concept",
    "title": "18. Post-upgrade cleanup and old cluster retention",
    "body": "Do not immediately delete the old cluster after an upgrade. Retain it according to the approved recovery and retention plan. Verify the new cluster, backup strategy, application behavior, and operational monitoring first. Only remove old files after explicit approval and confirmation that they are no longer required for recovery."
  },
  {
    "type": "command",
    "title": "19. Validate upgraded database objects",
    "body": "Run representative catalog and application checks to confirm that databases and important relations are present. These queries are examples; production validation must also include application-level tests.",
    "code": "SELECT datname\nFROM pg_database\nWHERE datistemplate = false\nORDER BY datname;\n\nSELECT schemaname, count(*) AS table_count\nFROM pg_tables\nWHERE schemaname NOT IN ('pg_catalog', 'information_schema')\nGROUP BY schemaname\nORDER BY schemaname;"
  },
  {
    "type": "exercise",
    "title": "20. pg_upgrade rehearsal exercise",
    "body": "Build a non-production rehearsal plan for moving a PostgreSQL cluster to a newer major version. Document the old and new binary paths, cluster directories, extension inventory, compatibility check results, upgrade mode, storage requirements, expected downtime, generated scripts, and validation queries. Compare copy and link mode risks. Explain which recovery options remain available after the target cluster begins accepting writes."
  },
  {
    "type": "interview",
    "title": "21. Advanced pg_upgrade interview questions",
    "body": "Questions: Why must the target cluster be initialized? What does pg_upgrade --check validate? How do copy and link modes differ? Why is link mode a rollback risk? What are the common extension compatibility issues? What post-upgrade tasks are required? How do you prove an upgrade is successful? Strong answers should address technical prerequisites, operational safety, recovery, and application validation."
  }
]
$json$::jsonb AS content
    FROM target_module tm
)
INSERT INTO public.lessons (
    module_id,
    title,
    slug,
    summary,
    content,
    estimated_minutes,
    difficulty,
    is_published
)
SELECT
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

-- Verification
SELECT
    lp.code AS learning_path,
    lm.title AS module,
    l.title AS lesson,
    l.slug,
    l.difficulty,
    l.estimated_minutes,
    l.is_published,
    jsonb_array_length(l.content) AS content_sections
FROM public.lessons l
JOIN public.learning_modules lm ON lm.id = l.module_id
JOIN public.learning_paths lp ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-pg-upgrade-deep-dive-execution';

-- Part 3I, Chunk 4
-- PostgreSQL Extensions: Installation, Upgrades and Compatibility

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Maintenance, Upgrades and Patching'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Extensions: Installation, Upgrades and Compatibility'::text AS title,
        'postgresql-extensions-installation-upgrades-compatibility'::text AS slug,
        'Learn PostgreSQL extension architecture, installation prerequisites, extension version management, compatibility checks, safe upgrades, troubleshooting, and production governance.'::text AS summary,
        65::integer AS estimated_minutes,
        'intermediate'::text AS difficulty,
        $json$
[
  {
    "type": "concept",
    "title": "1. PostgreSQL extension architecture",
    "body": "Extensions add functionality to PostgreSQL without requiring every feature to be implemented in the core server. They can provide data types, functions, operators, indexes, monitoring capabilities, and other database functionality. Extensions may require server-side shared libraries, control files, SQL installation scripts, and compatible PostgreSQL versions."
  },
  {
    "type": "concept",
    "title": "2. Extension installation components",
    "body": "An extension commonly consists of a control file, one or more SQL installation scripts, and optionally a compiled shared library. The control file describes metadata such as the default version and dependencies. Installation scripts create database objects. Compiled extensions must be built or supplied for the correct operating system and PostgreSQL environment."
  },
  {
    "type": "command",
    "title": "3. Identify installed extensions",
    "body": "Query pg_extension to identify extensions installed in the current database. Extensions are generally installed separately in each database.",
    "code": "SELECT extname,\n       extversion,\n       extnamespace::regnamespace AS extension_schema\nFROM pg_extension\nORDER BY extname;"
  },
  {
    "type": "command",
    "title": "4. Review available extension versions",
    "body": "Use pg_available_extensions to identify extensions available to the current server installation and compare installed versions with available default versions.",
    "code": "SELECT name,\n       default_version,\n       installed_version,\n       comment\nFROM pg_available_extensions\nORDER BY name;"
  },
  {
    "type": "concept",
    "title": "5. CREATE EXTENSION prerequisites",
    "body": "Before installing an extension, confirm that the extension is supported by the PostgreSQL version, its files are installed on the server, required shared libraries are available, and the executing role has the required privileges. Managed database services may restrict available extensions and require parameter or provider-specific configuration."
  },
  {
    "type": "command",
    "title": "6. Install an extension",
    "body": "The following example installs pg_stat_statements when it is available and permitted. Some installations require shared_preload_libraries configuration and a server restart before the extension can collect statistics.",
    "code": "CREATE EXTENSION IF NOT EXISTS pg_stat_statements;"
  },
  {
    "type": "concept",
    "title": "7. Understand shared_preload_libraries",
    "body": "Some extensions must be loaded when PostgreSQL starts because they use shared memory or server hooks. shared_preload_libraries controls which libraries are loaded at server startup. Changes commonly require a restart rather than a simple configuration reload. Verify provider-specific procedures when using managed PostgreSQL."
  },
  {
    "type": "command",
    "title": "8. Inspect preload configuration",
    "body": "Review the effective shared preload configuration and determine whether a restart is pending.",
    "code": "SHOW shared_preload_libraries;\n\nSELECT name, setting, context,\n       source, pending_restart\nFROM pg_settings\nWHERE name = 'shared_preload_libraries';"
  },
  {
    "type": "concept",
    "title": "9. Extension version management",
    "body": "An extension can have a version installed in a database and one or more versions available on the server. The server must have the required upgrade scripts before an extension can move between versions. An extension's availability does not automatically mean that its database objects have been upgraded."
  },
  {
    "type": "command",
    "title": "10. Upgrade an extension",
    "body": "Use ALTER EXTENSION UPDATE when the desired upgrade path is available. Confirm the target version and compatibility first. Review the extension documentation and test the upgrade in a non-production environment.",
    "code": "ALTER EXTENSION pg_stat_statements UPDATE;"
  },
  {
    "type": "concept",
    "title": "11. Specify an extension target version",
    "body": "Some extensions support multiple versions and explicit upgrade targets. An upgrade may require a sequence of intermediate upgrade scripts. Never assume that every installed version can upgrade directly to every available version."
  },
  {
    "type": "command",
    "title": "12. Check extension upgrade paths",
    "body": "The pg_extension_update_paths function reports available upgrade paths for an extension based on the server's installed extension scripts.",
    "code": "SELECT source, target, path\nFROM pg_extension_update_paths('pg_stat_statements')\nWHERE path IS NOT NULL\nORDER BY source, target;"
  },
  {
    "type": "concept",
    "title": "13. Extension compatibility during major upgrades",
    "body": "Before upgrading PostgreSQL itself, verify that every required extension is available for the target major version. Check the extension's supported versions, compiled libraries, dependencies, upgrade scripts, and provider restrictions. A PostgreSQL major upgrade can fail or leave required functionality unavailable if extension compatibility is overlooked."
  },
  {
    "type": "troubleshooting",
    "title": "14. Troubleshooting extension installation failures",
    "body": "Common errors include extension control files missing, shared library loading failures, insufficient privileges, unsupported server versions, missing dependencies, and unavailable upgrade scripts. Read the complete error message, verify server-side files and configuration, confirm the extension is supported, and involve the platform administrator when installation requires operating-system changes."
  },
  {
    "type": "concept",
    "title": "15. Extension security and governance",
    "body": "Extensions execute functionality inside the database server and may introduce additional privileges or security considerations. Install only approved extensions from trusted sources. Review ownership, permissions, update history, vulnerability information, and operational impact. Restrict extension installation privileges and document the business purpose of each extension."
  },
  {
    "type": "command",
    "title": "16. Review extension-owned objects",
    "body": "Extension dependencies can be inspected through PostgreSQL system catalogs. The following query lists objects associated with extensions in the current database.",
    "code": "SELECT e.extname,\n       d.classid::regclass AS catalog_name,\n       d.objid,\n       d.objsubid,\n       d.deptype\nFROM pg_depend d\nJOIN pg_extension e\n  ON d.refclassid = 'pg_extension'::regclass\n AND d.refobjid = e.oid\nWHERE d.deptype = 'e'\nORDER BY e.extname, catalog_name::text;"
  },
  {
    "type": "concept",
    "title": "17. Removing extensions safely",
    "body": "DROP EXTENSION removes extension-managed objects and can affect application functionality. Review dependencies and application usage before removal. CASCADE may remove dependent objects and should never be used casually in production. Document the extension's purpose and verify that the application no longer requires it."
  },
  {
    "type": "command",
    "title": "18. Check extension dependencies before removal",
    "body": "Use PostgreSQL dependency inspection and test any removal in a non-production environment. The RESTRICT behavior is the safer default because it prevents removal when dependent objects exist.",
    "code": "DROP EXTENSION extension_name RESTRICT;"
  },
  {
    "type": "exercise",
    "title": "19. Extension lifecycle exercise",
    "body": "Scenario: a PostgreSQL database uses pg_stat_statements and another third-party extension. The organization plans a major PostgreSQL upgrade. Prepare an extension inventory, identify installed and available versions, check target-version support, review shared library requirements, validate upgrade paths, and build a test plan. Define how you will verify extension functionality after the database upgrade."
  },
  {
    "type": "interview",
    "title": "20. Extension administration interview questions",
    "body": "Questions: What files make up a PostgreSQL extension? What is the difference between an available and installed extension? Why does shared_preload_libraries sometimes require a restart? How does ALTER EXTENSION UPDATE work? How do you validate extension compatibility during a major upgrade? What are the security risks of installing unapproved extensions?"
  }
]
$json$::jsonb AS content
    FROM target_module tm
)
INSERT INTO public.lessons (
    module_id,
    title,
    slug,
    summary,
    content,
    estimated_minutes,
    difficulty,
    is_published
)
SELECT
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

-- Verification
SELECT
    lp.code AS learning_path,
    lm.title AS module,
    l.title AS lesson,
    l.slug,
    l.difficulty,
    l.estimated_minutes,
    l.is_published,
    jsonb_array_length(l.content) AS content_sections
FROM public.lessons l
JOIN public.learning_modules lm ON lm.id = l.module_id
JOIN public.learning_paths lp ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-extensions-installation-upgrades-compatibility';

-- Part 3I, Chunk 5
-- PostgreSQL Security Patching and Vulnerability Management

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Maintenance, Upgrades and Patching'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Security Patching and Vulnerability Management'::text AS title,
        'postgresql-security-patching-vulnerability-management'::text AS slug,
        'Learn PostgreSQL security patch management, vulnerability assessment, release monitoring, risk prioritization, controlled patch deployment, validation, and production security maintenance.'::text AS summary,
        65::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        $json$
[
  {
    "type": "concept",
    "title": "1. Why PostgreSQL security patching matters",
    "body": "Database servers store critical business information and expose authentication, network, SQL execution, extension, and operating-system interfaces. Security patching reduces exposure to known vulnerabilities and helps maintain supported, reliable database environments. A DBA must coordinate database, operating-system, extension, and managed-service security updates."
  },
  {
    "type": "concept",
    "title": "2. Understand PostgreSQL security advisories",
    "body": "PostgreSQL publishes security information through official announcements and release notes. Review affected major versions, fixed minor releases, severity, prerequisites, and available mitigations. Do not assume that every vulnerability affects every PostgreSQL installation. Confirm whether the installed version and enabled features are in scope."
  },
  {
    "type": "concept",
    "title": "3. Vulnerability management lifecycle",
    "body": "A structured vulnerability lifecycle includes asset inventory, advisory monitoring, applicability assessment, risk classification, remediation planning, testing, deployment, validation, and evidence retention. Record the affected system, vulnerability identifier where available, responsible owner, target date, mitigation, and final remediation status."
  },
  {
    "type": "concept",
    "title": "4. Distinguish database and operating-system patches",
    "body": "PostgreSQL server updates, extension updates, operating-system package updates, and infrastructure firmware updates are different maintenance activities. Each can have different compatibility, restart, testing, and rollback requirements. A complete patch plan must account for all layers hosting the database service."
  },
  {
    "type": "command",
    "title": "5. Identify PostgreSQL version and runtime details",
    "body": "Record the installed server version and key configuration details during a patch assessment.",
    "code": "SELECT version();\n\nSHOW server_version;\nSHOW data_directory;\nSHOW config_file;\nSHOW shared_preload_libraries;"
  },
  {
    "type": "concept",
    "title": "6. Assess patch applicability",
    "body": "Compare the installed PostgreSQL version with the versions identified in the advisory. Check whether the vulnerability requires a particular configuration, extension, authentication mechanism, or feature. Document whether the system is affected, not affected, or requires additional investigation."
  },
  {
    "type": "concept",
    "title": "7. Risk prioritization",
    "body": "Prioritize remediation using severity, exploitability, exposure, business criticality, data sensitivity, and available mitigations. Internet-accessible database endpoints and critical production systems may require urgent treatment. Follow organizational security policy and approved vulnerability-management deadlines."
  },
  {
    "type": "concept",
    "title": "8. Inventory PostgreSQL extensions for security reviews",
    "body": "Third-party extensions and custom server libraries may have separate security advisories and release schedules. Maintain an inventory of extension names, versions, owners, sources, dependencies, and supported PostgreSQL releases. Confirm that every extension remains maintained and approved."
  },
  {
    "type": "command",
    "title": "9. Capture extension inventory",
    "body": "Use this query in each relevant database to record installed extensions and their versions.",
    "code": "SELECT current_database() AS database_name,\n       extname,\n       extversion,\n       extnamespace::regnamespace AS extension_schema\nFROM pg_extension\nORDER BY extname;"
  },
  {
    "type": "concept",
    "title": "10. Build a controlled patch deployment plan",
    "body": "The deployment plan should specify the target release, affected environments, prerequisites, testing evidence, backup status, deployment owner, maintenance window, expected restart or downtime, communication plan, rollback or recovery procedure, and acceptance criteria. Obtain formal change approval before production deployment."
  },
  {
    "type": "concept",
    "title": "11. Pre-patch backup and recovery readiness",
    "body": "Confirm that backups are current, accessible, and recoverable. Review WAL archiving where applicable, backup retention, restore credentials, recovery documentation, and recent restore-test results. For managed database services, understand the provider's backup and point-in-time recovery behavior before scheduling changes."
  },
  {
    "type": "concept",
    "title": "12. Test patches before production",
    "body": "Deploy patches in a representative non-production environment. Validate server startup, authentication, application connections, extensions, scheduled jobs, replication, backup tooling, monitoring, and critical query behavior. Compare performance and error rates with the baseline."
  },
  {
    "type": "concept",
    "title": "13. Understand patch deployment and restart requirements",
    "body": "Some updates require restarting PostgreSQL to load updated server binaries or libraries. Other configuration changes may require reloads or have no runtime effect. Follow the package manager, platform, and release-specific instructions. Never replace running PostgreSQL binaries manually while assuming that the active server has loaded the new code."
  },
  {
    "type": "command",
    "title": "14. Verify server startup after patching",
    "body": "After an approved patch deployment and restart, verify the running server version and startup time.",
    "code": "SELECT version();\n\nSELECT pg_postmaster_start_time();\n\nSELECT now() AS verification_time;"
  },
  {
    "type": "concept",
    "title": "15. Verify application and database health",
    "body": "Post-patch validation should include database availability, authentication, application connectivity, transaction success, query latency, replication state, backup execution, logs, and monitoring alerts. Compare these indicators against pre-patch baselines and investigate unexpected changes."
  },
  {
    "type": "command",
    "title": "16. Post-patch connection and workload checks",
    "body": "Use these read-only queries to check database connectivity and current session activity.",
    "code": "SELECT datname, count(*) AS sessions\nFROM pg_stat_activity\nGROUP BY datname\nORDER BY sessions DESC;\n\nSELECT state, count(*) AS sessions\nFROM pg_stat_activity\nGROUP BY state\nORDER BY sessions DESC;"
  },
  {
    "type": "troubleshooting",
    "title": "17. Troubleshooting failed patch deployments",
    "body": "Possible problems include package dependency conflicts, insufficient disk space, incompatible extension libraries, failed service startup, incorrect configuration, and application incompatibility. Preserve deployment logs, identify the first meaningful error, and follow the approved recovery procedure. Do not delete data directories or improvise binary replacement steps."
  },
  {
    "type": "concept",
    "title": "18. Managed PostgreSQL security patching",
    "body": "Cloud providers may manage PostgreSQL minor updates, maintenance windows, host operating-system patches, and database engine upgrades. Review provider-specific controls, supported versions, maintenance notifications, high-availability behavior, and restart expectations. Customer responsibilities still include application compatibility, extension governance, access control, and recovery validation."
  },
  {
    "type": "concept",
    "title": "19. Security patch evidence and compliance",
    "body": "Maintain records of the advisory, affected assets, assessment, approval, testing, deployment timestamps, installed versions, validation evidence, exceptions, and closure decision. This provides traceability for audits and helps teams identify systems that missed required maintenance."
  },
  {
    "type": "exercise",
    "title": "20. Security patch incident exercise",
    "body": "Scenario: a PostgreSQL security advisory affects a production major release used by your organization. Build a response plan covering version inventory, advisory assessment, extension compatibility, risk prioritization, backup verification, non-production testing, change approval, deployment, post-patch checks, and evidence retention. Explain how you would handle a failed patch or an application regression."
  },
  {
    "type": "interview",
    "title": "21. Security patching interview questions",
    "body": "Questions: How do you assess whether a PostgreSQL security advisory affects your database? What is the difference between a database patch and an operating-system patch? How do you prioritize vulnerabilities? Why must extensions be included in patch planning? What should be validated after a patch? How do you prove that remediation is complete? Strong answers demonstrate risk-based prioritization, controlled changes, recoverability, and evidence-driven verification."
  }
]
$json$::jsonb AS content
    FROM target_module tm
)
INSERT INTO public.lessons (
    module_id,
    title,
    slug,
    summary,
    content,
    estimated_minutes,
    difficulty,
    is_published
)
SELECT
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

-- Verification
SELECT
    lp.code AS learning_path,
    lm.title AS module,
    l.title AS lesson,
    l.slug,
    l.difficulty,
    l.estimated_minutes,
    l.is_published,
    jsonb_array_length(l.content) AS content_sections
FROM public.lessons l
JOIN public.learning_modules lm ON lm.id = l.module_id
JOIN public.learning_paths lp ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-security-patching-vulnerability-management';

-- Part 3I, Chunk 6
-- PostgreSQL Configuration Changes and Restart Planning

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Maintenance, Upgrades and Patching'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Configuration Changes and Restart Planning'::text AS title,
        'postgresql-configuration-changes-restart-planning'::text AS slug,
        'Learn configuration parameter management, parameter contexts, reload versus restart decisions, configuration validation, controlled change deployment, and production verification.'::text AS summary,
        65::integer AS estimated_minutes,
        'intermediate'::text AS difficulty,
        $json$
[
  {
    "type": "concept",
    "title": "1. PostgreSQL configuration management",
    "body": "PostgreSQL behavior is controlled by configuration parameters covering memory, connections, WAL, replication, authentication, logging, query planning, and maintenance. A DBA must understand where settings originate, whether they can change at runtime, and how to validate changes safely."
  },
  {
    "type": "concept",
    "title": "2. Main configuration files",
    "body": "The primary configuration file is postgresql.conf. Client authentication rules are managed through pg_hba.conf, while pg_ident.conf can map operating-system identities to PostgreSQL roles. PostgreSQL can also load configuration from included files. File locations and management procedures differ across distributions and managed services."
  },
  {
    "type": "command",
    "title": "3. Identify active configuration file locations",
    "body": "Use these queries to identify the configuration files currently used by the server.",
    "code": "SHOW config_file;\nSHOW hba_file;\nSHOW ident_file;\nSHOW data_directory;"
  },
  {
    "type": "concept",
    "title": "4. Understand parameter contexts",
    "body": "PostgreSQL parameter context describes when a setting can be changed. Common contexts include postmaster, sighup, superuser, user, and backend. Postmaster settings generally require a restart. SIGHUP settings can generally be applied through configuration reload. User-level settings may be changed for individual sessions or roles where permitted."
  },
  {
    "type": "command",
    "title": "5. Inspect parameter context and source",
    "body": "pg_settings provides effective values, context, source, and pending restart information.",
    "code": "SELECT name, setting, unit,\n       context, source,\n       pending_restart\nFROM pg_settings\nWHERE name IN (\n  'max_connections',\n  'shared_buffers',\n  'work_mem',\n  'maintenance_work_mem',\n  'log_min_duration_statement',\n  'shared_preload_libraries',\n  'wal_level'\n)\nORDER BY name;"
  },
  {
    "type": "concept",
    "title": "6. Reload versus restart",
    "body": "A reload asks PostgreSQL to reread configuration files without stopping the server. A restart stops and starts the PostgreSQL server process. Reloadable parameters can generally take effect after a reload, while postmaster-context parameters require restart. Always check the parameter context rather than assuming that every setting can be reloaded."
  },
  {
    "type": "command",
    "title": "7. Reload PostgreSQL configuration",
    "body": "The SQL function pg_reload_conf requests a configuration reload. It returns whether the signal request was successfully sent, not whether every configuration value was accepted. Inspect pg_file_settings and the PostgreSQL logs for errors.",
    "code": "SELECT pg_reload_conf();"
  },
  {
    "type": "command",
    "title": "8. Inspect configuration file errors",
    "body": "pg_file_settings reports configuration entries and parsing or validation errors. Use it after changing configuration files.",
    "code": "SELECT sourcefile,\n       sourceline,\n       name,\n       setting,\n       applied,\n       error\nFROM pg_file_settings\nWHERE error IS NOT NULL\n   OR applied = false\nORDER BY sourcefile, sourceline;"
  },
  {
    "type": "concept",
    "title": "9. Understand parameter precedence",
    "body": "Effective settings can come from configuration files, command-line options, database-level settings, role-level settings, session settings, and defaults. The source column in pg_settings helps identify the active source. A DBA should understand precedence before changing a parameter that appears to be ignored."
  },
  {
    "type": "command",
    "title": "10. Review role and database settings",
    "body": "Inspect settings configured for individual roles or databases. These values may override general configuration for relevant sessions.",
    "code": "SELECT COALESCE(d.datname, '*') AS database_name,\n       COALESCE(r.rolname, '*') AS role_name,\n       s.setconfig\nFROM pg_db_role_setting s\nLEFT JOIN pg_database d ON d.oid = s.setdatabase\nLEFT JOIN pg_roles r ON r.oid = s.setrole\nORDER BY database_name, role_name;"
  },
  {
    "type": "concept",
    "title": "11. Safe configuration change procedure",
    "body": "Record the existing value, reason for change, expected impact, parameter context, resource implications, approval, and rollback value. Change one logical group of settings at a time. Validate syntax, reload or restart as required, confirm effective values, and monitor application behavior."
  },
  {
    "type": "concept",
    "title": "12. Configuration backup and change tracking",
    "body": "Keep version-controlled configuration templates or controlled backups according to security policy. Protect secrets and sensitive connection details. Record who changed a setting, when it changed, why it changed, and how the change was validated. Avoid copying configuration files between different major versions without compatibility review."
  },
  {
    "type": "concept",
    "title": "13. Restart planning and availability",
    "body": "A restart may interrupt active connections and transactions. Before restarting, assess application connection handling, connection pool behavior, replication topology, high availability, maintenance window, and failover readiness. Notify affected teams and define explicit pre-restart and post-restart checks."
  },
  {
    "type": "command",
    "title": "14. Check restart requirement indicators",
    "body": "pending_restart identifies settings that have changed in configuration but have not yet taken effect because a restart is required.",
    "code": "SELECT name, setting,\n       context, pending_restart\nFROM pg_settings\nWHERE pending_restart = true\nORDER BY name;"
  },
  {
    "type": "troubleshooting",
    "title": "15. Troubleshooting settings that do not take effect",
    "body": "Possible causes include incorrect file paths, invalid parameter values, a missing reload, a required restart, parameter precedence, permissions, managed-service restrictions, or configuration errors. Check pg_settings, pg_file_settings, PostgreSQL logs, and the provider control plane. Do not repeatedly restart the server without identifying the underlying issue."
  },
  {
    "type": "concept",
    "title": "16. Managed PostgreSQL configuration management",
    "body": "Managed services may expose configuration through parameter groups, server parameters, or provider-specific consoles and APIs. Some settings are unavailable, restricted, or applied through provider maintenance workflows. Check whether a parameter change triggers a restart, failover, or maintenance event before applying it."
  },
  {
    "type": "concept",
    "title": "17. Configuration drift monitoring",
    "body": "Configuration drift occurs when actual settings differ from approved baselines. Monitor critical parameters, compare environments, review manual changes, and maintain documented exceptions. Consistent configuration management reduces unexpected behavior during upgrades, failovers, and incident recovery."
  },
  {
    "type": "exercise",
    "title": "18. Configuration change exercise",
    "body": "Scenario: a DBA needs to change log_min_duration_statement and shared_buffers. Determine each parameter's context, identify its source, establish current values, prepare the configuration change, and decide which operation requires reload or restart. Define a safe deployment window, validation queries, expected application impact, and rollback values."
  },
  {
    "type": "interview",
    "title": "19. Configuration management interview questions",
    "body": "Questions: What is the difference between reload and restart? What does the context column in pg_settings indicate? How do you identify configuration parsing errors? Why might a setting not match the value in postgresql.conf? What does pending_restart mean? How do you safely change parameters in a managed PostgreSQL service?"
  }
]
$json$::jsonb AS content
    FROM target_module tm
)
INSERT INTO public.lessons (
    module_id,
    title,
    slug,
    summary,
    content,
    estimated_minutes,
    difficulty,
    is_published
)
SELECT
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

-- Verification
SELECT
    lp.code AS learning_path,
    lm.title AS module,
    l.title AS lesson,
    l.slug,
    l.difficulty,
    l.estimated_minutes,
    l.is_published,
    jsonb_array_length(l.content) AS content_sections
FROM public.lessons l
JOIN public.learning_modules lm ON lm.id = l.module_id
JOIN public.learning_paths lp ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-configuration-changes-restart-planning';

-- Part 3I - Chunk 7
-- PostgreSQL Tablespace Management and Storage Relocation

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Maintenance, Upgrades and Patching'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Tablespace Management and Storage Relocation'::text AS title,
        'postgresql-tablespace-management-storage-relocation'::text AS slug,
        'Learn how PostgreSQL tablespaces map database objects to filesystem storage, how to create and manage tablespaces, relocate objects safely, monitor capacity and troubleshoot storage problems.'::text AS summary,
        65::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Understanding PostgreSQL Tablespaces',
                'body', 'A tablespace is a named storage location that maps database objects to a filesystem directory. PostgreSQL normally stores database files under its data directory, but tablespaces allow selected objects to reside in other storage locations. Tablespaces provide storage placement flexibility; they do not automatically provide replication, backup, or high availability.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Default Tablespaces',
                'body', 'PostgreSQL provides pg_default and pg_global. pg_default is the default location for ordinary database objects. pg_global stores cluster-wide shared system catalogs. User-created tablespaces provide additional storage locations. Do not attempt to relocate pg_global as if it were an ordinary user tablespace.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '3. Tablespace Architecture and Filesystem Mapping',
                'body', 'Tablespace definitions are stored in PostgreSQL system catalogs. The pg_tablespace catalog contains tablespace metadata. Physical files are mapped through the cluster data directory and the pg_tblspc directory. PostgreSQL manages the internal directory structure. Administrators should not manually rename, move or edit PostgreSQL-managed files.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '4. Inspect Existing Tablespaces',
                'body', 'Use the following queries to inspect tablespaces, their owners, locations and sizes.',
                'commands', jsonb_build_array(
                    'SELECT spcname, pg_get_userbyid(spcowner) AS owner, pg_tablespace_location(oid) AS location FROM pg_tablespace ORDER BY spcname;',
                    'SELECT d.datname, t.spcname FROM pg_database d LEFT JOIN pg_tablespace t ON t.oid = d.dattablespace ORDER BY d.datname;',
                    'SELECT pg_size_pretty(pg_tablespace_size(''pg_default'')) AS default_tablespace_size;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '5. Choosing a Tablespace Location',
                'body', 'Select a dedicated directory on a filesystem with sufficient capacity, appropriate performance and reliable monitoring. Consider IOPS, throughput, latency, redundancy, backup coverage and expected growth. Avoid placing a tablespace on temporary or unreliable storage. Confirm that the operating system mount is available before PostgreSQL starts.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '6. Operating System Permissions',
                'body', 'The tablespace directory must exist before creation and must be accessible to the operating system account running PostgreSQL. PostgreSQL requires restrictive directory permissions. On Linux systems, administrators commonly prepare a dedicated directory owned by the PostgreSQL operating system account with permissions that prevent unauthorized access. Exact commands and account names vary by distribution and installation.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '7. Creating a Tablespace',
                'body', 'Create a directory through an authorized operating system administrator first. Then create the tablespace using a PostgreSQL role with the required privileges.',
                'commands', jsonb_build_array(
                    'CREATE TABLESPACE fast_storage LOCATION ''/database_storage/fast_storage'';',
                    'SELECT spcname, pg_tablespace_location(oid) FROM pg_tablespace WHERE spcname = ''fast_storage'';',
                    'SELECT pg_size_pretty(pg_tablespace_size(''fast_storage''));'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '8. Tablespace Ownership and Privileges',
                'body', 'A tablespace has an owner and can grant CREATE privileges to other roles. A role generally needs CREATE privilege on a tablespace to create objects there. Review ownership and grants as part of access management. Avoid granting broad tablespace privileges without a business requirement.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '9. Managing Tablespace Privileges',
                'body', 'Use PostgreSQL privilege statements to control which roles may create objects in a tablespace.',
                'commands', jsonb_build_array(
                    'GRANT CREATE ON TABLESPACE fast_storage TO application_role;',
                    'REVOKE CREATE ON TABLESPACE fast_storage FROM application_role;',
                    'ALTER TABLESPACE fast_storage OWNER TO database_admin;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '10. Placing a Database in a Tablespace',
                'body', 'A database can be created in a selected tablespace. This determines the default tablespace for objects created in that database unless another tablespace is specified. Moving an existing database to another tablespace is a separate operation and requires planning for locks, capacity, execution time and application impact.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '11. Creating Tables and Indexes in a Tablespace',
                'body', 'Tables and indexes can be assigned to a tablespace independently. This supports workload-specific storage placement, but splitting objects across filesystems introduces additional capacity and recovery considerations.',
                'commands', jsonb_build_array(
                    'CREATE TABLE reporting_events (event_id bigint, event_data jsonb) TABLESPACE fast_storage;',
                    'CREATE INDEX reporting_events_event_id_idx ON reporting_events(event_id) TABLESPACE fast_storage;',
                    'SELECT schemaname, tablename, tablespace FROM pg_tables WHERE tablename = ''reporting_events'';'
                )
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '12. Moving Existing Tables and Indexes',
                'body', 'PostgreSQL supports moving existing relations between tablespaces. Evaluate the operation carefully because moving large objects can consume substantial I/O and may require locks. Schedule production relocation during an approved maintenance window.',
                'commands', jsonb_build_array(
                    'ALTER TABLE reporting_events SET TABLESPACE fast_storage;',
                    'ALTER INDEX reporting_events_event_id_idx SET TABLESPACE fast_storage;',
                    'SELECT c.relname, t.spcname FROM pg_class c JOIN pg_tablespace t ON t.oid = c.reltablespace WHERE c.relname = ''reporting_events'';'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '13. Moving an Entire Database',
                'body', 'ALTER DATABASE ... SET TABLESPACE changes the default tablespace of a database and relocates its database objects according to PostgreSQL behavior. The database must not have active connections during the operation. Plan application disconnection, maintenance window, capacity, rollback strategy and post-move validation. Review the exact behavior for the PostgreSQL version in use before execution.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '14. Monitoring Tablespace Capacity',
                'body', 'Monitor tablespace usage alongside filesystem-level capacity. PostgreSQL reports tablespace size, but operating system monitoring is still necessary to understand total filesystem consumption and remaining space.',
                'commands', jsonb_build_array(
                    'SELECT spcname, pg_size_pretty(pg_tablespace_size(oid)) AS used_size FROM pg_tablespace ORDER BY pg_tablespace_size(oid) DESC;',
                    'SELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size FROM pg_database ORDER BY pg_database_size(datname) DESC;',
                    'SELECT current_setting(''data_directory'') AS data_directory;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '15. Tablespaces and Backup and Recovery',
                'body', 'Tablespaces are part of the physical database storage layout. Physical backup and recovery procedures must account for every tablespace location. Validate backup tooling options, tablespace mappings, mount availability and recovery procedures. A backup strategy that protects only the main data directory may be incomplete when additional tablespaces exist.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '16. Troubleshooting Missing Tablespace Directories',
                'body', 'If a tablespace filesystem is missing or unavailable, PostgreSQL may fail to start or access affected objects. Check operating system mount status, filesystem health, directory ownership, permissions and PostgreSQL logs. Do not create an empty replacement directory over an existing tablespace path or manually manipulate its internal files. Restore the correct storage and follow a documented recovery procedure.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '17. Troubleshooting Tablespace Capacity Problems',
                'body', 'When a tablespace filesystem approaches capacity, identify the largest relations and growth patterns. Check whether temporary files, indexes, tables or unrelated filesystem consumers are responsible. Avoid deleting database files manually. Plan controlled cleanup, object relocation or filesystem expansion after validating dependencies and recovery requirements.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Practical Tablespace Administration Exercise',
                'body', 'In a non-production PostgreSQL environment, create a dedicated tablespace, create a test table and index in it, inspect their storage locations, move a test relation and verify the result. Record filesystem capacity before and after the exercise. Do not perform the exercise on production data without an approved change plan.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '19. DBA Interview Questions and Production Readiness',
                'body', 'Be prepared to explain the difference between pg_default and user-created tablespaces, how tablespace privileges work, how to relocate a large table, why filesystem monitoring is necessary, how physical backups handle multiple tablespaces and what can happen when a tablespace mount is unavailable. A production DBA should also explain the validation and rollback plan before storage relocation.'
            )

        ) AS content
),
inserted AS (
    INSERT INTO public.lessons (
        module_id,
        title,
        slug,
        summary,
        content,
        estimated_minutes,
        difficulty,
        sort_order,
        is_published
    )
    SELECT
        tm.module_id,
        ld.title,
        ld.slug,
        ld.summary,
        ld.content,
        ld.estimated_minutes,
        ld.difficulty,
        COALESCE(
            (
                SELECT MAX(existing.sort_order) + 1
                FROM public.lessons existing
                WHERE existing.module_id = tm.module_id
            ),
            1
        ),
        true
    FROM target_module tm
    CROSS JOIN lesson_data ld
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = ld.slug
    )
    RETURNING id, slug
)
SELECT
    lp.code AS learning_path,
    lm.title AS module,
    l.title AS lesson,
    l.slug,
    l.difficulty,
    l.estimated_minutes,
    l.is_published,
    jsonb_array_length(l.content) AS content_sections
FROM public.lessons l
JOIN public.learning_modules lm ON lm.id = l.module_id
JOIN public.learning_paths lp ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-tablespace-management-storage-relocation';

-- Part 3I - Chunk 8
-- PostgreSQL Collation, Locale and ICU Maintenance

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Maintenance, Upgrades and Patching'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Collation, Locale and ICU Maintenance'::text AS title,
        'postgresql-collation-locale-icu-maintenance'::text AS slug,
        'Understand PostgreSQL locale configuration, libc and ICU collations, collation version changes, index implications, version refresh procedures and production maintenance.'::text AS summary,
        65::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Understanding Locale in PostgreSQL',
                'body', 'Locale settings influence language-sensitive behavior such as sorting, character classification and formatting. PostgreSQL databases can use locale settings established at database creation. These settings can affect query results and index ordering, so locale changes require careful planning.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. LC_COLLATE and LC_CTYPE',
                'body', 'LC_COLLATE controls string sorting and comparison behavior. LC_CTYPE controls character classification, including which characters are considered letters or digits. These settings can influence application behavior and must be considered when migrating databases between operating systems or locale providers.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '3. Inspect Database Locale Settings',
                'body', 'Inspect the locale settings recorded for databases using pg_database.',
                'commands', jsonb_build_array(
                    'SELECT datname, datcollate, datctype FROM pg_database ORDER BY datname;',
                    'SHOW lc_collate;',
                    'SHOW lc_ctype;',
                    'SHOW server_encoding;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '4. What Is a Collation?',
                'body', 'A collation defines how text values are compared and sorted. PostgreSQL supports collations supplied by operating system libraries and ICU where available. Different collations can produce different ordering results for the same text values.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '5. libc and ICU Collation Providers',
                'body', 'The libc provider relies on operating system locale libraries. The ICU provider uses the International Components for Unicode library. ICU offers additional language-sensitive customization. Availability and supported options depend on the PostgreSQL build and environment.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '6. Inspect Available Collations',
                'body', 'Review available collations and their providers in the current database.',
                'commands', jsonb_build_array(
                    'SELECT collname, collprovider, collisdeterministic, collversion FROM pg_collation ORDER BY collname LIMIT 100;',
                    'SELECT DISTINCT collprovider FROM pg_collation ORDER BY collprovider;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '7. Deterministic and Nondeterministic Collations',
                'body', 'Deterministic collations distinguish strings based on their underlying byte representation when collation comparison considers them equal. Nondeterministic collations can treat different strings as equivalent, for example in certain case-insensitive or accent-insensitive comparisons. Review PostgreSQL version support and application requirements before using nondeterministic collations.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '8. Creating an ICU Collation',
                'body', 'When PostgreSQL is built with ICU support, an administrator can create a collation using ICU locale identifiers. Verify the provider and options supported by the installed PostgreSQL version.',
                'commands', jsonb_build_array(
                    'CREATE COLLATION app_english (provider = icu, locale = ''en-US'');',
                    'SELECT collname, collprovider, collversion FROM pg_collation WHERE collname = ''app_english'';'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '9. Why Collation Versions Matter',
                'body', 'Operating system updates and ICU library upgrades can change collation behavior. An index built using an older collation version may no longer reflect the current sorting rules. PostgreSQL records collation version information so administrators can detect possible mismatches.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '10. Detecting Collation Version Mismatches',
                'body', 'Inspect recorded and actual collation versions. The exact availability of version functions and catalog columns depends on the PostgreSQL version.',
                'commands', jsonb_build_array(
                    'SELECT collname, collversion, pg_collation_actual_version(oid) AS actual_version FROM pg_collation WHERE collversion IS DISTINCT FROM pg_collation_actual_version(oid);',
                    'SELECT datname, datcollversion FROM pg_database ORDER BY datname;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '11. Impact on Indexes',
                'body', 'Indexes that depend on collation-sensitive ordering may become inconsistent with the current collation rules after a library upgrade. This can affect ordering and comparison operations. Affected indexes should be identified and rebuilt according to a tested maintenance plan before refreshing the recorded collation version.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '12. Rebuilding Affected Indexes',
                'body', 'After identifying affected indexes, plan a rebuild. REINDEX CONCURRENTLY can reduce blocking for supported index types, but it requires additional disk space and has operational limitations. Test the exact operation and dependencies first.',
                'commands', jsonb_build_array(
                    'REINDEX INDEX CONCURRENTLY public.customer_name_idx;',
                    'SELECT schemaname, tablename, indexname FROM pg_indexes WHERE indexname = ''customer_name_idx'';'
                )
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '13. Refreshing Collation Version Metadata',
                'body', 'After rebuilding all affected objects and validating application behavior, refresh the recorded collation version. Refreshing metadata alone does not rebuild indexes and must not be treated as a substitute for index maintenance.',
                'commands', jsonb_build_array(
                    'ALTER COLLATION app_english REFRESH VERSION;',
                    'ALTER DATABASE application_db REFRESH COLLATION VERSION;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '14. Collation Maintenance During PostgreSQL Upgrades',
                'body', 'Major PostgreSQL upgrades may coincide with operating system or ICU changes. Compare old and new environments, inspect collation version differences and identify affected indexes. Include collation validation in the upgrade checklist and application regression testing.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '15. Troubleshooting Collation Mismatch Warnings',
                'body', 'A collation version mismatch warning indicates that the recorded version differs from the version currently provided by the operating system or ICU. Identify the affected collation and dependent objects. Do not immediately refresh the version. First determine whether affected indexes or other dependent objects require rebuilding.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '16. Troubleshooting Different Sort Orders',
                'body', 'If text sorts differently between environments, compare collation provider, locale identifier, operating system library version, ICU version and database encoding. Reproduce the issue with representative multilingual data and validate application expectations before making changes.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '17. Practical Collation Investigation',
                'body', 'In a test database, inspect existing collations, create an ICU collation if supported, compare text ordering under different collations and inspect recorded versus actual versions. Document any differences and prepare an index maintenance plan. Do not refresh production collation metadata during this exercise.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Production Collation Maintenance Plan',
                'body', 'Prepare a maintenance plan covering pre-change backups, library version discovery, affected collation identification, dependent index inventory, disk capacity, index rebuild sequencing, application validation, metadata refresh and post-change monitoring.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '19. DBA Interview Questions and Best Practices',
                'body', 'Explain the difference between LC_COLLATE and LC_CTYPE, libc and ICU providers, deterministic and nondeterministic collations, why collation version mismatches occur, why indexes may need rebuilding and why refreshing version metadata must happen after appropriate remediation. Discuss how you would handle collation changes during a production operating system or PostgreSQL upgrade.'
            )

        ) AS content
),
inserted AS (
    INSERT INTO public.lessons (
        module_id,
        title,
        slug,
        summary,
        content,
        estimated_minutes,
        difficulty,
        sort_order,
        is_published
    )
    SELECT
        tm.module_id,
        ld.title,
        ld.slug,
        ld.summary,
        ld.content,
        ld.estimated_minutes,
        ld.difficulty,
        COALESCE(
            (
                SELECT MAX(existing.sort_order) + 1
                FROM public.lessons existing
                WHERE existing.module_id = tm.module_id
            ),
            1
        ),
        true
    FROM target_module tm
    CROSS JOIN lesson_data ld
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = ld.slug
    )
    RETURNING id, slug
)
SELECT
    lp.code AS learning_path,
    lm.title AS module,
    l.title AS lesson,
    l.slug,
    l.difficulty,
    l.estimated_minutes,
    l.is_published,
    jsonb_array_length(l.content) AS content_sections
FROM public.lessons l
JOIN public.learning_modules lm ON lm.id = l.module_id
JOIN public.learning_paths lp ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-collation-locale-icu-maintenance';

-- Part 3I - Chunk 9
-- PostgreSQL Maintenance Windows, Change Management and Production Runbooks

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Maintenance, Upgrades and Patching'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Maintenance Windows, Change Management and Production Runbooks'::text AS title,
        'postgresql-maintenance-windows-change-management-runbooks'::text AS slug,
        'Learn to plan production database maintenance windows, manage changes, assess risks, prepare rollback strategies, coordinate stakeholders and execute repeatable DBA runbooks.'::text AS summary,
        70::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. What Is a Database Maintenance Window?',
                'body', 'A maintenance window is an approved period reserved for planned database activities that may affect performance, availability or application behavior. Typical activities include PostgreSQL upgrades, operating system patching, configuration changes, index maintenance, storage relocation and infrastructure maintenance. The window should account for business activity, application dependencies and recovery requirements.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Classifying Database Changes',
                'body', 'Classify changes according to business impact, affected applications, number of databases, expected downtime, operational risk and rollback complexity. Routine low-risk maintenance can follow an approved standard procedure. High-risk changes such as major upgrades, storage relocation and replication architecture changes require detailed assessment and formal approval.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '3. Change Management Lifecycle',
                'body', 'A production database change should follow a controlled lifecycle: request submission, technical assessment, risk classification, impact analysis, approval, scheduling, implementation, validation, closure and documentation. Maintain traceability between the approved change and the actual commands executed.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '4. Business Impact and Stakeholder Identification',
                'body', 'Identify application owners, business teams, infrastructure teams, security teams, monitoring teams and support contacts. Understand customer-facing impact, dependent services, batch processing, reporting workloads and integration points. Confirm who can approve downtime and who must validate application functionality after the change.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '5. Pre-Maintenance Database Health Checks',
                'body', 'Capture the current database condition before maintenance. These read-only queries help establish a baseline for connections, active sessions, database size and recovery configuration.',
                'commands', jsonb_build_array(
                    'SELECT now() AS check_time, version();',
                    'SELECT datname, numbackends, xact_commit, xact_rollback, deadlocks FROM pg_stat_database ORDER BY datname;',
                    'SELECT pid, usename, application_name, state, wait_event_type, wait_event FROM pg_stat_activity WHERE datid = (SELECT oid FROM pg_database WHERE datname = current_database());',
                    'SELECT pg_size_pretty(pg_database_size(current_database())) AS database_size;',
                    'SELECT pg_is_in_recovery() AS is_standby;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '6. Backup and Recovery Readiness',
                'body', 'Before a high-risk change, confirm that backups are successful, recent and recoverable. Review WAL archiving, backup retention, restore procedures and available recovery infrastructure. A backup is not sufficient evidence of recoverability unless restoration has been tested. Define the recovery point and recovery time expectations before implementation.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '7. RPO and RTO Considerations',
                'body', 'Recovery Point Objective describes the acceptable amount of data loss measured in time. Recovery Time Objective describes the acceptable time to restore service. A maintenance plan should consider both values when choosing backup methods, failover options, implementation sequencing and rollback procedures.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '8. Risk Assessment and Implementation Planning',
                'body', 'Assess possible failure scenarios including unexpected downtime, insufficient disk space, long-running transactions, lock contention, replication lag, failed upgrades, configuration mistakes and application incompatibility. Define preventive controls, detection methods, responsible owners and recovery actions for each significant risk.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '9. Maintenance Window Duration and Scheduling',
                'body', 'Estimate execution time using realistic test results rather than assumptions. Include preparation, implementation, validation and contingency time. Consider peak traffic, business calendars, reporting schedules, backup windows and other infrastructure changes. Do not schedule multiple high-risk changes simultaneously unless dependencies and recovery options have been assessed.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '10. Change Approval and Communication',
                'body', 'A change request should contain the business justification, scope, affected systems, implementation steps, estimated impact, outage expectations, risks, validation plan and rollback criteria. Communicate the approved schedule to relevant stakeholders and define escalation contacts before the maintenance window begins.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '11. Pre-Change Configuration Capture',
                'body', 'Capture important configuration values and PostgreSQL runtime information for comparison after maintenance.',
                'commands', jsonb_build_array(
                    'SHOW server_version;',
                    'SHOW max_connections;',
                    'SHOW shared_buffers;',
                    'SHOW work_mem;',
                    'SHOW maintenance_work_mem;',
                    'SHOW archive_mode;',
                    'SHOW synchronous_commit;',
                    'SELECT name, setting, unit, source, pending_restart FROM pg_settings WHERE source <> ''default'' ORDER BY name;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '12. Execution Runbook Design',
                'body', 'A runbook should contain prerequisites, exact implementation steps, expected outputs, decision points, escalation instructions, rollback conditions and post-change validation. Each step should identify its owner and expected duration. Avoid ambiguous instructions such as perform necessary checks. Provide specific commands and acceptance criteria.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '13. Production Execution and Change Control',
                'body', 'Execute only the approved scope. Verify the target environment and database before running commands. Record actual start and finish times, command results, deviations and unexpected observations. Pause and escalate when actual conditions differ materially from the approved plan. Do not introduce unrelated changes during the maintenance window.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '14. Rollback Strategy and Decision Criteria',
                'body', 'Define rollback triggers before implementation begins. Examples include failed health checks, unacceptable application errors, unexpected replication behavior or exceeding the approved outage duration. Some database changes cannot be reversed simply by running an opposite SQL command. A major upgrade may require restoring a compatible backup or switching to a prepared recovery environment. Confirm rollback feasibility in advance.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '15. Post-Maintenance Validation',
                'body', 'After maintenance, confirm that the database is available, applications can connect, expected objects exist and replication and recovery systems are healthy.',
                'commands', jsonb_build_array(
                    'SELECT now(), version();',
                    'SELECT datname, numbackends, xact_commit, xact_rollback, deadlocks FROM pg_stat_database ORDER BY datname;',
                    'SELECT pid, usename, application_name, state, wait_event_type, wait_event FROM pg_stat_activity WHERE state = ''active'';',
                    'SELECT pg_is_in_recovery();',
                    'SELECT archived_count, failed_count, last_archived_wal, last_archived_time FROM pg_stat_archiver;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '16. Application and Business Validation',
                'body', 'Database-level health does not prove that the complete application is working. Ask application owners to validate authentication, critical transactions, read and write operations, scheduled jobs, reports and integrations. Confirm business acceptance before declaring the maintenance activity complete.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '17. Monitoring During and After Maintenance',
                'body', 'Monitor CPU, memory, storage, I/O latency, active sessions, locks, query latency, database errors, replication lag and backup status. Compare measurements against the pre-maintenance baseline. Continue enhanced monitoring after the maintenance window when the change has significant operational risk.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '18. Handling a Failed Maintenance Activity',
                'body', 'If an operation fails, stop further changes, preserve logs and identify the current database state. Determine whether the operation is partially complete, whether transactions remain active and whether the application is affected. Follow the approved recovery or rollback procedure. Communicate the incident and avoid improvising destructive recovery actions.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '19. Change Evidence and Audit Documentation',
                'body', 'Maintain the approved change request, execution logs, screenshots or monitoring evidence, backup references, validation results, approvals, deviations and closure notes. Record the actual PostgreSQL version, configuration differences and any follow-up actions. Documentation improves auditability and makes future maintenance more predictable.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '20. Practical Maintenance Window Simulation',
                'body', 'Prepare a simulated maintenance change for a PostgreSQL test environment. Document business impact, prechecks, backup verification, implementation steps, estimated duration, rollback criteria and post-change validation. Execute a harmless configuration inspection and compare the actual results with the runbook. Record lessons learned.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '21. Production DBA Interview and Scenario Questions',
                'body', 'Explain how you would plan a PostgreSQL major version upgrade, handle an unexpected outage during maintenance, establish rollback criteria, validate backups, coordinate application teams and confirm service recovery. Discuss how you would handle a change that exceeds its approved window and how you would demonstrate that the database is production-ready after maintenance.'
            )

        ) AS content
),
inserted AS (
    INSERT INTO public.lessons (
        module_id,
        title,
        slug,
        summary,
        content,
        estimated_minutes,
        difficulty,
        sort_order,
        is_published
    )
    SELECT
        tm.module_id,
        ld.title,
        ld.slug,
        ld.summary,
        ld.content,
        ld.estimated_minutes,
        ld.difficulty,
        COALESCE(
            (
                SELECT MAX(existing.sort_order) + 1
                FROM public.lessons existing
                WHERE existing.module_id = tm.module_id
            ),
            1
        ),
        true
    FROM target_module tm
    CROSS JOIN lesson_data ld
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = ld.slug
    )
    RETURNING id, slug
)
SELECT
    lp.code AS learning_path,
    lm.title AS module,
    l.title AS lesson,
    l.slug,
    l.difficulty,
    l.estimated_minutes,
    l.is_published,
    jsonb_array_length(l.content) AS content_sections
FROM public.lessons l
JOIN public.learning_modules lm ON lm.id = l.module_id
JOIN public.learning_paths lp ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-maintenance-windows-change-management-runbooks';

