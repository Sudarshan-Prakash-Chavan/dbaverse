
-- DBAverse
-- Part 3H: PostgreSQL Monitoring and Daily DBA Operations
-- Chunk 1: PostgreSQL Daily Health Checks and DBA Monitoring

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Monitoring and Daily DBA Operations'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Role of Daily PostgreSQL DBA Monitoring',
            'body', 'Daily DBA monitoring verifies that PostgreSQL databases are available, performing within acceptable limits and protected against operational failures. A DBA should monitor database availability, active connections, long-running transactions, locks, storage, replication, backups, WAL archiving and error logs. Monitoring should identify abnormal trends before they become production incidents.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Build a Daily DBA Health Checklist',
            'body', 'A practical daily checklist includes checking database connectivity, server uptime, database size, connection utilization, transaction activity, blocked sessions, replication health, backup completion, WAL archiving, disk space, CPU and memory indicators, PostgreSQL logs and application connectivity. Record important findings and compare them with historical baselines.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Verify PostgreSQL Server Availability',
            'body', 'Confirm that PostgreSQL is responding and identify the server version.',
            'commands', 'SELECT version();\nSELECT current_timestamp;\nSELECT pg_postmaster_start_time();\nSELECT pg_is_in_recovery();',
            'explanation', 'version() identifies the PostgreSQL build. pg_postmaster_start_time() provides the server start timestamp. pg_is_in_recovery() indicates whether the connected server is in recovery. These queries verify database-level responsiveness, not the health of every application dependency.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Monitor Database Availability and Sizes',
            'body', 'Review available databases and their current sizes.',
            'commands', 'SELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size FROM pg_database WHERE datistemplate = false ORDER BY pg_database_size(datname) DESC;',
            'explanation', 'This query helps identify the largest databases and observe growth over time. Database size alone does not reveal free disk space, table bloat or the size of external WAL archives. Compare the result with storage monitoring from the operating system or cloud provider.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Monitor Active Connections',
            'body', 'Review current sessions and connection utilization.',
            'commands', 'SELECT state, count(*) AS sessions FROM pg_stat_activity GROUP BY state ORDER BY sessions DESC;\nSHOW max_connections;\nSELECT count(*) AS total_connections FROM pg_stat_activity;',
            'explanation', 'Compare active session counts with max_connections. Include reserved connection capacity and application pool behavior when evaluating utilization. A large number of idle sessions may indicate connection pool configuration issues.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '6. Identify Long-Running Queries',
            'body', 'Find queries that have been running for a significant period.',
            'commands', 'SELECT pid, usename, application_name, state, now() - query_start AS query_duration, wait_event_type, wait_event, left(query, 200) AS query_text FROM pg_stat_activity WHERE state <> ''idle'' AND query_start IS NOT NULL ORDER BY query_start;',
            'explanation', 'Investigate unexpectedly long-running queries, their wait events, transaction age and application origin. A long query is not automatically problematic; reporting jobs and maintenance operations may legitimately take time.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Check Idle-in-Transaction Sessions',
            'body', 'Identify sessions that have started transactions but are not currently executing queries.',
            'commands', 'SELECT pid, usename, application_name, now() - xact_start AS transaction_duration, state, wait_event_type, wait_event, left(query, 200) AS last_query FROM pg_stat_activity WHERE state = ''idle in transaction'' ORDER BY xact_start;',
            'explanation', 'Idle-in-transaction sessions can retain locks and prevent cleanup of obsolete row versions. Investigate application transaction handling and transaction age. Avoid terminating sessions without understanding the business impact.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Monitor Blocking and Lock Waits',
            'body', 'Identify sessions waiting for other PostgreSQL sessions.',
            'commands', 'SELECT pid, usename, application_name, wait_event_type, wait_event, pg_blocking_pids(pid) AS blocking_pids, left(query, 200) AS query_text FROM pg_stat_activity WHERE cardinality(pg_blocking_pids(pid)) > 0;',
            'explanation', 'Blocking sessions can cause application delays and transaction pile-ups. Identify the blocking transaction, its age and the responsible application. A safe resolution may involve allowing the transaction to finish or coordinating with the application owner.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Monitor Table Activity',
            'body', 'Review table scan and modification statistics.',
            'commands', 'SELECT schemaname, relname, seq_scan, seq_tup_read, idx_scan, idx_tup_fetch, n_tup_ins, n_tup_upd, n_tup_del, n_live_tup, n_dead_tup FROM pg_stat_user_tables ORDER BY seq_tup_read DESC LIMIT 20;',
            'explanation', 'These statistics help identify heavily scanned tables and dead tuple trends. A high sequential scan count is not automatically a problem; sequential scans can be efficient for small tables or queries returning many rows. Interpret the figures with query plans and workload context.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Check Vacuum and Analyze Activity',
            'body', 'Inspect maintenance statistics for user tables.',
            'commands', 'SELECT schemaname, relname, last_vacuum, last_autovacuum, last_analyze, last_autoanalyze, vacuum_count, autovacuum_count FROM pg_stat_user_tables ORDER BY last_autovacuum NULLS FIRST;',
            'explanation', 'Review whether frequently modified tables receive regular maintenance. Autovacuum statistics help identify tables that may require investigation. Do not disable autovacuum simply because a table has a high dead tuple estimate.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '11. Review WAL Generation and Archiving',
            'body', 'Inspect WAL archiver statistics.',
            'commands', 'SELECT archived_count, last_archived_wal, last_archived_time, failed_count, last_failed_wal, last_failed_time FROM pg_stat_archiver;',
            'explanation', 'Monitor archive failures and the freshness of the last archived WAL segment. On systems without WAL archiving enabled, the view may not provide meaningful archive activity. Compare with the configured backup strategy.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. Monitor Replication Health',
            'body', 'For environments using streaming replication, monitor standby connection state, synchronization mode, WAL positions and replay lag. A disconnected standby or increasing lag can reduce recovery readiness. The importance of each metric depends on whether the standby is used for HA, read scaling or disaster recovery.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '13. Check Replication Status',
            'body', 'On the primary server, inspect connected replication clients.',
            'commands', 'SELECT application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication;',
            'explanation', 'This view is useful on a primary with connected standbys. Empty results may be expected on a standalone server. Lag values can be NULL and should be interpreted alongside workload and WAL positions.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '14. Monitor Disk Space and Database Growth',
            'body', 'Database size monitoring must be combined with filesystem or cloud-volume monitoring. Check the PostgreSQL data directory, WAL directory, tablespaces, backup destinations and archive storage. Disk exhaustion can prevent transactions, checkpoints and WAL generation from completing successfully. Establish warning and critical thresholds based on growth patterns and operational headroom.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. PostgreSQL Logs and Error Monitoring',
            'body', 'Review PostgreSQL logs for connection failures, authentication errors, deadlocks, checkpoints, recovery events, replication errors, disk problems and unexpected restarts. Depending on the installation, logs may be collected through PostgreSQL logging_collector, journald, operating system log files or a managed cloud logging service. Centralized logs improve incident investigation and correlation with application events.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '16. Daily PostgreSQL DBA Health Check Exercise',
            'body', 'Perform a read-only health assessment against a PostgreSQL test environment. Record the database version, uptime, database sizes, connection counts, long-running queries, idle-in-transaction sessions, blocked sessions, table activity, vacuum statistics, WAL archiver status and replication status where applicable.',
            'tasks', '1. Verify that the database responds.\n2. Record PostgreSQL version and uptime.\n3. Identify the largest databases.\n4. Calculate connection utilization.\n5. Find long-running queries.\n6. Identify idle-in-transaction sessions.\n7. Check for blocked sessions.\n8. Review autovacuum activity.\n9. Check WAL archive status.\n10. Review standby status if replication is configured.\n11. Check disk capacity using approved infrastructure monitoring.\n12. Prepare a short daily DBA health report.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '17. PostgreSQL Daily Monitoring Interview Questions',
            'body', '1. What should a PostgreSQL DBA check every day?\n2. How do you monitor database connections?\n3. How do you identify long-running transactions?\n4. What is an idle-in-transaction session?\n5. How do you identify blocking sessions?\n6. How do you monitor autovacuum activity?\n7. How do you check WAL archiving status?\n8. How do you monitor replication lag?\n9. Why should database size and filesystem space be monitored separately?\n10. Which PostgreSQL views help with daily health monitoring?\n11. How do you identify abnormal database growth?\n12. Why should monitoring results be compared with historical baselines?'
        )

    ) AS content
)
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
    'PostgreSQL Daily Health Checks and DBA Monitoring',
    'postgresql-daily-health-checks-dba-monitoring',
    'Learn daily PostgreSQL DBA monitoring covering database availability, connections, transactions, blocking sessions, table activity, vacuum, WAL, replication, storage and logs.',
    lc.content,
    50,
    'beginner',
    10,
    true
FROM target_module tm
CROSS JOIN lesson_content lc
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-daily-health-checks-dba-monitoring'
);

-- Verify the lesson.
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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-daily-health-checks-dba-monitoring';


-- DBAverse
-- Part 3H: PostgreSQL Monitoring and Daily DBA Operations
-- Chunk 2: PostgreSQL Logs, Logging Configuration and Log Analysis

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Monitoring and Daily DBA Operations'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Importance of PostgreSQL Logs',
            'body', 'PostgreSQL logs provide evidence of database activity, errors, warnings, connection problems, authentication failures, deadlocks, checkpoints, recovery events and performance issues. A production DBA uses logs to investigate incidents, identify recurring problems, understand workload behavior and verify whether corrective actions worked.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. PostgreSQL Logging Architecture',
            'body', 'PostgreSQL can write server messages to stderr, CSV logs or JSON logs depending on version and configuration. With logging_collector enabled, PostgreSQL can capture stderr output into managed log files. Operating-system services and managed database platforms may collect logs through their own logging systems. The actual location and retention depend on the deployment.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Inspect Logging Configuration',
            'body', 'Review the main logging parameters.',
            'commands', 'SHOW logging_collector;\nSHOW log_destination;\nSHOW log_directory;\nSHOW log_filename;\nSHOW log_rotation_age;\nSHOW log_rotation_size;',
            'explanation', 'These parameters identify logging destinations and file rotation behavior. log_directory may be a relative path under the data directory or an absolute path. Some settings require a server restart, while others can be reloaded. Always inspect pg_settings.context before changing a parameter.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Inspect Logging Parameters and Restart Requirements',
            'body', 'Use pg_settings to understand the current logging configuration.',
            'commands', 'SELECT name, setting, unit, context, source, pending_restart FROM pg_settings WHERE name LIKE ''log_%'' OR name IN (''logging_collector'', ''log_destination'') ORDER BY name;',
            'explanation', 'The context column describes when a setting can be changed. pending_restart indicates whether a configuration change is waiting for a restart. Do not restart a production server solely to change a parameter without reviewing impact and change approval.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Configure Log Line Information',
            'body', 'The log_line_prefix parameter controls the metadata included at the beginning of each log line. Useful information includes timestamp, database name, user name, process ID, client address, session ID and transaction ID. Consistent prefixes make it easier to correlate application errors with PostgreSQL backend activity.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '6. Review Log Line Prefix',
            'body', 'Inspect the current log line prefix.',
            'commands', 'SHOW log_line_prefix;\nSELECT name, setting, context FROM pg_settings WHERE name = ''log_line_prefix'';',
            'explanation', 'A commonly used prefix includes timestamp, process ID, user, database, client and application name. The exact prefix should be chosen according to operational and security requirements. Avoid exposing sensitive information through excessive logging.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. Logging Errors and Warnings',
            'body', 'log_min_messages controls the minimum severity of messages sent to the server log. Common severities include DEBUG, INFO, NOTICE, WARNING, ERROR, LOG, FATAL and PANIC. Production environments commonly retain errors and important operational messages. Excessive debug logging can increase storage consumption and expose sensitive operational details.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Inspect Error Logging Settings',
            'body', 'Review the configured severity thresholds.',
            'commands', 'SHOW log_min_messages;\nSHOW log_min_error_statement;\nSHOW log_error_verbosity;\nSHOW log_statement;',
            'explanation', 'log_min_error_statement determines which failed SQL statements are logged. log_error_verbosity controls the detail included in error messages. log_statement can generate substantial log volume, so avoid enabling broad statement logging in production without assessing performance, privacy and storage implications.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Logging Slow Queries',
            'body', 'The log_min_duration_statement parameter controls logging of statements that exceed a specified execution duration. It is useful for identifying slow queries and recurring application performance issues. Setting it too low can create excessive log volume. Use a threshold based on workload and performance objectives.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Inspect Slow Query Logging',
            'body', 'Review the current slow-query logging threshold.',
            'commands', 'SHOW log_min_duration_statement;\nSHOW log_duration;\nSHOW log_statement_stats;',
            'explanation', 'log_min_duration_statement is expressed in milliseconds. A value of -1 disables duration-based statement logging. log_duration logs statement durations, while log_statement_stats provides cumulative statement statistics. Use appropriate thresholds and monitor the resulting log volume.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Log Checkpoints and Database Activity',
            'body', 'Checkpoint logging helps a DBA understand checkpoint frequency and duration. Frequent checkpoints can be associated with checkpoint_timeout, max_wal_size, WAL generation and workload patterns. Log analysis should correlate checkpoint activity with disk I/O, latency, WAL generation and application performance.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Inspect Checkpoint Configuration',
            'body', 'Review checkpoint-related parameters.',
            'commands', 'SHOW checkpoint_timeout;\nSHOW max_wal_size;\nSHOW min_wal_size;\nSHOW checkpoint_completion_target;\nSHOW log_checkpoints;',
            'explanation', 'These settings influence checkpoint scheduling, WAL capacity and checkpoint logging. Do not tune them in isolation. Examine workload patterns, storage throughput, checkpoint statistics and PostgreSQL version-specific defaults before changing production configuration.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '13. Authentication and Connection Failures in Logs',
            'symptoms', 'Applications report connection failures or users report authentication errors.',
            'checks', 'Inspect PostgreSQL logs for authentication failures, rejected connections, database name mismatches, missing roles, connection limits and pg_hba.conf rejection messages. Correlate timestamps with application logs and client addresses.',
            'resolution', 'Correct the identified credentials, role privileges, database target or authentication rule through an approved change. Verify the client connection after the correction.',
            'prevention', 'Monitor authentication failure patterns, review access rules and maintain a documented connection configuration.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '14. Deadlock Detection Through Logs',
            'symptoms', 'Transactions fail with deadlock detected errors.',
            'checks', 'Inspect the deadlock log entry, process IDs, transaction details and participating SQL statements. Correlate with application transaction sequences and lock monitoring.',
            'resolution', 'Review transaction ordering and application concurrency. Make transactions acquire shared resources in a consistent order where possible. Use appropriate retry handling for deadlock victims.',
            'prevention', 'Monitor recurring deadlocks, reduce transaction duration and test concurrent application workloads.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '15. PostgreSQL Logs Consume Excessive Disk Space',
            'symptoms', 'Log directories grow rapidly and disk utilization increases.',
            'checks', 'Review log volume, rotation age, rotation size, retention policies, slow query thresholds and statement logging settings. Check whether a repeated error is generating large volumes of messages.',
            'resolution', 'Apply an approved log retention and rotation policy, correct the source of repeated errors and adjust overly verbose logging after reviewing diagnostic requirements.',
            'prevention', 'Monitor log directory growth and forward required logs to a centralized logging platform with defined retention.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. Centralized Log Monitoring and Security',
            'body', 'Production PostgreSQL logs may be collected by systems such as journald, cloud logging services, SIEM platforms or centralized log management solutions. Centralization supports searching, alerting, retention and incident correlation. Restrict access to logs because they can contain usernames, client addresses, SQL text and other sensitive operational information. Apply encryption, access control and retention requirements.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '17. Production Log Analysis Exercise',
            'body', 'Use PostgreSQL logs from a test environment or an approved sample log dataset. Investigate connection failures, a slow query, a deadlock and a checkpoint event. Record the event timestamp, process ID, user, database, application and severity. Correlate log messages with pg_stat_activity and application monitoring where possible.',
            'tasks', '1. Identify the configured log destination.\n2. Inspect log rotation settings.\n3. Review log_line_prefix.\n4. Find an authentication failure.\n5. Identify a slow SQL statement.\n6. Investigate a deadlock event.\n7. Review checkpoint messages.\n8. Estimate log storage growth.\n9. Identify sensitive information in logs.\n10. Prepare a short incident analysis report.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '18. PostgreSQL Logging Interview Questions',
            'body', '1. What is the purpose of logging_collector?\n2. What does log_destination control?\n3. What is log_line_prefix?\n4. How do you configure slow query logging?\n5. How do you investigate deadlocks through logs?\n6. What is the difference between log_min_messages and log_min_error_statement?\n7. Why can statement logging create performance and storage problems?\n8. How do you monitor checkpoint activity?\n9. How do you investigate repeated authentication failures?\n10. Why is centralized log management important?\n11. How do you prevent log files from filling the disk?\n12. Which logging settings may require a PostgreSQL restart?'
        )

    ) AS content
)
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
    'PostgreSQL Logs, Logging Configuration and Log Analysis',
    'postgresql-logs-logging-configuration-log-analysis',
    'Learn PostgreSQL logging architecture, configuration, log rotation, slow query logging, checkpoint analysis, deadlock investigation, authentication troubleshooting and centralized log monitoring.',
    lc.content,
    55,
    'intermediate',
    20,
    true
FROM target_module tm
CROSS JOIN lesson_content lc
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-logs-logging-configuration-log-analysis'
);

-- Verify the lesson.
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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-logs-logging-configuration-log-analysis';


-- DBAverse
-- Part 3H: PostgreSQL Monitoring and Daily DBA Operations
-- Chunk 3: Checkpoints, Background Writer and WAL Monitoring

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Monitoring and Daily DBA Operations'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. PostgreSQL Background Processes',
            'body', 'PostgreSQL uses multiple background processes to manage database operations. Important processes include the background writer, checkpointer, WAL writer, autovacuum launcher, autovacuum workers and background workers. These processes help maintain data durability, manage dirty buffers, write WAL records and perform routine maintenance.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Shared Buffers and Dirty Pages',
            'body', 'PostgreSQL uses shared_buffers as its shared memory area for caching database pages. When a transaction modifies a page, the page becomes dirty in shared memory. Dirty pages must eventually be written to storage. WAL is written ahead of the corresponding data-page changes to preserve crash recovery guarantees.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '3. What Is a Checkpoint?',
            'body', 'A checkpoint is a recovery coordination event during which PostgreSQL ensures that modified data pages up to a particular point are safely written to durable storage. Checkpoints limit how far crash recovery may need to replay WAL. They also create storage I/O activity, so checkpoint frequency and duration influence database performance.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '4. Checkpoint Scheduling',
            'body', 'Checkpoints may be triggered by checkpoint_timeout or WAL volume reaching the configured max_wal_size threshold. PostgreSQL attempts to spread checkpoint writes over time using checkpoint_completion_target. Actual checkpoint behavior also depends on workload, storage performance, PostgreSQL version and configuration.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Inspect Checkpoint Parameters',
            'body', 'Review checkpoint and WAL-related configuration.',
            'commands', 'SHOW checkpoint_timeout;\nSHOW max_wal_size;\nSHOW min_wal_size;\nSHOW checkpoint_completion_target;\nSHOW shared_buffers;\nSHOW wal_buffers;',
            'explanation', 'These settings influence memory use, WAL capacity and checkpoint scheduling. Do not change them based on a single metric. Establish a workload baseline and evaluate storage capacity, checkpoint statistics and PostgreSQL version-specific defaults.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Checkpoint Performance and Impact',
            'body', 'Frequent checkpoints can increase storage write activity and create performance fluctuations. Checkpoint write and sync time, checkpoint frequency and WAL generation should be evaluated together. A high checkpoint count alone does not prove a performance problem. Compare checkpoint behavior against transaction volume, I/O latency and application response times.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Inspect Checkpoint Statistics',
            'body', 'On supported PostgreSQL versions, review the cumulative checkpoint statistics view.',
            'commands', 'SELECT * FROM pg_stat_checkpointer;',
            'explanation', 'The pg_stat_checkpointer view is available in newer PostgreSQL releases, including PostgreSQL 17 and later. Older versions expose checkpoint statistics through pg_stat_bgwriter. Always check your PostgreSQL version and the relevant documentation before using version-specific monitoring queries.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Inspect Background Writer Statistics',
            'body', 'Review background writer statistics.',
            'commands', 'SELECT * FROM pg_stat_bgwriter;',
            'explanation', 'This view provides background writer and, depending on PostgreSQL version, checkpoint-related statistics. In PostgreSQL 17 and later, checkpoint statistics are separated into pg_stat_checkpointer. Interpret the fields according to your installed major version.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Background Writer Responsibilities',
            'body', 'The background writer writes dirty shared buffer pages in the background to reduce the number of dirty pages that must be written during other operations. It helps smooth write activity but does not replace checkpoints. Its behavior depends on background writer configuration and workload.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Inspect Background Writer Configuration',
            'body', 'Review background writer parameters.',
            'commands', 'SHOW bgwriter_delay;\nSHOW bgwriter_lru_maxpages;\nSHOW bgwriter_lru_multiplier;\nSHOW bgwriter_flush_after;',
            'explanation', 'These settings influence the frequency and amount of background writer activity. Changing them without observing actual buffer demand and storage performance can make the workload worse. Parameter availability and defaults may differ by PostgreSQL version.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. WAL Writer and Write-Ahead Logging',
            'body', 'The WAL writer helps flush WAL buffers to durable storage. PostgreSQL records changes in WAL before corresponding data pages are written. This ordering allows PostgreSQL to replay committed changes during crash recovery. WAL generation increases with write workload, index changes, maintenance and other database activity.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Monitor WAL Generation',
            'body', 'Inspect current WAL positions and cumulative WAL statistics.',
            'commands', 'SELECT pg_current_wal_lsn();\nSELECT * FROM pg_stat_wal;',
            'explanation', 'pg_current_wal_lsn() returns the current WAL location on a primary. pg_stat_wal provides cumulative WAL generation and write statistics on supported PostgreSQL versions. Compare snapshots over time to understand WAL generation rates. Statistics may reset, so maintain monitoring history externally.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. WAL Growth and Storage Planning',
            'body', 'High WAL generation may be caused by heavy write workloads, bulk data loading, index creation, replication activity and maintenance. Replication slots and archive delays can retain WAL and increase storage consumption. Monitor WAL directory growth and retained WAL, especially when replication or archiving is unhealthy.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '14. Inspect Replication Slot WAL Retention',
            'body', 'Review replication slots and retained WAL estimates.',
            'commands', 'SELECT slot_name, slot_type, active, restart_lsn, confirmed_flush_lsn, wal_status, safe_wal_size FROM pg_replication_slots;',
            'explanation', 'Some columns depend on PostgreSQL version. A slot can retain WAL needed by a disconnected consumer. Monitor inactive slots and their storage impact. Do not drop a slot without confirming its purpose and the consequences for the replication consumer.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '15. Frequent Checkpoints and Write Latency',
            'symptoms', 'Write latency increases during periods of heavy database activity and checkpoint events occur frequently.',
            'checks', 'Review checkpoint statistics, WAL generation, max_wal_size, checkpoint_timeout, storage latency, dirty buffer activity and workload patterns.',
            'resolution', 'Identify whether checkpoints are being triggered frequently by WAL volume or time. Evaluate storage throughput and configuration changes using workload testing. Avoid arbitrary increases to WAL limits without considering recovery time and disk capacity.',
            'prevention', 'Monitor checkpoint frequency, duration, WAL growth and storage latency. Establish performance baselines.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '16. WAL Directory Growth and Disk Pressure',
            'symptoms', 'The PostgreSQL WAL directory grows rapidly and available disk capacity declines.',
            'checks', 'Inspect replication slots, archive failures, standby connectivity, WAL generation rate and filesystem usage. Determine whether an inactive consumer or archive backlog is preventing WAL recycling.',
            'resolution', 'Restore the affected archive or replication consumer using the approved recovery process. Address storage pressure using documented procedures. Do not manually delete files from pg_wal.',
            'prevention', 'Alert on retained WAL, inactive replication slots, archive failures and available disk capacity.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '17. Checkpoint and WAL Monitoring Exercise',
            'body', 'Perform a monitoring exercise in a PostgreSQL test environment. Capture checkpoint statistics, background writer statistics, WAL statistics and replication slot information. Repeat the observations after a controlled workload and compare the results.',
            'tasks', '1. Record PostgreSQL major version.\n2. Inspect checkpoint configuration.\n3. Capture checkpoint statistics.\n4. Review background writer statistics.\n5. Capture pg_stat_wal output.\n6. Record current WAL position.\n7. Inspect replication slots.\n8. Identify possible WAL retention risks.\n9. Compare metrics after a test workload.\n10. Prepare a short monitoring report.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '18. Checkpoint and WAL Interview Questions',
            'body', '1. What is a PostgreSQL checkpoint?\n2. Why does PostgreSQL need WAL?\n3. What is the role of the background writer?\n4. What is the role of the WAL writer?\n5. What triggers a checkpoint?\n6. What is checkpoint_completion_target?\n7. How do you monitor checkpoint statistics?\n8. What changed in checkpoint statistics views in PostgreSQL 17?\n9. What causes WAL directory growth?\n10. How can replication slots retain WAL?\n11. Why should pg_wal files never be manually deleted?\n12. How do you investigate frequent checkpoints and write latency?'
        )

    ) AS content
)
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
    'PostgreSQL Checkpoints, Background Writer and WAL Monitoring',
    'postgresql-checkpoints-background-writer-wal-monitoring',
    'Understand PostgreSQL checkpoints, shared buffers, background writer, WAL writer, checkpoint statistics, WAL generation, replication slot retention and production write-performance troubleshooting.',
    lc.content,
    60,
    'intermediate',
    30,
    true
FROM target_module tm
CROSS JOIN lesson_content lc
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-checkpoints-background-writer-wal-monitoring'
);

-- Verify the lesson.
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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-checkpoints-background-writer-wal-monitoring';

-- Part 3H — Chunk 4
-- PostgreSQL Storage, CPU, Memory and I/O Monitoring

WITH target_module AS (
    SELECT
        lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
        ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Monitoring and Daily DBA Operations'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Understanding PostgreSQL Resource Monitoring',
            'body', 'A PostgreSQL DBA must monitor CPU, memory, storage capacity and disk I/O together. Database performance is influenced by the interaction between PostgreSQL processes, shared memory, operating-system resources and storage devices. A high CPU value does not automatically mean PostgreSQL is responsible. Always correlate database activity with operating-system metrics.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Understanding CPU Utilization',
            'body', 'CPU utilization indicates how much processor capacity is being consumed. PostgreSQL can consume CPU through query execution, sorting, hashing, vacuum, index creation, parallel workers and background processes. Investigate sustained high CPU together with active queries, execution plans, wait events and operating-system process information.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Identify Active PostgreSQL Queries',
            'body', 'Use pg_stat_activity to identify active sessions and their current queries. Review query duration, state, wait events and application name. Avoid displaying sensitive query text to unauthorized users.',
            'command', 'SELECT pid, usename, application_name, state, wait_event_type, wait_event, now() - query_start AS query_duration, left(query, 200) AS query_sample FROM pg_stat_activity WHERE state = ''active'' AND pid <> pg_backend_pid() ORDER BY query_start;'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '4. Operating-System CPU Monitoring',
            'body', 'Database-level statistics should be correlated with operating-system CPU metrics. On Linux, tools such as top, uptime, mpstat and vmstat help identify CPU saturation, load average, context switching and CPU wait. Command availability depends on the operating-system distribution and installed packages. In managed cloud databases, use the provider monitoring service instead of assuming shell access.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Monitor CPU and System Load on Linux',
            'body', 'These commands are examples for Linux servers. They are not PostgreSQL SQL commands. Compare the observations over time rather than treating a single sample as a diagnosis.',
            'command', 'uptime\n top\n vmstat 1 5\n mpstat -P ALL 1 5',
            'expected_result', 'Review load average, user CPU, system CPU, idle CPU, I/O wait and run queue. A sustained high run queue with low idle CPU may indicate CPU pressure.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. PostgreSQL Memory Architecture',
            'body', 'PostgreSQL memory includes shared memory and memory allocated by individual server processes. Important settings include shared_buffers, work_mem, maintenance_work_mem and effective_cache_size. work_mem is not a fixed total allocation for the entire database: multiple operations and sessions can each consume memory. Excessive settings can cause operating-system memory pressure.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Inspect Important Memory Settings',
            'body', 'Review the current memory-related configuration. effective_cache_size is a planner estimate and does not allocate memory itself.',
            'command', 'SELECT name, setting, unit, source, pending_restart FROM pg_settings WHERE name IN (''shared_buffers'', ''work_mem'', ''maintenance_work_mem'', ''effective_cache_size'', ''temp_buffers'', ''max_connections'') ORDER BY name;',
            'expected_result', 'The result shows current values, units, configuration sources and whether a restart is pending.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Understanding Shared Buffers and Cache',
            'body', 'shared_buffers is PostgreSQL shared memory used to cache database pages. PostgreSQL also benefits from the operating-system filesystem cache. A cache hit does not necessarily mean that a page was read from physical storage during that query. Monitor cache statistics alongside physical I/O and workload patterns.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Review Database Buffer Cache Statistics',
            'body', 'Use pg_stat_database to inspect block reads and buffer hits for each database. These counters are cumulative since statistics reset and should be interpreted as trends.',
            'command', 'SELECT datname, blks_read, blks_hit, temp_files, temp_bytes, stats_reset, round(100.0 * blks_hit / NULLIF(blks_hit + blks_read, 0), 2) AS buffer_hit_ratio_percent FROM pg_stat_database WHERE datname IS NOT NULL ORDER BY blks_read DESC;',
            'expected_result', 'Review physical block reads, buffer hits and temporary file usage. A high hit ratio alone does not prove that a workload is healthy.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. Understanding Disk I/O and I/O Wait',
            'body', 'Disk I/O includes reading database pages, writing dirty buffers, writing WAL, checkpoint activity, temporary files and maintenance operations. High I/O wait may indicate storage latency or saturation, but it must be correlated with query behavior, storage metrics and PostgreSQL wait events.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. PostgreSQL pg_stat_io',
            'body', 'pg_stat_io provides I/O statistics grouped by backend type, object and context. It was introduced in PostgreSQL 16. It helps DBAs understand read, write, extend, hit and related I/O activity. Available columns and meanings can vary between PostgreSQL versions, so check the documentation for the installed version.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Inspect pg_stat_io',
            'body', 'Run this query on PostgreSQL 16 or later. On older releases, the view does not exist. Inspect the returned counters and compare snapshots over time.',
            'command', 'SELECT backend_type, object, context, reads, read_time, writes, write_time, extends, hits, evictions, reuses, fsyncs, fsync_time FROM pg_stat_io ORDER BY backend_type, object, context;',
            'expected_result', 'The view reports I/O activity by backend type, object and context. Timing columns are meaningful when track_io_timing is enabled.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '13. Check I/O Timing Configuration',
            'body', 'track_io_timing controls collection of I/O timing information. Enabling timing collection can have overhead depending on the platform and workload. Evaluate the impact before enabling it broadly in production.',
            'command', 'SHOW track_io_timing;\n SELECT name, setting, unit, context, pending_restart FROM pg_settings WHERE name = ''track_io_timing'';',
            'expected_result', 'The output indicates whether I/O timing collection is enabled and how the parameter can be changed.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '14. Temporary Files and Memory Pressure',
            'body', 'Large sorts, hashes and other operations can spill to temporary files when available memory is insufficient for the operation. Monitor temp_files and temp_bytes in pg_stat_database. Investigate query plans and work_mem usage before changing memory settings. Raising work_mem globally can increase memory consumption across concurrent sessions.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '15. Identify Temporary File Activity',
            'body', 'Review temporary file counters by database. Compare snapshots to identify new activity rather than relying only on lifetime totals.',
            'command', 'SELECT datname, temp_files, pg_size_pretty(temp_bytes) AS temporary_data_written, stats_reset FROM pg_stat_database WHERE datname IS NOT NULL ORDER BY temp_bytes DESC;',
            'expected_result', 'Databases with high temporary data volume can be investigated for expensive sorts, hashes and query plan problems.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. Using pg_buffercache for Detailed Buffer Analysis',
            'body', 'The optional pg_buffercache extension provides detailed information about pages currently held in PostgreSQL shared buffers. It is useful for specialized investigations but is not required for routine monitoring. Extension availability and permissions depend on the PostgreSQL installation or managed service. Review its documentation and security implications before installing it.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '17. Troubleshooting High CPU, Memory and I/O',
            'body', 'High CPU: identify expensive active queries, inspect execution plans and review parallel execution. High memory pressure: inspect connection count, work_mem, maintenance operations and operating-system memory. High disk I/O: review query patterns, cache behavior, temporary files, checkpoints and storage latency. High I/O wait: correlate PostgreSQL wait events with operating-system or cloud storage metrics. Do not increase memory settings or terminate sessions without understanding the workload and impact.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '18. Practical DBA Resource Monitoring Exercise',
            'body', 'On a non-production PostgreSQL environment, record CPU utilization, load average, available memory, disk utilization and storage latency. Run the pg_stat_activity and pg_stat_database queries in this lesson. If PostgreSQL 16 or later is available, inspect pg_stat_io. Take two or more snapshots separated by a known interval and compare counter changes. Document the workload, observations, likely bottleneck and next diagnostic step. Do not reset production statistics or change memory settings as part of this exercise.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '19. DBA Interview Questions',
            'body', '1. What is the difference between shared_buffers and effective_cache_size? 2. Why can increasing work_mem cause memory pressure? 3. How do you identify CPU-intensive PostgreSQL queries? 4. What does pg_stat_io provide? 5. In which PostgreSQL version was pg_stat_io introduced? 6. What can cause temporary file growth? 7. Why should database metrics be correlated with operating-system metrics? 8. Does a high buffer hit ratio guarantee good performance? Explain.'
        )

    ) AS content
),
inserted_lesson AS (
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
        'PostgreSQL Storage, CPU, Memory and I/O Monitoring',
        'postgresql-storage-cpu-memory-io-monitoring',
        'Learn to monitor PostgreSQL CPU, memory, storage and I/O activity using database statistics, pg_stat_io, operating-system metrics and practical DBA troubleshooting techniques.',
        lc.content,
        60,
        'intermediate',
        40,
        true
    FROM target_module tm
    CROSS JOIN lesson_content lc
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = 'postgresql-storage-cpu-memory-io-monitoring'
    )
    RETURNING id
)
SELECT
    'Inserted lesson successfully' AS result,
    id AS lesson_id
FROM inserted_lesson

UNION ALL

SELECT
    'Lesson already existed; no duplicate inserted' AS result,
    existing.id AS lesson_id
FROM public.lessons existing
WHERE existing.slug = 'postgresql-storage-cpu-memory-io-monitoring'
  AND NOT EXISTS (SELECT 1 FROM inserted_lesson);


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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-storage-cpu-memory-io-monitoring';

-- Part 3H — Chunk 5
-- PostgreSQL Replication and Backup Monitoring

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
        ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Monitoring and Daily DBA Operations'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Why Replication and Backup Monitoring Matter',
            'body', 'Replication and backups are essential for PostgreSQL availability and recoverability. A replica may exist but still be behind the primary. A backup job may report success while the resulting backup is unusable. DBAs must monitor replication health, WAL retention, backup completion, backup integrity and recovery readiness.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Understand PostgreSQL Replication Roles',
            'body', 'In physical streaming replication, the primary generates WAL and standby servers receive and replay it. The primary accepts writes while a physical standby normally serves as a read-only recovery server. Logical replication uses publications and subscriptions and has different monitoring requirements. Always identify the replication architecture before interpreting metrics.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Check Whether the Server Is Primary or Standby',
            'body', 'Use pg_is_in_recovery() to identify whether the connected server is currently in recovery mode.',
            'command', 'SELECT pg_is_in_recovery() AS is_standby;',
            'expected_result', 'false generally indicates a primary server; true indicates a server in recovery, such as a physical standby.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Monitor Replication Connections on the Primary',
            'body', 'On the primary, pg_stat_replication shows connected standby servers and their replication states. A missing expected standby can indicate a network, authentication, configuration or standby availability problem.',
            'command', 'SELECT pid, application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication ORDER BY application_name;',
            'expected_result', 'Review each expected standby, connection state, synchronization mode and WAL progress. Lag fields may be NULL when no recent transaction activity is available.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Understand WAL Replication Stages',
            'body', 'WAL passes through several stages. The primary sends WAL to the standby, the standby writes received WAL, flushes it to durable storage and replays it. sent_lsn, write_lsn, flush_lsn and replay_lsn help identify where progress is occurring or falling behind. A difference between these positions can help isolate transport, storage or replay delays.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '6. Calculate Standby WAL Position Differences',
            'body', 'On the primary, compare the current WAL position with each connected standby position. These byte differences provide an approximate amount of WAL not yet received, written, flushed or replayed.',
            'command', 'SELECT application_name, pg_wal_lsn_diff(pg_current_wal_lsn(), sent_lsn) AS bytes_not_sent, pg_wal_lsn_diff(pg_current_wal_lsn(), write_lsn) AS bytes_not_written, pg_wal_lsn_diff(pg_current_wal_lsn(), flush_lsn) AS bytes_not_flushed, pg_wal_lsn_diff(pg_current_wal_lsn(), replay_lsn) AS bytes_not_replayed FROM pg_stat_replication ORDER BY application_name;',
            'expected_result', 'The result shows approximate WAL byte differences. Interpret these values with workload activity, standby state and the frequency of monitoring snapshots.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Monitor Replication from the Standby',
            'body', 'On a physical standby, pg_stat_wal_receiver shows information about the WAL receiver process. A missing row may indicate that the receiver is not currently connected or the server is not using streaming replication.',
            'command', 'SELECT status, receive_start_lsn, written_lsn, flushed_lsn, received_tli, last_msg_send_time, last_msg_receipt_time, latest_end_lsn, latest_end_time, slot_name FROM pg_stat_wal_receiver;',
            'expected_result', 'Review receiver status, message timestamps and received WAL positions. Investigate stale message timestamps or a missing receiver when streaming replication is expected.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Measure Replay Delay Carefully',
            'body', 'On a standby, pg_last_xact_replay_timestamp() returns the timestamp of the last transaction replayed. Comparing it with the current time can help identify replay delay during active workloads. However, on an idle primary this timestamp may be old even when replication is healthy. Use WAL position differences and workload context alongside timestamp-based estimates.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Inspect Standby Replay Progress',
            'body', 'Run this query on a physical standby. It reports the timestamp of the last replayed transaction and the elapsed time since that transaction was replayed.',
            'command', 'SELECT pg_is_in_recovery() AS is_standby, pg_last_xact_replay_timestamp() AS last_replayed_transaction, CASE WHEN pg_last_xact_replay_timestamp() IS NOT NULL THEN now() - pg_last_xact_replay_timestamp() END AS time_since_last_replay;',
            'expected_result', 'Interpret the elapsed time together with primary activity and WAL position monitoring. An old timestamp alone does not prove replication failure.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. Monitor Replication Slots and WAL Retention',
            'body', 'Replication slots retain WAL needed by consumers. An inactive or stalled slot can cause WAL to accumulate and consume storage. Monitor restart_lsn, confirmed_flush_lsn where applicable, active state, wal_status and safe_wal_size when supported by the installed PostgreSQL version. Never drop a slot simply because it is inactive without confirming its purpose and recovery impact.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '11. Inspect Replication Slot Health',
            'body', 'Review replication slots on the primary. Some columns vary by PostgreSQL version. Check the installed version documentation before building version-specific monitoring queries.',
            'command', 'SELECT slot_name, slot_type, active, restart_lsn, confirmed_flush_lsn, wal_status, safe_wal_size FROM pg_replication_slots ORDER BY slot_name;',
            'expected_result', 'Identify inactive slots and review retained WAL risk. confirmed_flush_lsn is relevant to logical slots; some fields may be NULL depending on slot type and PostgreSQL version.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. Monitor WAL Archiving',
            'body', 'WAL archiving copies completed WAL segments to an archive destination. It is important for backup-based recovery and point-in-time recovery. Monitor archive success, failures, last archived WAL and last failed archive information. A growing archive failure count can indicate storage, permissions, network or archive-command problems.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '13. Check WAL Archiver Statistics',
            'body', 'Use pg_stat_archiver to review archive activity on a server configured for WAL archiving.',
            'command', 'SELECT archived_count, last_archived_wal, last_archived_time, failed_count, last_failed_wal, last_failed_time, stats_reset FROM pg_stat_archiver;',
            'expected_result', 'Review archived_count and failed_count trends, most recent archive timestamps and the last failed WAL file. A server without archiving configured may show no meaningful archive activity.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '14. Monitor Backup Job Completion',
            'body', 'Backup monitoring must confirm that scheduled jobs started, completed successfully and produced expected backup artifacts. Track backup type, start time, completion time, destination, size, retention and job status. A database statistics view cannot provide a complete inventory of external backup tools or object storage jobs. Integrate backup-system reports and monitoring with the DBA operational process.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '15. Review Backup Metadata with pg_stat_archiver and pg_stat_database',
            'body', 'PostgreSQL does not maintain a universal built-in inventory of every successful pg_dump or physical backup. Use database statistics for supporting context, and use the backup tool or backup catalogue as the authoritative record of completed backups.',
            'command', 'SELECT datname, stats_reset FROM pg_stat_database WHERE datname IS NOT NULL ORDER BY datname;\n SELECT archived_count, last_archived_wal, last_archived_time, failed_count, last_failed_wal, last_failed_time FROM pg_stat_archiver;',
            'expected_result', 'These queries provide database statistics reset information and WAL archiver activity. They do not prove that a complete database backup exists or can be restored.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. Validate Physical Backup Integrity',
            'body', 'For physical backups created with pg_basebackup in supported backup formats, pg_verifybackup can validate backup manifest information and backup file checksums where available. Run validation against the completed backup directory using compatible PostgreSQL tools. A successful verification is valuable but does not replace an actual restore and recovery test.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '17. Verify a Physical Backup',
            'body', 'Run this example on the backup host after a physical backup has completed. Replace the directory with the actual backup location. Use a compatible pg_verifybackup version.',
            'command', 'pg_verifybackup /path/to/physical_backup',
            'expected_result', 'The tool checks the backup manifest and verifies backup contents where supported. Investigate any reported missing files, checksum failures or manifest mismatches.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '18. Troubleshoot Replication and Backup Failures',
            'body', 'Replication disconnected: inspect network connectivity, authentication, primary logs, standby logs and receiver status. Replication lag: compare WAL positions, inspect standby replay activity and check storage or query load. WAL directory growth: inspect replication slots and archive failures; do not manually delete files from pg_wal. Backup failure: inspect backup job logs, destination capacity, permissions and connectivity. Backup verification failure: preserve the failed artifact and investigate before relying on it for recovery.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '19. Define Operational Alerts and Recovery Objectives',
            'body', 'Create alerts for missing expected replicas, sustained replication lag, inactive required slots, archive failures, backup job failures, missing backups, low destination capacity and expired retention. Thresholds should reflect business RPO, RTO, workload, storage and recovery design rather than arbitrary universal values. Test alerts and escalation paths periodically.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '20. Practical Replication and Backup Monitoring Exercise',
            'body', 'In a non-production environment with a primary and standby, capture pg_stat_replication on the primary and pg_stat_wal_receiver on the standby. Compare WAL positions across multiple snapshots. Inspect replication slots and pg_stat_archiver. Review the backup system job history and validate a completed physical backup with pg_verifybackup when applicable. Record the last successful backup, recovery point, backup destination, validation result and outstanding risks. Do not interrupt production replication or remove WAL files for this exercise.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '21. DBA Interview Questions',
            'body', '1. What is the difference between sent_lsn, write_lsn, flush_lsn and replay_lsn? 2. How do you identify replication lag? 3. Why can pg_last_xact_replay_timestamp() be misleading on an idle system? 4. What is the purpose of a replication slot? 5. How can an inactive replication slot affect disk capacity? 6. What does pg_stat_archiver monitor? 7. Does a successful backup job guarantee recoverability? 8. What does pg_verifybackup validate? 9. How do RPO and RTO influence backup monitoring? 10. Why are restore tests necessary?'
        )

    ) AS content
),
inserted_lesson AS (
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
        'PostgreSQL Replication and Backup Monitoring',
        'postgresql-replication-backup-monitoring',
        'Learn to monitor PostgreSQL physical replication, standby replay progress, replication slots, WAL archiving, backup completion, backup verification and operational recovery alerts.',
        lc.content,
        65,
        'advanced',
        50,
        true
    FROM target_module tm
    CROSS JOIN lesson_content lc
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = 'postgresql-replication-backup-monitoring'
    )
    RETURNING id
)
SELECT
    'Inserted lesson successfully' AS result,
    id AS lesson_id
FROM inserted_lesson

UNION ALL

SELECT
    'Lesson already existed; no duplicate inserted' AS result,
    existing.id AS lesson_id
FROM public.lessons existing
WHERE existing.slug = 'postgresql-replication-backup-monitoring'
  AND NOT EXISTS (SELECT 1 FROM inserted_lesson);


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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-replication-backup-monitoring';

-- Part 3H — Chunk 6
-- PostgreSQL Daily, Weekly and Monthly DBA Maintenance Checklist

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
        ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Monitoring and Daily DBA Operations'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Building a Structured DBA Maintenance Routine',
            'body', 'PostgreSQL maintenance should follow a documented daily, weekly and monthly schedule. Daily activities focus on availability, alerts, backups, replication and immediate risks. Weekly activities examine trends, database growth, query performance and maintenance effectiveness. Monthly activities include capacity planning, security reviews, patch planning and recovery exercises. Adapt the schedule to workload criticality, service-level agreements and operational requirements.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Daily Database Availability Checks',
            'body', 'Confirm that the PostgreSQL service is reachable and applications can establish connections. Check primary and standby roles, expected database availability, connection failures and recent service restarts. A successful connection to the server does not necessarily prove that every application workflow is healthy. Include application-level health checks where possible.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Daily Database and Connection Summary',
            'body', 'Review database sizes and current connection usage. Compare the number of connections with max_connections and the expected application connection pool size.',
            'command', 'SELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size FROM pg_database WHERE datallowconn ORDER BY pg_database_size(datname) DESC;\n\nSELECT count(*) AS total_connections, count(*) FILTER (WHERE state = ''active'') AS active_connections, count(*) FILTER (WHERE state = ''idle'') AS idle_connections, count(*) FILTER (WHERE state = ''idle in transaction'') AS idle_in_transaction FROM pg_stat_activity;\n\nSHOW max_connections;',
            'expected_result', 'Identify unexpectedly large databases, connection growth and idle-in-transaction sessions. Compare connection usage against historical baselines.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '4. Daily Long-Running Query and Blocking Checks',
            'body', 'Review long-running queries, sessions waiting on locks and idle-in-transaction sessions. Investigate unexpected query durations and blocking chains. Do not automatically terminate sessions based only on age. Identify the application, transaction owner and business impact before taking action.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Daily Query and Blocking Review',
            'body', 'Use pg_stat_activity and pg_blocking_pids() to identify blocked sessions and their blockers.',
            'command', 'SELECT pid, usename, application_name, state, wait_event_type, wait_event, now() - query_start AS duration, pg_blocking_pids(pid) AS blocking_pids, left(query, 150) AS query_sample FROM pg_stat_activity WHERE pid <> pg_backend_pid() AND (state = ''active'' OR cardinality(pg_blocking_pids(pid)) > 0 OR state = ''idle in transaction'') ORDER BY query_start NULLS LAST;',
            'expected_result', 'Review active sessions, blocking process IDs, wait events and transaction states. Investigate unexpected blocking and long-running transactions.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Daily Backup and WAL Archive Verification',
            'body', 'Confirm that scheduled backups completed successfully and that the expected backup artifacts exist in the configured destination. Review backup job duration, size, retention and failure logs. Check WAL archive failures and the latest successful archive. Do not treat a successful archive count or backup job status as proof that recovery will work.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Daily WAL Archive Health Check',
            'body', 'Review PostgreSQL archiver statistics. Compare the latest archive timestamps and failure counters with the expected backup and archiving schedule.',
            'command', 'SELECT archived_count, last_archived_wal, last_archived_time, failed_count, last_failed_wal, last_failed_time, stats_reset FROM pg_stat_archiver;',
            'expected_result', 'Investigate recent failures, unexpected gaps and archive activity that does not match the configured workload. Confirm backup-system status separately.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Daily Replication and High Availability Checks',
            'body', 'Confirm that all expected standbys are connected and that replication is progressing. Review replication states, synchronization modes, WAL positions, receiver status and slot activity. Check whether the standby is receiving and replaying WAL. Investigate lag against the business RPO and workload conditions.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Daily Replication Slot and WAL Retention Review',
            'body', 'Inspect replication slots and identify inactive slots that may retain WAL. Review slot purpose and consumer status before any corrective action.',
            'command', 'SELECT slot_name, slot_type, active, restart_lsn, confirmed_flush_lsn, wal_status, safe_wal_size FROM pg_replication_slots ORDER BY active, slot_name;',
            'expected_result', 'Identify inactive slots and potential WAL retention risks. Column availability can vary by PostgreSQL version.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. Daily Storage and Disk Capacity Checks',
            'body', 'Review free disk space, filesystem utilization, database growth, WAL directory growth, log directory growth and backup destination capacity. In managed cloud services, inspect the provider storage metrics and configured storage limits. Investigate unexpected growth before a filesystem reaches capacity. Never manually delete PostgreSQL data files or WAL files.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '11. Database Size and Table Growth Review',
            'body', 'Use database and relation size functions to identify large tables and indexes. Compare results with previous snapshots to understand growth trends.',
            'command', 'SELECT schemaname, relname, pg_size_pretty(pg_total_relation_size(relid)) AS total_size, pg_size_pretty(pg_relation_size(relid)) AS table_size, pg_size_pretty(pg_indexes_size(relid)) AS index_size FROM pg_stat_user_tables ORDER BY pg_total_relation_size(relid) DESC LIMIT 20;',
            'expected_result', 'Identify the largest user tables and indexes. Store periodic snapshots externally or in an approved monitoring system to calculate growth over time.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. Weekly Vacuum and Analyze Review',
            'body', 'Review autovacuum activity, dead tuple estimates, last vacuum timestamps and analyze timestamps. Check whether tables are receiving adequate maintenance. High dead tuple estimates do not automatically prove that a table is bloated. Investigate table activity, vacuum progress, long-running transactions and autovacuum configuration before changing settings.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '13. Weekly Table Maintenance Review',
            'body', 'Review vacuum and analyze timestamps, live tuple estimates and dead tuple estimates for user tables.',
            'command', 'SELECT schemaname, relname, n_live_tup, n_dead_tup, last_vacuum, last_autovacuum, last_analyze, last_autoanalyze FROM pg_stat_user_tables ORDER BY n_dead_tup DESC NULLS LAST LIMIT 30;',
            'expected_result', 'Identify tables with substantial dead tuple estimates or missing recent maintenance activity. Consider table write volume and statistics reset time when interpreting the results.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '14. Weekly Query Performance Review',
            'body', 'Review frequently executed and expensive queries using pg_stat_statements when the extension is installed and configured. Compare total execution time, mean execution time, calls, rows and block activity. Identify performance regressions and validate important query plans. Query statistics are aggregated and should be correlated with application workload and monitoring history.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '15. Weekly Top Query Review',
            'body', 'This example requires pg_stat_statements to be installed and available. Query text and available columns depend on extension version and permissions.',
            'command', 'SELECT queryid, calls, round(total_exec_time::numeric, 2) AS total_exec_ms, round(mean_exec_time::numeric, 2) AS mean_exec_ms, rows, left(query, 200) AS query_sample FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 20;',
            'expected_result', 'Identify queries with high cumulative execution time. Review frequently called queries as well as queries with high average execution time.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. Weekly Security and Access Review',
            'body', 'Review login roles, role memberships, superuser privileges, connection permissions and unexpected authentication failures. Check whether unused accounts should be disabled according to approved access procedures. Validate pg_hba.conf changes and confirm that application roles follow least-privilege principles. Coordinate access changes with application owners before removing permissions.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '17. Review Login Roles and Privileges',
            'body', 'Inspect role attributes and role memberships. Treat the output as security-sensitive and restrict access to authorized administrators.',
            'command', 'SELECT rolname, rolsuper, rolinherit, rolcreaterole, rolcreatedb, rolcanlogin, rolreplication, rolvaliduntil FROM pg_roles ORDER BY rolname;\n\nSELECT member_role.rolname AS member, granted_role.rolname AS granted_role FROM pg_auth_members m JOIN pg_roles member_role ON member_role.oid = m.member JOIN pg_roles granted_role ON granted_role.oid = m.roleid ORDER BY member, granted_role;',
            'expected_result', 'Identify unexpected login roles, elevated privileges, replication privileges and role memberships for further review.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '18. Monthly Capacity and Performance Planning',
            'body', 'Review database growth, table and index growth, connection peaks, CPU utilization, memory pressure, storage latency, IOPS and WAL generation. Compare actual usage with historical baselines and projected workload growth. Forecast when storage or compute limits may be reached. Include application growth, retention requirements and backup storage in capacity estimates.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '19. Monthly Patch and Configuration Review',
            'body', 'Review the installed PostgreSQL major and minor version, operating-system updates, extension versions and security advisories. Plan upgrades using compatibility checks, testing, maintenance windows and rollback procedures. Review configuration changes, pending restarts and deviations from approved baselines. Do not apply production patches without an approved change plan.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '20. Monthly Disaster Recovery and Restore Testing',
            'body', 'Perform scheduled restore exercises in an isolated environment. Validate backup integrity, required WAL availability, recovery procedures, application connectivity and data consistency. Measure actual recovery time and recovery point against RTO and RPO targets. Document failures and update recovery runbooks.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '21. Monthly Documentation and Operational Review',
            'body', 'Maintain database inventory, ownership, architecture diagrams, backup policies, replication topology, maintenance windows, escalation contacts and recovery runbooks. Review incidents, recurring alerts, unresolved risks and capacity forecasts. Record significant changes and lessons learned so that operational knowledge is not limited to individual administrators.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '22. Common Maintenance Findings and Corrective Actions',
            'body', 'Missing backup: investigate job scheduling, credentials, destination availability and backup logs. Replication lag: inspect WAL transport, standby replay, network and storage performance. Growing WAL: investigate archiving failures and replication slots. Increasing dead tuples: inspect autovacuum activity and long-running transactions. Storage growth: identify large tables, indexes, logs, temporary files and retention requirements. Unexpected privileged accounts: validate ownership and access approval. Escalate issues that threaten availability, data protection or recovery objectives.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '23. Create a DBA Maintenance Calendar',
            'body', 'Create a maintenance calendar for a non-production or training environment. Include daily availability, connection, backup, replication, WAL and disk checks. Include weekly vacuum, analyze, query performance and security reviews. Include monthly capacity planning, patch planning, restore testing and documentation reviews. For every activity, define an owner, execution frequency, evidence to retain, expected result and escalation procedure.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '24. DBA Interview Questions',
            'body', '1. What checks should a PostgreSQL DBA perform daily? 2. Why should backup success be verified independently? 3. What is the difference between VACUUM and ANALYZE? 4. How do you identify tables requiring maintenance? 5. Why should replication slots be monitored? 6. What should be included in a monthly capacity review? 7. How do RPO and RTO influence restore testing? 8. Why should database security reviews be performed regularly? 9. How do you plan PostgreSQL patching? 10. What information should a DBA maintenance runbook contain?'
        )

    ) AS content
),
inserted_lesson AS (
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
        'PostgreSQL Daily, Weekly and Monthly DBA Maintenance Checklist',
        'postgresql-daily-weekly-monthly-dba-maintenance-checklist',
        'Learn how to plan and execute PostgreSQL daily health checks, weekly maintenance reviews, monthly capacity planning, security assessments, backup validation and disaster recovery exercises.',
        lc.content,
        65,
        'intermediate',
        60,
        true
    FROM target_module tm
    CROSS JOIN lesson_content lc
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = 'postgresql-daily-weekly-monthly-dba-maintenance-checklist'
    )
    RETURNING id
)
SELECT
    'Inserted lesson successfully' AS result,
    id AS lesson_id
FROM inserted_lesson

UNION ALL

SELECT
    'Lesson already existed; no duplicate inserted' AS result,
    existing.id AS lesson_id
FROM public.lessons existing
WHERE existing.slug = 'postgresql-daily-weekly-monthly-dba-maintenance-checklist'
  AND NOT EXISTS (SELECT 1 FROM inserted_lesson);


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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-daily-weekly-monthly-dba-maintenance-checklist';

-- Part 3H — Chunk 7
-- PostgreSQL Monitoring Dashboards, Alerting and Observability

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
        ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Monitoring and Daily DBA Operations'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Introduction to PostgreSQL Observability',
            'body', 'Observability helps DBAs understand database health, performance and failures using metrics, logs and traces. Metrics show numerical trends, logs provide event details and traces help follow requests across application components. Effective monitoring combines all three instead of depending on a single dashboard or alert.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Designing a DBA Monitoring Dashboard',
            'body', 'A useful PostgreSQL dashboard should provide an overall health summary followed by detailed views for connections, query performance, transactions, storage, CPU, memory, disk I/O, WAL, replication, backups and errors. Separate production overview dashboards from detailed troubleshooting dashboards. Display the database name, server role, environment and collection timestamp clearly.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '3. Essential PostgreSQL Metrics',
            'body', 'Important metrics include active and total connections, connection saturation, transaction rate, commits, rollbacks, cache activity, query latency, lock waits, deadlocks, temporary files, database size, WAL generation, checkpoint activity, replication lag, archive failures and autovacuum activity. Track both current values and historical trends.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Build a Database Activity Summary',
            'body', 'Use pg_stat_database to create a basic dashboard data source. The counters are cumulative since statistics reset, so monitoring systems should calculate interval differences carefully.',
            'command', 'SELECT datname, numbackends, xact_commit, xact_rollback, blks_read, blks_hit, tup_returned, tup_fetched, tup_inserted, tup_updated, tup_deleted, conflicts, deadlocks, temp_files, temp_bytes, stats_reset FROM pg_stat_database WHERE datname IS NOT NULL ORDER BY datname;',
            'expected_result', 'The output provides database-level activity counters. Use successive snapshots to calculate rates and identify changes.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Understanding Metrics, Counters and Gauges',
            'body', 'A gauge represents a value at a point in time, such as active connections or free storage. A counter generally increases over time, such as transaction commits or deadlocks. Monitoring systems calculate rates from counter changes over a time interval. Account for PostgreSQL restarts and statistics resets when interpreting counter differences.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Prometheus Monitoring Architecture',
            'body', 'Prometheus is a monitoring and time-series metrics platform. A PostgreSQL exporter can expose database statistics in a Prometheus-compatible format. Prometheus scrapes metrics at configured intervals, stores time-series data and evaluates alerting rules. Exporter permissions should follow least privilege, and monitoring endpoints must not be publicly exposed without appropriate security controls.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. PostgreSQL Exporter and Metrics Collection',
            'body', 'A PostgreSQL exporter collects selected PostgreSQL statistics and exposes them as metrics. Common deployments use a dedicated monitoring role with limited read access. Configure exporter connections, credentials, TLS and network access securely. Avoid putting passwords directly in scripts, dashboard URLs or publicly accessible configuration files.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Grafana Dashboard Design',
            'body', 'Grafana can visualize time-series data collected by Prometheus and other supported data sources. Useful panels include connection utilization, query activity, transaction rates, database size, WAL generation, replication lag, storage utilization and alert status. Use consistent units, meaningful time ranges and clear panel descriptions. Avoid dashboards containing hundreds of panels that obscure important operational signals.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Connection Monitoring and Alerting',
            'body', 'Monitor active connections, total connections, idle sessions, idle-in-transaction sessions and connection failures. Alert when connection utilization remains close to configured capacity or when connection growth is abnormal. Thresholds should account for reserved connections, application pools, maintenance jobs and expected peak traffic.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Calculate Connection Utilization',
            'body', 'This query provides a basic connection utilization percentage. Compare the result with your approved operational thresholds and max_connections setting.',
            'command', 'SELECT count(*) AS current_connections, current_setting(''max_connections'')::integer AS max_connections, round(100.0 * count(*) / NULLIF(current_setting(''max_connections'')::integer, 0), 2) AS connection_utilization_percent FROM pg_stat_activity;',
            'expected_result', 'The result shows current connection count and approximate utilization. It does not include every possible reserved or external connection constraint.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Query Latency and Performance Alerts',
            'body', 'Monitor query duration, transaction latency, slow-query frequency and workload changes. Use pg_stat_statements when available to identify expensive query patterns. Alert on sustained latency degradation rather than every individual slow query. Correlate query latency with CPU, memory, I/O, lock waits and application response times.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. Replication and Backup Alerting',
            'body', 'Monitor the availability of expected replicas, replication lag, replication slot retention, WAL archive failures and backup job outcomes. Backup monitoring should integrate with the backup platform because PostgreSQL does not provide a universal record of every external backup job. Alert when the age of the latest successful backup exceeds the recovery policy.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. Storage and Capacity Alerts',
            'body', 'Monitor database storage, filesystem utilization, WAL growth, log growth, temporary files and backup destination capacity. Alert before storage reaches a critical limit. Use both percentage thresholds and projected time to capacity where possible. Managed database platforms may expose storage limits and autoscaling status through provider-specific monitoring services.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '14. Log Monitoring and Error Detection',
            'body', 'Centralize PostgreSQL logs where practical. Monitor authentication failures, connection errors, deadlocks, checkpoint warnings, archive failures, crashes and repeated application errors. Structured logs make filtering and correlation easier. Protect log data because SQL statements and application messages may contain sensitive information.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Alert Severity and Escalation Design',
            'body', 'Use severity levels such as informational, warning, critical and emergency. A warning may indicate rising connection utilization, while a critical alert may indicate database unavailability or imminent storage exhaustion. Define ownership, notification channels, escalation contacts, response expectations and resolution evidence for each alert. Avoid treating every metric deviation as an incident.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. Avoiding Alert Fatigue',
            'body', 'Too many noisy alerts reduce the effectiveness of monitoring. Use sustained-duration conditions, sensible thresholds, alert grouping, deduplication and maintenance-window suppression. Separate symptoms from root causes and connect related alerts when possible. Review frequently ignored or repeatedly triggered alerts and improve their conditions.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '17. Cloud Monitoring Integration',
            'body', 'Managed PostgreSQL platforms can expose metrics through provider monitoring services. AWS environments may use CloudWatch, Azure deployments may use Azure Monitor and OCI deployments may use OCI Monitoring. Google Cloud deployments may use Cloud Monitoring. Available metrics and integrations vary by database service and deployment type. Combine provider metrics with PostgreSQL-level statistics for a complete view.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '18. Troubleshooting Monitoring Failures',
            'body', 'Missing metrics: check exporter availability, database connectivity, permissions and scrape configuration. Stale dashboard values: inspect collection timestamps, scrape failures and data-source health. False alerts: review threshold design, counter resets and missing labels. Missing database logs: inspect logging configuration and collection agents. Monitoring overhead: review collection frequency, expensive custom queries and exporter resource usage. Never resolve a monitoring failure by granting unrestricted database privileges without a security review.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '19. Practical DBA Dashboard and Alerting Exercise',
            'body', 'Design a PostgreSQL monitoring dashboard with panels for availability, connections, query activity, transactions, storage, WAL, replication and backup status. Define warning and critical conditions for connection utilization, storage growth, replication delay and backup age. For each alert, document the metric, threshold, evaluation duration, owner, response action and escalation path. Test alerts in a non-production environment and confirm that notifications reach the intended recipients.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '20. DBA Interview Questions',
            'body', '1. What is the difference between metrics, logs and traces? 2. What is Prometheus used for? 3. How does a PostgreSQL exporter work? 4. What is the purpose of Grafana? 5. What is the difference between a gauge and a counter? 6. Why should alerts use sustained-duration conditions? 7. How do you monitor replication and backup health? 8. What causes alert fatigue? 9. How do you secure monitoring credentials? 10. How would you design a production PostgreSQL monitoring dashboard?'
        )

    ) AS content
),
inserted_lesson AS (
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
        'PostgreSQL Monitoring Dashboards, Alerting and Observability',
        'postgresql-monitoring-dashboards-alerting-observability',
        'Learn to design PostgreSQL monitoring dashboards, collect metrics, configure alerting, integrate Prometheus and Grafana, monitor cloud database services and build reliable DBA observability practices.',
        lc.content,
        65,
        'advanced',
        70,
        true
    FROM target_module tm
    CROSS JOIN lesson_content lc
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = 'postgresql-monitoring-dashboards-alerting-observability'
    )
    RETURNING id
)
SELECT
    'Inserted lesson successfully' AS result,
    id AS lesson_id
FROM inserted_lesson

UNION ALL

SELECT
    'Lesson already existed; no duplicate inserted' AS result,
    existing.id AS lesson_id
FROM public.lessons existing
WHERE existing.slug = 'postgresql-monitoring-dashboards-alerting-observability'
  AND NOT EXISTS (SELECT 1 FROM inserted_lesson);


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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-monitoring-dashboards-alerting-observability';

-- Part 3H — Chunk 8 (Corrected)
-- PostgreSQL Production Incident Response and DBA Runbooks

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
        ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Monitoring and Daily DBA Operations'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Introduction to PostgreSQL Incident Management',
            'body', 'A production database incident is an unexpected event affecting availability, performance, security, data integrity or recoverability. A DBA must identify the impact, preserve evidence, coordinate response activities and restore service safely. Follow the organization incident-management process and avoid unapproved changes during an incident.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Classify and Prioritize Database Incidents',
            'body', 'Classify incidents according to business impact, affected applications, number of users, data risk and recovery urgency. Examples include complete database unavailability, severe performance degradation, replication failure, storage exhaustion, backup failure and suspected unauthorized access. Use the organization''s severity definitions and escalation policy rather than inventing severity levels during an incident.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '3. Initial Incident Triage',
            'body', 'Start by confirming the reported symptom and affected environment. Identify the database endpoint, database name, server role, application, approximate start time and recent changes. Determine whether the problem affects one application, one database or the entire database platform. Check monitoring alerts and recent deployment or infrastructure changes.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Collect Initial PostgreSQL Health Information',
            'body', 'When a database connection is available, collect basic environment and activity information. Record the timestamp and execute read-only diagnostic queries first.',
            'command', 'SELECT now() AS collection_time, version() AS postgres_version, current_database() AS database_name, current_user AS connected_user, pg_is_in_recovery() AS is_standby;

SELECT count(*) AS total_sessions,
       count(*) FILTER (WHERE state = ''active'') AS active_sessions,
       count(*) FILTER (WHERE wait_event_type = ''Lock'') AS lock_waiting_sessions
FROM pg_stat_activity;',
            'expected_result', 'The output identifies the connected server, database role and current session activity. If the database cannot be reached, continue with operating-system, service and infrastructure checks.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Preserve Evidence Before Making Changes',
            'body', 'Capture relevant PostgreSQL logs, operating-system logs, monitoring screenshots or exports, active queries, wait events, storage metrics and recent change records. Record timestamps and time zones. Avoid resetting statistics, deleting logs or restarting services before collecting evidence unless immediate recovery requires it. Follow security and data-handling policies when storing diagnostic output.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Database Connection Failure Runbook',
            'body', 'For connection failures, check DNS resolution, network routes, firewall rules, PostgreSQL service status, listener configuration, pg_hba.conf, authentication, TLS requirements and connection capacity. Determine whether the failure is limited to one application or affects all clients. Check PostgreSQL logs for authentication failures and connection rejections before changing access rules.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Diagnose Connection Capacity and Session State',
            'body', 'When connected, inspect connection counts and configured limits. Identify idle-in-transaction sessions and unusually high session counts.',
            'command', 'SHOW max_connections;

SELECT usename, application_name, state, count(*) AS session_count
FROM pg_stat_activity
GROUP BY usename, application_name, state
ORDER BY session_count DESC;',
            'expected_result', 'Identify applications or roles consuming large numbers of connections. Compare results with connection pool configuration and expected application workload.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Database Service Unavailable Runbook',
            'body', 'If PostgreSQL is unavailable, first determine whether the host, container, virtual machine or managed database service is reachable. Check service health, process status, recent shutdown or crash messages, storage capacity, infrastructure events and provider status. Do not repeatedly restart PostgreSQL without understanding the failure. Follow the approved recovery procedure and protect database files.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Check PostgreSQL Service Status on Linux',
            'body', 'On Linux systems using systemd, check the service status. Service names can differ between distributions and PostgreSQL installations. This command is for diagnosis, not for restarting the service.',
            'command', 'sudo systemctl status postgresql',
            'expected_result', 'Review service state, recent messages and process information. For installations using version-specific service names, use the service name configured by the operating system.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. High CPU and Query Degradation Runbook',
            'body', 'For high CPU or query latency, identify expensive active queries, execution-plan changes, concurrent workloads, parallel workers and maintenance activity. Review pg_stat_statements if installed. Compare current workload with historical baselines. Avoid terminating sessions or changing global query settings without identifying the business impact and obtaining appropriate approval.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '11. Identify Blocking Sessions During an Incident',
            'body', 'Use pg_blocking_pids() to identify sessions blocked by other PostgreSQL processes. Investigate the blocking transaction and application owner.',
            'command', 'SELECT blocked.pid AS blocked_pid,
       blocked.usename AS blocked_user,
       blocked.application_name AS blocked_application,
       now() - blocked.query_start AS blocked_duration,
       blocker.pid AS blocker_pid,
       blocker.usename AS blocker_user,
       blocker.application_name AS blocker_application,
       left(blocked.query, 150) AS blocked_query,
       left(blocker.query, 150) AS blocker_query
FROM pg_stat_activity blocked
CROSS JOIN LATERAL unnest(pg_blocking_pids(blocked.pid)) AS blocking_pid(pid)
JOIN pg_stat_activity blocker
    ON blocker.pid = blocking_pid.pid
ORDER BY blocked.query_start;',
            'expected_result', 'Identify blocked sessions and their blockers. Check transaction ownership, query purpose and application impact before taking action.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. Storage Exhaustion Runbook',
            'body', 'When storage is approaching capacity, identify the affected filesystem or managed database storage limit. Review database growth, WAL retention, replication slots, archive failures, logs, temporary files and backup artifacts. Escalate immediately when capacity threatens database availability. Never manually remove files from the PostgreSQL data directory or pg_wal.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '13. Identify Large PostgreSQL Relations',
            'body', 'When database connections are available, identify the largest user tables and indexes. This is a diagnostic query and does not remove or modify data.',
            'command', 'SELECT schemaname,
       relname,
       pg_size_pretty(pg_total_relation_size(relid)) AS total_relation_size,
       pg_size_pretty(pg_relation_size(relid)) AS table_size,
       pg_size_pretty(pg_indexes_size(relid)) AS index_size
FROM pg_stat_user_tables
ORDER BY pg_total_relation_size(relid) DESC
LIMIT 25;',
            'expected_result', 'Identify large relations for further investigation. Also inspect operating-system filesystem usage and WAL, logs and backup destinations because this query does not show all storage consumers.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '14. Replication Failure and Disaster Recovery Runbook',
            'body', 'When a standby disconnects or falls behind, inspect primary and standby logs, replication connection state, WAL receiver activity, replication slots and network connectivity. Determine whether required WAL is still available. Do not promote a standby or rebuild replication without confirming the topology, data-loss risk and approved failover procedure. Coordinate with application and infrastructure teams.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Backup Failure and Recovery Runbook',
            'body', 'When backups fail, identify the affected backup job, last successful recovery point, destination capacity, credentials, network access and tool logs. Determine whether required WAL archives are available. Escalate if recovery objectives are at risk. Validate the corrected backup process and perform a restore test according to the recovery policy.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. Security Incident Response',
            'body', 'For suspected unauthorized database access, preserve relevant logs and access records, identify affected roles and sessions, and notify the security incident-response team. Follow approved procedures for credential rotation, session termination, access restriction and evidence preservation. Avoid deleting accounts or logs before security responders have assessed the situation.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '17. Change Management and Incident Communication',
            'body', 'Maintain a timeline of symptoms, observations, actions, decisions and results. Communicate service impact, current status, mitigation steps, risks and next update time to the incident owner and stakeholders. Record approvals for emergency changes. Use a single coordinated incident channel where possible to reduce conflicting actions.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '18. Recovery Verification and Service Restoration',
            'body', 'After mitigation, verify database connectivity, expected primary or standby role, application functionality, transaction processing, replication health, backup status and monitoring visibility. Confirm that the original symptom has stopped and that no new data integrity or performance issue has been introduced. Obtain application-owner confirmation before declaring the incident resolved.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '19. Post-Incident Review and Preventive Actions',
            'body', 'After service restoration, document the timeline, business impact, technical cause, contributing conditions, detection gaps, response effectiveness and recovery outcome. Create preventive actions with owners and due dates. Improve monitoring, runbooks, capacity planning, testing and change controls. Focus on system improvement rather than individual blame.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '20. Practical Production Incident Simulation',
            'body', 'In a non-production environment, simulate a connection-capacity warning or a blocking-session scenario using controlled test sessions. Record the initial alert, affected environment, collection timestamp, diagnostic queries, evidence, impact assessment and proposed response. Verify that the issue is resolved and document preventive actions. Do not simulate destructive failures, disk exhaustion or failover on a production database.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '21. DBA Interview Questions',
            'body', '1. What are the first steps when a production PostgreSQL database becomes unavailable? 2. How do you investigate connection failures? 3. How do you identify blocking sessions? 4. What should you check when database storage is nearly full? 5. Why should evidence be collected before changing the system? 6. What checks are required after failover? 7. How do you respond to a failed backup? 8. What is the role of incident communication? 9. What should a post-incident review contain? 10. How do you prevent the same database incident from recurring?'
        )

    ) AS content
),
inserted_lesson AS (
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
        'PostgreSQL Production Incident Response and DBA Runbooks',
        'postgresql-production-incident-response-dba-runbooks',
        'Learn structured PostgreSQL production incident response, initial triage, connection and service troubleshooting, blocking analysis, storage emergencies, replication failures, backup recovery and post-incident reviews.',
        lc.content,
        70,
        'advanced',
        80,
        true
    FROM target_module tm
    CROSS JOIN lesson_content lc
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = 'postgresql-production-incident-response-dba-runbooks'
    )
    RETURNING id
)
SELECT
    'Inserted lesson successfully' AS result,
    id AS lesson_id
FROM inserted_lesson

UNION ALL

SELECT
    'Lesson already existed; no duplicate inserted' AS result,
    existing.id AS lesson_id
FROM public.lessons existing
WHERE existing.slug = 'postgresql-production-incident-response-dba-runbooks'
  AND NOT EXISTS (SELECT 1 FROM inserted_lesson);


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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-production-incident-response-dba-runbooks';

-- Chunk 9: PostgreSQL Operational Troubleshooting Scenarios,
-- SLA/SLO Management and Monitoring-Driven DBA Decisions.

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Monitoring and Daily DBA Operations'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Operational Troubleshooting, SLA and SLO Management'::text AS title,
        'postgresql-operational-troubleshooting-sla-slo-management'::text AS slug,
        'A practical production operations guide covering PostgreSQL incident diagnosis, monitoring-driven troubleshooting, SLA and SLO management, alert prioritization, escalation, and operational reporting.'::text AS summary,
        70::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        $json$
[
  {
    "type": "concept",
    "title": "1. Operational troubleshooting framework",
    "body": "Production troubleshooting should follow a repeatable process: detect the symptom, establish impact, collect evidence, identify the likely cause, apply a controlled correction, verify recovery, and document the incident. Avoid making several unrelated changes simultaneously because doing so makes root-cause analysis difficult."
  },
  {
    "type": "concept",
    "title": "2. Establishing a PostgreSQL incident baseline",
    "body": "Before changing configuration, capture the current state. Record the incident start time, affected application, database name, PostgreSQL version, primary or standby role, connection count, active queries, wait events, database size, CPU, memory, disk utilization, and recent deployments or configuration changes. Compare measurements with a known healthy baseline."
  },
  {
    "type": "command",
    "title": "3. First-response database health checks",
    "body": "Run these read-only queries to establish database availability and current workload.",
    "code": "SELECT now(), version();\n\nSELECT pg_is_in_recovery();\n\nSELECT datname, numbackends, xact_commit, xact_rollback, deadlocks\nFROM pg_stat_database\nWHERE datname IS NOT NULL\nORDER BY numbackends DESC;\n\nSELECT count(*) AS total_connections,\n       count(*) FILTER (WHERE state = 'active') AS active_connections,\n       count(*) FILTER (WHERE state = 'idle') AS idle_connections\nFROM pg_stat_activity;"
  },
  {
    "type": "troubleshooting",
    "title": "4. Scenario: application reports database connection failures",
    "body": "Symptoms include connection timeouts, connection refused errors, and application pool exhaustion. Check PostgreSQL availability, pg_isready, network connectivity, pg_stat_activity, max_connections, connection pool configuration, and server logs. Determine whether the problem is database availability, network failure, authentication, or connection exhaustion. Do not increase max_connections blindly because each connection consumes resources."
  },
  {
    "type": "command",
    "title": "5. Connection exhaustion investigation",
    "body": "Identify connection distribution by database, user, client address, and state.",
    "code": "SELECT datname, usename, client_addr, state,\n       count(*) AS connections\nFROM pg_stat_activity\nGROUP BY datname, usename, client_addr, state\nORDER BY connections DESC;\n\nSHOW max_connections;\n\nSELECT count(*) AS current_connections\nFROM pg_stat_activity;"
  },
  {
    "type": "troubleshooting",
    "title": "6. Scenario: database response time suddenly increases",
    "body": "Check active queries, wait events, blocking sessions, query plans, CPU saturation, storage latency, and recent workload changes. Compare pg_stat_statements data where the extension is installed. A slow application request does not automatically mean the database is responsible; inspect application, network, and database timing together."
  },
  {
    "type": "command",
    "title": "7. Identify long-running and waiting queries",
    "body": "This query helps identify active sessions and their wait information. Review query text carefully because it may contain sensitive application data.",
    "code": "SELECT pid, usename, datname, application_name,\n       state, wait_event_type, wait_event,\n       now() - query_start AS query_duration,\n       left(query, 300) AS query_sample\nFROM pg_stat_activity\nWHERE state <> 'idle'\n  AND pid <> pg_backend_pid()\nORDER BY query_start;"
  },
  {
    "type": "troubleshooting",
    "title": "8. Scenario: blocking sessions and transaction delays",
    "body": "A transaction holding a lock can prevent other sessions from progressing. Use pg_blocking_pids(pid) to identify blockers. Check transaction age and application ownership before taking action. Coordinate with the application team before terminating a backend because terminating a session can roll back its transaction and cause additional workload."
  },
  {
    "type": "command",
    "title": "9. Find blocked sessions and their blockers",
    "body": "Use this read-only query to inspect blocked sessions and the process IDs blocking them.",
    "code": "SELECT a.pid AS blocked_pid,\n       a.usename AS blocked_user,\n       now() - a.query_start AS blocked_duration,\n       pg_blocking_pids(a.pid) AS blocking_pids,\n       left(a.query, 250) AS blocked_query\nFROM pg_stat_activity a\nWHERE cardinality(pg_blocking_pids(a.pid)) > 0\nORDER BY a.query_start;"
  },
  {
    "type": "troubleshooting",
    "title": "10. Scenario: disk space is rapidly decreasing",
    "body": "Investigate filesystem capacity, database growth, WAL accumulation, replication slots, archived WAL retention, temporary files, logs, and unusually large tables. Check whether a replication slot is retaining WAL because a consumer is disconnected. Never delete PostgreSQL data-directory files manually. Any cleanup must follow a documented and verified retention procedure."
  },
  {
    "type": "command",
    "title": "11. Database and table size investigation",
    "body": "Use PostgreSQL size functions to locate large databases and relations. Filesystem-level disk usage must also be checked through approved operating-system or cloud monitoring tools.",
    "code": "SELECT datname,\n       pg_size_pretty(pg_database_size(datname)) AS database_size\nFROM pg_database\nWHERE datistemplate = false\nORDER BY pg_database_size(datname) DESC;\n\nSELECT schemaname, relname,\n       pg_size_pretty(pg_total_relation_size(relid)) AS total_size\nFROM pg_catalog.pg_statio_user_tables\nORDER BY pg_total_relation_size(relid) DESC\nLIMIT 20;"
  },
  {
    "type": "troubleshooting",
    "title": "12. Scenario: replication lag increases",
    "body": "Check primary-side pg_stat_replication, standby receiver status, replay progress, network health, WAL generation rate, standby resource utilization, and replication slot retention. Distinguish transport delay from replay delay. Do not promote a standby merely because lag is high; promotion is a controlled availability decision that requires checking data-loss risk and cluster state."
  },
  {
    "type": "command",
    "title": "13. Replication monitoring query",
    "body": "On the primary, inspect connected standbys, write and replay positions, and reported lag intervals.",
    "code": "SELECT application_name, client_addr, state,\n       sync_state, sent_lsn, write_lsn,\n       flush_lsn, replay_lsn,\n       write_lag, flush_lag, replay_lag\nFROM pg_stat_replication;"
  },
  {
    "type": "troubleshooting",
    "title": "14. Scenario: backup monitoring reports failure",
    "body": "Verify the backup job exit status, backup logs, destination availability, storage capacity, retention policy, permissions, and backup metadata. For physical backups, validate the backup and WAL requirements. For logical backups, verify the dump file and perform a test restore. A successful backup job is not proof that recovery will work."
  },
  {
    "type": "concept",
    "title": "15. SLA, SLI and SLO fundamentals",
    "body": "An SLA is a formal service-level agreement, often including commitments and consequences. An SLO is an internal or customer-facing reliability target. An SLI is the measurement used to evaluate performance against that target. Examples include availability, successful transaction rate, query latency, recovery time, and backup completion."
  },
  {
    "type": "concept",
    "title": "16. Defining meaningful database SLIs",
    "body": "Choose indicators that reflect actual application experience. Availability can be measured through successful database-backed health checks. Latency can be measured using application request percentiles. Recovery indicators can include restore-test success and achieved recovery time. Replication indicators can include lag and standby readiness. Define measurement windows and exclusions clearly."
  },
  {
    "type": "concept",
    "title": "17. Understanding error budgets",
    "body": "An error budget represents the amount of unreliability permitted by an SLO during its measurement window. For example, a 99.9% availability target over a 30-day period allows approximately 43.2 minutes of unavailability. When the budget is being consumed too quickly, prioritize reliability work and review risky changes."
  },
  {
    "type": "concept",
    "title": "18. Alert severity and escalation design",
    "body": "Use severity levels based on customer impact, urgency, and scope. Critical alerts indicate major service impact or imminent data availability risk. High alerts require prompt DBA investigation. Medium alerts indicate degradation or capacity trends. Informational alerts support routine awareness. Every actionable alert should identify an owner, response expectation, and escalation path."
  },
  {
    "type": "concept",
    "title": "19. Building an operational incident report",
    "body": "A useful incident report includes the incident identifier, timeline, affected services, customer impact, detection method, symptoms, evidence, root cause, mitigation, recovery verification, duration, and follow-up actions. Separate confirmed facts from hypotheses. Record timestamps consistently and use the organization's severity definitions."
  },
  {
    "type": "exercise",
    "title": "20. Production exercise: investigate a database performance incident",
    "body": "Scenario: users report slow transactions, connection utilization is elevated, and monitoring reports increased storage latency. Build an investigation plan. First capture database health and active sessions. Next inspect wait events and blockers. Compare query performance with the baseline. Review CPU, memory, I/O, and recent changes. Identify the most likely bottleneck, propose a low-risk mitigation, define recovery checks, and write a short incident report. Do not execute disruptive commands on a production database as part of this exercise."
  },
  {
    "type": "interview",
    "title": "21. DBA interview questions and operational best practices",
    "body": "Questions: How do you distinguish connection exhaustion from network failure? How do you investigate a sudden increase in query latency? What is the difference between an SLA, SLI, and SLO? How do you verify backup recoverability? How do you prioritize replication lag alerts? What information belongs in a post-incident report? Strong answers should explain evidence collection, impact assessment, safe mitigation, verification, and prevention. Operational best practice: automate repeatable checks, maintain tested runbooks, protect production data, and review recurring incidents for systemic improvements."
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
WHERE l.slug = 'postgresql-operational-troubleshooting-sla-slo-management';
