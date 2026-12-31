WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Performance Monitoring Architecture and DBA Fundamentals'::text AS title,
        'mysql-performance-monitoring-architecture-dba-fundamentals'::text AS slug,
        'Understand MySQL performance architecture, monitoring layers, workload baselines, diagnostic metrics and systematic DBA performance investigation.'::text AS summary,
        'intermediate'::text AS difficulty,
        90::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Introduction to MySQL Performance Management','body','MySQL performance management is the continuous process of measuring database behavior, identifying bottlenecks and improving resource utilization while preserving data correctness. A DBA evaluates workload characteristics, server configuration, query behavior, storage, concurrency and application requirements together.'),
            jsonb_build_object('heading','2. Performance Monitoring Objectives','body','The primary objectives are to maintain predictable response times, sufficient throughput, stable availability and efficient resource consumption. Monitoring should detect degradation early, establish evidence for diagnosis and verify that tuning changes improve measurable outcomes.'),
            jsonb_build_object('heading','3. MySQL Performance Architecture','body','Performance is influenced by client connections, SQL parsing, optimization, execution, transaction management, InnoDB buffer pool, redo and undo processing, binary logging, storage I/O and operating system resources. A delay at any layer can affect application response time.'),
            jsonb_build_object('heading','4. Monitoring Layers','body','Monitor the application, connection, SQL, database engine, operating system, storage and network layers. Correlate timestamps across monitoring systems so that a slow application request can be connected to database waits, resource saturation or infrastructure events.'),
            jsonb_build_object('heading','5. Key Performance Indicators','body','Important indicators include query latency, transaction throughput, active connections, connection errors, lock waits, deadlocks, buffer pool activity, temporary table creation, redo generation, replication lag, CPU utilization, memory pressure and storage latency. Interpret metrics in the context of workload and service objectives.'),
            jsonb_build_object('heading','6. Performance Schema Overview','body','Performance Schema provides instrumentation for server execution, waits, statements, stages, transactions, locks and related activities. It supports detailed diagnosis without relying exclusively on external monitoring. Instrumentation and history consumers should be configured with awareness of overhead and retention.'),
            jsonb_build_object('heading','7. sys Schema Overview','body','The sys schema provides easier-to-read views and helper objects built on Performance Schema and related metadata. Views such as statement summaries, wait summaries and host summaries help DBAs investigate common performance questions. Available views can vary by MySQL release.'),
            jsonb_build_object('heading','8. Global Status Variables','body','Global status counters provide a high-level view of server activity. Examples include Questions, Queries, Threads_connected, Threads_running, Connections, Aborted_connects and Uptime. Many counters are cumulative, so calculate rates from differences between samples rather than interpreting a single value in isolation.'),
            jsonb_build_object('heading','9. Session and Global Metrics','body','Session-level metrics describe activity associated with an individual connection, while global metrics describe server-wide activity. Use the correct scope when diagnosing a session-specific issue versus a system-wide performance problem.'),
            jsonb_build_object('heading','10. Establishing a Performance Baseline','body','Capture normal performance during representative peak and off-peak periods. Record throughput, latency percentiles, connection levels, CPU, memory, storage latency, buffer pool behavior and important query patterns. A baseline makes it possible to distinguish normal workload variation from abnormal degradation.'),
            jsonb_build_object('heading','11. Monitoring Workload Patterns','body','Classify workloads as transactional, analytical, reporting, batch or mixed. Examine request volume, read-to-write ratio, concurrency, transaction duration and peak periods. Different workload patterns require different monitoring priorities and tuning strategies.'),
            jsonb_build_object('heading','12. Latency, Throughput and Concurrency','body','Latency measures the time taken by an operation, throughput measures completed work over time, and concurrency describes overlapping activity. Increasing concurrency can improve throughput until contention or resource saturation causes latency to rise. Evaluate all three together.'),
            jsonb_build_object('heading','13. Identifying Performance Symptoms','body','Common symptoms include slow queries, rising response times, connection exhaustion, CPU saturation, disk latency, lock contention, deadlocks, memory pressure and replication delay. Record the affected workload, start time, scope and recent changes before selecting diagnostic actions.'),
            jsonb_build_object('heading','14. Initial DBA Diagnostic Commands','body','Useful starting commands include SHOW GLOBAL STATUS, SHOW GLOBAL VARIABLES, SHOW PROCESSLIST, SHOW ENGINE INNODB STATUS and queries against Performance Schema. For example, SHOW GLOBAL STATUS LIKE ''Threads_running'' provides a current counter value. Take repeated samples to understand trends.'),
            jsonb_build_object('heading','15. Monitoring Overhead and Sampling','body','Monitoring consumes resources. Avoid collecting every detailed event indefinitely on busy production systems. Choose suitable sampling intervals, history sizes and retention. Start with low-cost metrics, then enable deeper instrumentation when an investigation requires it.'),
            jsonb_build_object('heading','16. Performance Data Retention and Trending','body','Retain enough historical information to identify recurring patterns, compare releases and understand capacity trends. Store summarized metrics where possible, define retention policies and protect monitoring data. Avoid unnecessary high-frequency writes to the production database.'),
            jsonb_build_object('heading','17. Production Scenario: Sudden Latency Increase','body','Scenario: users report that an application has become slow. The DBA checks the incident start time, compares current latency and throughput with the baseline, examines active sessions and waits, reviews top statement activity and correlates database metrics with CPU and storage telemetry. The investigation narrows the issue before any configuration or query change is attempted.'),
            jsonb_build_object('heading','18. DBA Performance Monitoring Checklist','body','Confirm that baseline metrics exist, monitoring covers all major system layers, important status counters are sampled as rates, statement and wait instrumentation is available, alerts have actionable thresholds, historical trends are retained, monitoring overhead is controlled and every tuning change is measured before and after implementation.')
        ) AS content
    FROM target_module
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
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Performance Schema: Configuration, Instrumentation and Consumers'::text AS title,
        'mysql-performance-schema-configuration-instrumentation-consumers'::text AS slug,
        'Master Performance Schema architecture, instruments, consumers, configuration, monitoring queries and production diagnostic practices.'::text AS summary,
        'advanced'::text AS difficulty,
        105::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Performance Schema Architecture','body','Performance Schema is MySQL internal instrumentation used to collect detailed information about server execution. It exposes structured data about statements, stages, waits, transactions, locks, memory and other activities through performance_schema tables.'),
            jsonb_build_object('heading','2. Performance Schema Components','body','The main components include instruments, consumers, setup tables, current event tables, history tables, summary tables and instance tables. Instruments define what activity can be observed, while consumers determine which collected event data is stored or summarized.'),
            jsonb_build_object('heading','3. Instruments Explained','body','Instruments identify measurable server activities such as statement execution, file I/O, synchronization waits, stages and transactions. Instrument names commonly use hierarchical patterns. Inspect available instruments rather than assuming every instrument exists in every MySQL release.'),
            jsonb_build_object('heading','4. Consumers Explained','body','Consumers control where event information is collected. Common examples include events_statements_current, events_statements_history, events_statements_history_long, events_waits_current and events_transactions_current. Consumer availability and defaults depend on version and configuration.'),
            jsonb_build_object('heading','5. Inspect Performance Schema Configuration','body','Review configuration using SELECT * FROM performance_schema.setup_consumers and SELECT * FROM performance_schema.setup_instruments. These queries show the current consumer and instrument settings and help identify whether the required diagnostic information is being collected.'),
            jsonb_build_object('heading','6. Enabling and Disabling Instruments','body','Instrument configuration can be adjusted through setup_instruments. For example, an administrator can enable a suitable instrument by updating its ENABLED setting. Carefully validate changes in a test environment and avoid enabling excessive detailed instrumentation on a busy production instance.'),
            jsonb_build_object('heading','7. Managing Consumers','body','Consumers can be enabled or disabled through setup_consumers. Enable only the event history and summary information needed for the monitoring objective. Long history consumers can consume additional memory, so evaluate their impact and configured limits.'),
            jsonb_build_object('heading','8. Current Event Tables','body','Current event tables show activity that is currently executing or waiting. Examples include events_statements_current, events_waits_current and events_transactions_current. These tables are useful for investigating live sessions and active operations.'),
            jsonb_build_object('heading','9. Historical Event Tables','body','History tables retain a limited number of recent events, while history_long tables retain a larger server-wide history subject to configured limits. They are useful for investigating recently completed operations that are no longer visible in current event tables.'),
            jsonb_build_object('heading','10. Summary Tables','body','Summary tables aggregate performance data by dimensions such as account, host, user, thread, event name and statement digest. They are useful for identifying recurring workload patterns and high-cost activity without reviewing every individual event.'),
            jsonb_build_object('heading','11. Statement Instrumentation','body','Statement instrumentation captures SQL execution details, including event timing and associated metrics. It helps identify expensive statements and understand workload behavior. Review statement digest summaries to group similar normalized SQL statements.'),
            jsonb_build_object('heading','12. Wait Instrumentation','body','Wait instrumentation records time spent waiting for resources such as synchronization objects and file operations. Wait summaries help identify contention and resource bottlenecks. A high wait value should be investigated in the context of the workload and affected resource.'),
            jsonb_build_object('heading','13. Memory Instrumentation','body','Memory instrumentation can provide information about memory allocation by event or subsystem where supported. It can help identify memory-intensive components, but it does not replace operating system memory monitoring or a complete assessment of MySQL memory configuration.'),
            jsonb_build_object('heading','14. Performance Schema Reset and Data Lifecycle','body','Many summary tables support TRUNCATE TABLE to reset accumulated statistics, but this removes diagnostic history from the relevant summary. Capture required evidence before resetting counters. Understand whether a reset affects only a summary or broader instrumentation state.'),
            jsonb_build_object('heading','15. Performance Schema Overhead','body','Instrumentation introduces some CPU and memory overhead. The impact depends on enabled instruments, consumers, workload volume and history configuration. Start with essential monitoring and expand selectively when detailed investigation is necessary.'),
            jsonb_build_object('heading','16. Production Diagnostic Queries','body','Useful inspection queries include SELECT * FROM performance_schema.setup_consumers; SELECT * FROM performance_schema.setup_instruments WHERE ENABLED = ''YES''; and SELECT * FROM performance_schema.events_statements_summary_by_digest ORDER BY SUM_TIMER_WAIT DESC LIMIT 10;. Check table availability and permissions for the deployed version.'),
            jsonb_build_object('heading','17. Production Scenario: Missing Statement History','body','Scenario: a DBA cannot find recently executed SQL in statement history. The DBA checks whether statement instruments are enabled, verifies the relevant consumers, checks history limits and permissions, and then performs a controlled test. The DBA avoids indiscriminately enabling every instrument on production.'),
            jsonb_build_object('heading','18. DBA Performance Schema Checklist','body','Verify Performance Schema availability, inspect instruments and consumers, enable only required monitoring, review current and historical event tables, use summary tables for workload analysis, preserve evidence before resetting statistics, monitor instrumentation overhead and validate all configuration changes against the exact MySQL version.')
        ) AS content
    FROM target_module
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
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL sys Schema and Performance Diagnostic Views'::text AS title,
        'mysql-sys-schema-performance-diagnostic-views'::text AS slug,
        'Use MySQL sys schema views to identify expensive statements, wait events, table activity, memory usage and production performance bottlenecks.'::text AS summary,
        'advanced'::text AS difficulty,
        100::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Introduction to the sys Schema','body','The MySQL sys schema provides convenient views, functions and procedures that make Performance Schema information easier to understand. It is designed to simplify common DBA monitoring and diagnostic tasks.'),
            jsonb_build_object('heading','2. sys Schema Architecture','body','Most sys schema views transform or summarize information from Performance Schema and related metadata. The underlying instrumentation must be available for the views to provide useful results.'),
            jsonb_build_object('heading','3. Inspect Available sys Objects','body','Use SHOW DATABASES LIKE ''sys''; and SHOW FULL TABLES FROM sys; to inspect the schema and its available views. Object availability can vary by MySQL version and distribution.'),
            jsonb_build_object('heading','4. Statement Analysis Views','body','Views such as statement_analysis summarize normalized statements and provide metrics such as execution count, latency, rows examined and rows sent. Use these summaries to identify statements that deserve deeper investigation.'),
            jsonb_build_object('heading','5. Expensive Statement Identification','body','Review statements with high total execution time, high average latency, excessive rows examined or frequent execution. A statement with high total cost may be important even if each individual execution is relatively fast.'),
            jsonb_build_object('heading','6. Wait Event Analysis','body','Wait-related views help identify time spent waiting for locks, synchronization resources and file operations. Investigate the underlying resource and workload rather than treating every wait as a problem.'),
            jsonb_build_object('heading','7. InnoDB Lock Monitoring Views','body','Views such as innodb_lock_waits can help identify blocking and waiting transactions where supported. Correlate the information with transaction age, SQL statements and application behavior before deciding how to resolve contention.'),
            jsonb_build_object('heading','8. Table I/O Analysis','body','Table I/O summary views provide information about read and write activity by table and index. They can help identify heavily accessed objects and guide further investigation into indexing, caching and workload design.'),
            jsonb_build_object('heading','9. Index Usage Analysis','body','Views such as schema_unused_indexes can help identify indexes that have not been used since relevant statistics began accumulating. Do not drop an index based only on this view: consider workload cycles, constraints, rare queries and restart or statistics-reset history.'),
            jsonb_build_object('heading','10. Memory Usage Analysis','body','Memory-related sys views summarize available memory instrumentation. Use them to investigate allocation patterns while remembering that Performance Schema does not necessarily account for every allocation made by the server or operating system.'),
            jsonb_build_object('heading','11. Host and User Performance','body','Host and user summary views help compare workload activity across clients and accounts. They can reveal concentrated connection activity, expensive statements or unusual workload distribution.'),
            jsonb_build_object('heading','12. Connection and Session Monitoring','body','Connection-oriented views provide a convenient overview of sessions and related activity. Combine them with SHOW PROCESSLIST and Performance Schema thread information to investigate active connections and long-running operations.'),
            jsonb_build_object('heading','13. InnoDB Buffer Pool Diagnostics','body','InnoDB-related sys views can help examine buffer pool usage and activity. Review hit behavior, reads, dirty pages and flushing in context. A high buffer pool hit ratio alone does not guarantee good query performance.'),
            jsonb_build_object('heading','14. Schema and Table Diagnostics','body','Schema-level summaries help identify objects with high activity, full scans or substantial I/O. Use them to prioritize detailed query plans and index investigations instead of applying changes to every table.'),
            jsonb_build_object('heading','15. Practical sys Schema Queries','body','Examples include SELECT * FROM sys.statement_analysis ORDER BY total_latency DESC LIMIT 10; SELECT * FROM sys.schema_table_statistics ORDER BY total_latency DESC LIMIT 10; and SELECT * FROM sys.innodb_lock_waits;. Check the view definitions and availability for the deployed release.'),
            jsonb_build_object('heading','16. Permissions and Operational Safety','body','Access to sys views depends on privileges on the underlying information and server configuration. Use authorized monitoring accounts with least privilege. Avoid running disruptive administrative procedures during a production incident without understanding their impact.'),
            jsonb_build_object('heading','17. Production Scenario: Identifying a Costly Query','body','Scenario: database response times increase during a reporting workload. The DBA reviews statement_analysis, identifies statements with high total latency and rows examined, checks table I/O and execution plans, then works with the application team to validate an appropriate query or indexing improvement.'),
            jsonb_build_object('heading','18. DBA sys Schema Checklist','body','Confirm sys schema availability, inspect its objects, review statement and wait summaries, analyze table and index activity, investigate lock waits, review memory and buffer pool metrics, validate index-removal candidates against real workloads, use least-privilege access and verify tuning changes with before-and-after measurements.')
        ) AS content
    FROM target_module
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
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Query Execution Plans and EXPLAIN Analysis'::text AS title,
        'mysql-query-execution-plans-explain-analysis'::text AS slug,
        'Understand MySQL query execution plans, access methods, join strategies, optimizer estimates and practical EXPLAIN diagnostics.'::text AS summary,
        'advanced'::text AS difficulty,
        110::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Query Execution Plan Fundamentals','body','A query execution plan describes how MySQL intends to retrieve and process data for a SQL statement. It helps DBAs understand table access, index selection, join order, filtering and estimated execution work.'),
            jsonb_build_object('heading','2. MySQL Query Optimizer','body','The query optimizer evaluates alternative execution strategies and selects a plan using available metadata, statistics, indexes and cost estimates. The selected plan is not necessarily optimal when statistics are inaccurate or estimates do not reflect actual data distribution.'),
            jsonb_build_object('heading','3. Introduction to EXPLAIN','body','EXPLAIN displays the optimizer execution plan for supported statements without executing the statement in the normal way. For a SELECT statement, use EXPLAIN SELECT ... to inspect the planned access methods and estimated rows.'),
            jsonb_build_object('heading','4. Traditional EXPLAIN Output','body','Traditional EXPLAIN includes fields such as id, select_type, table, partitions, type, possible_keys, key, key_len, ref, rows, filtered and Extra. Interpret these fields together rather than relying on a single value.'),
            jsonb_build_object('heading','5. Access Types and Their Meaning','body','Common access types include system, const, eq_ref, ref, range, index and ALL. A full table scan shown as ALL can be expensive on a large table, but it may be appropriate for small tables or queries that retrieve a large percentage of rows.'),
            jsonb_build_object('heading','6. Understanding Possible Keys and Selected Key','body','possible_keys lists indexes that could be considered, while key identifies the index selected by the optimizer. A NULL key does not automatically indicate a defect; evaluate predicates, table size, selectivity and the amount of data retrieved.'),
            jsonb_build_object('heading','7. Rows and Filtered Estimates','body','The rows field estimates how many rows MySQL may examine for an operation. The filtered field estimates the percentage of rows expected to satisfy additional conditions. These are estimates, not guaranteed actual row counts.'),
            jsonb_build_object('heading','8. Understanding the Extra Column','body','Extra can describe operations such as Using where, Using index, Using temporary, Using filesort and other execution characteristics. These messages require context. For example, filesort is an algorithmic sorting operation and does not necessarily mean disk-based sorting.'),
            jsonb_build_object('heading','9. EXPLAIN FORMAT=JSON','body','EXPLAIN FORMAT=JSON provides a structured representation of the execution plan, including nested operations, cost estimates and additional details. It is useful for examining complex joins and optimizer decisions.'),
            jsonb_build_object('heading','10. EXPLAIN FORMAT=TREE','body','EXPLAIN FORMAT=TREE presents a hierarchical representation of execution operations in supported MySQL versions. It can make the relationship between scans, filters, joins and other operations easier to understand.'),
            jsonb_build_object('heading','11. EXPLAIN ANALYZE','body','EXPLAIN ANALYZE executes the statement and reports actual timing and row information alongside plan details. It is available in MySQL 8.0.18 and later. Because the statement really executes, use particular caution with expensive queries and never test potentially modifying or harmful workloads on production without a safe plan.'),
            jsonb_build_object('heading','12. Join Order and Join Algorithms','body','Execution plans reveal the order in which tables are accessed and joined. MySQL may use nested-loop-based strategies and, in supported versions and cases, hash joins. Review join conditions, access paths and row estimates when a join performs poorly.'),
            jsonb_build_object('heading','13. Index Access and Covering Indexes','body','An index can reduce the number of rows examined and sometimes satisfy a query without reading the full table row. A covering index contains the columns required by the query. Validate the selected index and actual workload before adding additional indexes.'),
            jsonb_build_object('heading','14. Subqueries, Derived Tables and CTEs','body','Execution plans can show materialization, dependent subqueries, derived-table processing and other transformations. Inspect whether intermediate results are large and whether query restructuring or suitable indexes could reduce unnecessary work.'),
            jsonb_build_object('heading','15. Optimizer Statistics and Estimates','body','The optimizer relies on table and index statistics to estimate cardinality and cost. Stale or insufficient statistics can lead to poor plans. Review ANALYZE TABLE and histogram options where appropriate, and validate the effect before changing production statistics.'),
            jsonb_build_object('heading','16. Practical Query Plan Investigation','body','Start with EXPLAIN FORMAT=JSON SELECT ...; inspect scans, chosen indexes, estimated rows, filtering and join order. Where safe and supported, compare with EXPLAIN ANALYZE SELECT ...; then correlate plan findings with statement latency and Performance Schema metrics.'),
            jsonb_build_object('heading','17. Production Scenario: Unexpected Full Table Scan','body','Scenario: an application query becomes slow after a data volume increase. EXPLAIN shows a full scan on a large table. The DBA checks predicate selectivity, data types, implicit conversions, available indexes and statistics. A proposed index or query change is tested against representative data and measured before release.'),
            jsonb_build_object('heading','18. DBA Execution Plan Checklist','body','Capture the exact SQL and representative parameters, inspect traditional and JSON plans, understand access types, verify chosen indexes, examine row estimates and filtering, analyze join order, distinguish filesort from disk spills, use EXPLAIN ANALYZE cautiously, validate statistics and compare measured performance before and after tuning.')
        ) AS content
    FROM target_module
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
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Slow Query Log and Query Performance Investigation'::text AS title,
        'mysql-slow-query-log-query-performance-investigation'::text AS slug,
        'Configure, analyze and troubleshoot the MySQL slow query log to identify expensive SQL, inefficient access patterns and recurring production performance issues.'::text AS summary,
        'advanced'::text AS difficulty,
        105::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Slow Query Log Fundamentals','body','The MySQL slow query log records statements that exceed a configured execution-time threshold and can optionally record statements that do not use indexes. It is an important source of evidence for identifying expensive SQL workloads.'),
            jsonb_build_object('heading','2. Slow Query Log Configuration','body','Inspect configuration using SHOW GLOBAL VARIABLES LIKE ''slow_query_log''; SHOW GLOBAL VARIABLES LIKE ''long_query_time''; and SHOW GLOBAL VARIABLES LIKE ''slow_query_log_file'';. Confirm whether logging is enabled and where the output is written.'),
            jsonb_build_object('heading','3. Enabling the Slow Query Log','body','An authorized administrator can enable the log dynamically with SET GLOBAL slow_query_log = ON; where supported and permitted. For persistent behavior, configure the appropriate server option or supported persisted setting and verify it after restart.'),
            jsonb_build_object('heading','4. Long Query Time Threshold','body','The long_query_time variable determines the execution-time threshold for slow query logging. Choose a threshold based on application service objectives and workload characteristics. A threshold that is too high can hide important problems, while one that is too low can generate excessive log volume.'),
            jsonb_build_object('heading','5. Slow Query Log Output','body','Review slow query log entries for timestamps, query execution time, lock time, rows sent, rows examined and the SQL statement. These values help prioritize statements, but they should be interpreted with workload context and repeated observations.'),
            jsonb_build_object('heading','6. Logging Queries Without Indexes','body','The log_queries_not_using_indexes option can help identify statements that do not use indexes. It may produce substantial output, especially when full scans are appropriate. Use it carefully and understand any minimum examination threshold configured for the server.'),
            jsonb_build_object('heading','7. Log Output Destinations','body','MySQL supports different log output destinations depending on configuration and version, including FILE and TABLE. File output is commonly used for external log analysis. Confirm the selected destination and storage permissions before relying on collection.'),
            jsonb_build_object('heading','8. Log File Rotation and Retention','body','Manage slow query log size with a documented rotation and retention policy. Coordinate file rotation with the logging configuration and operating system. Avoid deleting active log files without following the appropriate rotation procedure.'),
            jsonb_build_object('heading','9. Analyzing Logs with mysqldumpslow','body','The mysqldumpslow utility summarizes slow query log entries and groups similar statements. It can help identify frequently repeated query patterns and prioritize investigation. Its output is an aggregation, so inspect representative original statements before changing SQL.'),
            jsonb_build_object('heading','10. Percona Toolkit pt-query-digest','body','pt-query-digest is an external Percona Toolkit utility that can analyze slow query logs and produce detailed workload reports. It can group normalized statements, rank query patterns and show important metrics. Validate the tool version and operational permissions before deployment.'),
            jsonb_build_object('heading','11. Identifying High-Cost SQL','body','Prioritize statements by total execution time, frequency, average latency, rows examined and business importance. A rarely executed report may consume more total resources than a frequently executed short query. Review both total impact and individual response time.'),
            jsonb_build_object('heading','12. Rows Examined and Rows Sent','body','A large difference between rows examined and rows sent may indicate inefficient filtering, unsuitable indexes or a query returning a small result after scanning substantial data. However, some analytical queries legitimately examine many rows.'),
            jsonb_build_object('heading','13. Correlating Slow Logs with Performance Schema','body','Combine slow query log evidence with Performance Schema statement digest summaries, execution plans and wait information. This helps distinguish expensive SQL from delays caused by locking, resource contention or storage activity.'),
            jsonb_build_object('heading','14. Slow Query Log and Production Overhead','body','Slow query logging has operational costs, including additional I/O, disk usage and log processing. Evaluate the impact under representative workload conditions, monitor log growth and avoid unnecessarily aggressive settings on busy systems.'),
            jsonb_build_object('heading','15. Common Slow Query Causes','body','Common causes include missing or unsuitable indexes, poor join conditions, nonselective filters, excessive result sets, repeated queries, stale optimizer statistics, lock contention and infrastructure saturation. Diagnose the actual cause before modifying SQL or server settings.'),
            jsonb_build_object('heading','16. Practical Investigation Workflow','body','Identify the affected time window, review relevant slow log entries, group recurring statements, inspect execution plans, check rows examined, correlate wait and resource metrics, reproduce safely with representative data, implement a controlled change and measure the outcome.'),
            jsonb_build_object('heading','17. Production Scenario: Repeated Slow Application Query','body','Scenario: an application endpoint becomes slow during peak traffic. The DBA finds a frequently executed query in the slow log, examines its execution plan, identifies an inefficient access path and works with developers to test an indexing or SQL improvement. The change is released only after correctness and performance validation.'),
            jsonb_build_object('heading','18. DBA Slow Query Log Checklist','body','Verify log configuration, threshold selection, output destination, log storage capacity, rotation, retention, access permissions and monitoring. Analyze recurring query patterns, inspect representative SQL and execution plans, correlate findings with Performance Schema and measure improvements after changes.')
        ) AS content
    FROM target_module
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
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Indexing Strategies and Index Performance Tuning'::text AS title,
        'mysql-indexing-strategies-index-performance-tuning'::text AS slug,
        'Master InnoDB index architecture, composite indexes, covering indexes, cardinality, index selection and production index tuning.'::text AS summary,
        'advanced'::text AS difficulty,
        115::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Indexing Fundamentals','body','Indexes are data structures that help MySQL locate rows without scanning an entire table. InnoDB uses B-tree-based indexes for common access patterns. Good indexing can reduce disk access and query latency, but indexes also consume storage and add write overhead.'),
            jsonb_build_object('heading','2. InnoDB Clustered Index','body','An InnoDB table is organized around its clustered index, usually the primary key. The clustered index stores the row data in its leaf pages. Choosing a suitable primary key affects storage layout, secondary index size and access patterns.'),
            jsonb_build_object('heading','3. Secondary Index Architecture','body','Secondary indexes store indexed column values along with the corresponding clustered index key. Access through a secondary index may require an additional lookup in the clustered index to retrieve columns not present in the secondary index.'),
            jsonb_build_object('heading','4. Primary Key Design','body','Prefer primary keys that are stable, unique and reasonably compact. Large primary keys increase the storage footprint of secondary indexes. Consider insertion patterns, application requirements and the operational impact before changing primary key design.'),
            jsonb_build_object('heading','5. Single-Column Indexes','body','A single-column index is useful when queries frequently filter, join or sort using that column. Its effectiveness depends on selectivity, data distribution, query predicates and the number of rows returned.'),
            jsonb_build_object('heading','6. Composite Indexes','body','A composite index contains multiple columns. Column order matters because the optimizer can generally use the leftmost prefix of the index. Design composite indexes around real query predicates and access patterns rather than adding columns arbitrarily.'),
            jsonb_build_object('heading','7. Leftmost Prefix Principle','body','For an index on (customer_id, order_date, status), queries filtering by customer_id can use the leading prefix, and queries using customer_id with order_date can use a longer prefix. A query filtering only on status generally cannot use the leading index prefix efficiently.'),
            jsonb_build_object('heading','8. Covering Indexes','body','A covering index contains all columns needed by a query, allowing MySQL to retrieve the required information from the index without an additional clustered index lookup. Covering indexes can improve read performance but should be balanced against index size and write cost.'),
            jsonb_build_object('heading','9. Index Cardinality and Selectivity','body','Cardinality describes the number of distinct values estimated for indexed columns. Selectivity indicates how effectively a predicate narrows the result set. Highly selective predicates often benefit from indexes, but the optimizer also considers table size and total query cost.'),
            jsonb_build_object('heading','10. Index Statistics','body','MySQL uses index statistics to estimate row distribution and selectivity. Review SHOW INDEX FROM table_name; and consider ANALYZE TABLE table_name; when statistics may be stale. Validate the effect of statistics changes on representative execution plans.'),
            jsonb_build_object('heading','11. Index Condition Pushdown','body','Index Condition Pushdown allows MySQL to evaluate eligible conditions using index entries before fetching full rows. This can reduce unnecessary clustered index lookups. Confirm its use through execution plan details and optimizer behavior for the deployed version.'),
            jsonb_build_object('heading','12. Descending and Functional Indexes','body','Supported MySQL releases provide additional index capabilities such as descending key parts and functional indexes. Functional indexes can support expressions used in predicates, but expression matching, version compatibility and maintenance cost must be considered.'),
            jsonb_build_object('heading','13. Invisible Indexes','body','Invisible indexes are maintained by MySQL but are normally ignored by the optimizer. They can help test the impact of removing an index before physically dropping it. Validate the workload, constraints and version support before changing index visibility.'),
            jsonb_build_object('heading','14. Redundant and Duplicate Indexes','body','Redundant indexes may duplicate the leading columns of other indexes and increase storage and write overhead. However, indexes that appear similar may serve different uniqueness, ordering or query requirements. Inspect constraints and workload evidence before removing them.'),
            jsonb_build_object('heading','15. Index Usage Monitoring','body','Use Performance Schema and suitable sys schema views to review index activity. For example, sys.schema_unused_indexes can identify candidates for investigation. Usage counters may reset and rare workloads may not appear during the observation window, so never drop an index solely because a view reports it as unused.'),
            jsonb_build_object('heading','16. Practical Index Tuning Workflow','body','Collect representative SQL, inspect EXPLAIN plans, identify filtering and join columns, examine existing indexes, review selectivity and statistics, test candidate indexes, measure read and write performance, and deploy changes through a controlled release process.'),
            jsonb_build_object('heading','17. Production Scenario: Slow Customer Search','body','Scenario: customer searches are slow on a large InnoDB table. The DBA inspects the query predicates and execution plan, reviews existing indexes and column selectivity, tests a composite index on representative data and measures latency, write overhead and storage growth before production deployment.'),
            jsonb_build_object('heading','18. DBA Index Tuning Checklist','body','Review clustered and secondary index design, primary key width, composite index order, leftmost prefix usage, covering opportunities, selectivity, statistics, index condition pushdown, invisible indexes and redundant candidates. Measure both read improvements and write/storage costs, and validate every index change against real workloads.')
        ) AS content
    FROM target_module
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
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Indexing Strategies and Index Performance Tuning'::text AS title,
        'mysql-indexing-strategies-index-performance-tuning'::text AS slug,
        'Master InnoDB index architecture, composite indexes, covering indexes, cardinality, index selection and production index tuning.'::text AS summary,
        'advanced'::text AS difficulty,
        115::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Indexing Fundamentals','body','Indexes are data structures that help MySQL locate rows without scanning an entire table. InnoDB uses B-tree-based indexes for common access patterns. Good indexing can reduce disk access and query latency, but indexes also consume storage and add write overhead.'),
            jsonb_build_object('heading','2. InnoDB Clustered Index','body','An InnoDB table is organized around its clustered index, usually the primary key. The clustered index stores the row data in its leaf pages. Choosing a suitable primary key affects storage layout, secondary index size and access patterns.'),
            jsonb_build_object('heading','3. Secondary Index Architecture','body','Secondary indexes store indexed column values along with the corresponding clustered index key. Access through a secondary index may require an additional lookup in the clustered index to retrieve columns not present in the secondary index.'),
            jsonb_build_object('heading','4. Primary Key Design','body','Prefer primary keys that are stable, unique and reasonably compact. Large primary keys increase the storage footprint of secondary indexes. Consider insertion patterns, application requirements and the operational impact before changing primary key design.'),
            jsonb_build_object('heading','5. Single-Column Indexes','body','A single-column index is useful when queries frequently filter, join or sort using that column. Its effectiveness depends on selectivity, data distribution, query predicates and the number of rows returned.'),
            jsonb_build_object('heading','6. Composite Indexes','body','A composite index contains multiple columns. Column order matters because the optimizer can generally use the leftmost prefix of the index. Design composite indexes around real query predicates and access patterns rather than adding columns arbitrarily.'),
            jsonb_build_object('heading','7. Leftmost Prefix Principle','body','For an index on (customer_id, order_date, status), queries filtering by customer_id can use the leading prefix, and queries using customer_id with order_date can use a longer prefix. A query filtering only on status generally cannot use the leading index prefix efficiently.'),
            jsonb_build_object('heading','8. Covering Indexes','body','A covering index contains all columns needed by a query, allowing MySQL to retrieve the required information from the index without an additional clustered index lookup. Covering indexes can improve read performance but should be balanced against index size and write cost.'),
            jsonb_build_object('heading','9. Index Cardinality and Selectivity','body','Cardinality describes the number of distinct values estimated for indexed columns. Selectivity indicates how effectively a predicate narrows the result set. Highly selective predicates often benefit from indexes, but the optimizer also considers table size and total query cost.'),
            jsonb_build_object('heading','10. Index Statistics','body','MySQL uses index statistics to estimate row distribution and selectivity. Review SHOW INDEX FROM table_name; and consider ANALYZE TABLE table_name; when statistics may be stale. Validate the effect of statistics changes on representative execution plans.'),
            jsonb_build_object('heading','11. Index Condition Pushdown','body','Index Condition Pushdown allows MySQL to evaluate eligible conditions using index entries before fetching full rows. This can reduce unnecessary clustered index lookups. Confirm its use through execution plan details and optimizer behavior for the deployed version.'),
            jsonb_build_object('heading','12. Descending and Functional Indexes','body','Supported MySQL releases provide additional index capabilities such as descending key parts and functional indexes. Functional indexes can support expressions used in predicates, but expression matching, version compatibility and maintenance cost must be considered.'),
            jsonb_build_object('heading','13. Invisible Indexes','body','Invisible indexes are maintained by MySQL but are normally ignored by the optimizer. They can help test the impact of removing an index before physically dropping it. Validate the workload, constraints and version support before changing index visibility.'),
            jsonb_build_object('heading','14. Redundant and Duplicate Indexes','body','Redundant indexes may duplicate the leading columns of other indexes and increase storage and write overhead. However, indexes that appear similar may serve different uniqueness, ordering or query requirements. Inspect constraints and workload evidence before removing them.'),
            jsonb_build_object('heading','15. Index Usage Monitoring','body','Use Performance Schema and suitable sys schema views to review index activity. For example, sys.schema_unused_indexes can identify candidates for investigation. Usage counters may reset and rare workloads may not appear during the observation window, so never drop an index solely because a view reports it as unused.'),
            jsonb_build_object('heading','16. Practical Index Tuning Workflow','body','Collect representative SQL, inspect EXPLAIN plans, identify filtering and join columns, examine existing indexes, review selectivity and statistics, test candidate indexes, measure read and write performance, and deploy changes through a controlled release process.'),
            jsonb_build_object('heading','17. Production Scenario: Slow Customer Search','body','Scenario: customer searches are slow on a large InnoDB table. The DBA inspects the query predicates and execution plan, reviews existing indexes and column selectivity, tests a composite index on representative data and measures latency, write overhead and storage growth before production deployment.'),
            jsonb_build_object('heading','18. DBA Index Tuning Checklist','body','Review clustered and secondary index design, primary key width, composite index order, leftmost prefix usage, covering opportunities, selectivity, statistics, index condition pushdown, invisible indexes and redundant candidates. Measure both read improvements and write/storage costs, and validate every index change against real workloads.')
        ) AS content
    FROM target_module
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
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL InnoDB Buffer Pool Performance Tuning'::text AS title,
        'mysql-innodb-buffer-pool-performance-tuning'::text AS slug,
        'Understand InnoDB buffer pool architecture, memory allocation, page management, hit ratios, flushing, read activity and production tuning.'::text AS summary,
        'advanced'::text AS difficulty,
        110::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. InnoDB Buffer Pool Fundamentals','body','The InnoDB buffer pool is a memory area that caches table and index pages. Frequently accessed pages can be served from memory instead of repeatedly reading storage, reducing I/O latency and improving database throughput.'),
            jsonb_build_object('heading','2. Buffer Pool Architecture','body','The buffer pool manages database pages in memory and tracks their state, including clean and modified pages. Its internal structures coordinate page lookup, replacement, flushing and concurrency.'),
            jsonb_build_object('heading','3. Buffer Pool Size','body','The innodb_buffer_pool_size variable controls the configured buffer pool capacity. A larger pool can reduce physical reads when the working set fits in memory, but it must leave sufficient memory for connections, other server allocations, the operating system and filesystem requirements.'),
            jsonb_build_object('heading','4. Inspecting Buffer Pool Configuration','body','Use SHOW GLOBAL VARIABLES LIKE ''innodb_buffer_pool_size''; to inspect the configured size. Compare it with host memory, other MySQL allocations and workload requirements. Do not apply a fixed percentage without measuring the full memory footprint.'),
            jsonb_build_object('heading','5. Buffer Pool Instances','body','The innodb_buffer_pool_instances setting divides a sufficiently large buffer pool into instances in supported MySQL versions and configurations. Multiple instances can help reduce contention in suitable workloads. Check version-specific behavior and current configuration before changing it.'),
            jsonb_build_object('heading','6. Buffer Pool Pages','body','The buffer pool contains database pages with states such as free, clean and dirty. Free pages are available for loading, clean pages can be evicted without flushing, and dirty pages contain modifications that must be persisted before reuse.'),
            jsonb_build_object('heading','7. LRU Page Management','body','InnoDB uses an LRU-based page management strategy to manage cached pages. The midpoint insertion strategy helps prevent one-time scans from immediately displacing frequently used pages. Review workload patterns when diagnosing unexpected cache churn.'),
            jsonb_build_object('heading','8. Buffer Pool Hit Ratio','body','A common hit ratio calculation uses buffer pool read requests and physical reads. For example, compare Innodb_buffer_pool_read_requests with Innodb_buffer_pool_reads over a suitable interval. A high hit ratio alone does not prove that performance is healthy; absolute read volume and latency matter too.'),
            jsonb_build_object('heading','9. Physical Reads and Logical Reads','body','Logical reads access pages through the buffer pool, while physical reads require storage access to load pages. Review the rate of both counters over time and correlate physical reads with storage latency and query activity.'),
            jsonb_build_object('heading','10. Dirty Pages and Page Flushing','body','Dirty pages are modified pages that have not yet been written to their final data files. InnoDB background flushing and checkpoint activity manage their persistence. Monitor dirty page levels, flushing activity and checkpoint pressure.'),
            jsonb_build_object('heading','11. Buffer Pool Flush Configuration','body','Variables such as innodb_io_capacity and innodb_io_capacity_max influence background I/O behavior in supported configurations. Values should reflect actual storage capability and workload needs. Excessive settings can create I/O pressure, while inadequate settings can contribute to flushing delays.'),
            jsonb_build_object('heading','12. Buffer Pool Warmup','body','After a restart, frequently accessed pages may need to be loaded again. Buffer pool dump and load functionality can help restore a previous working set where configured and supported. Verify the startup behavior and available options for the deployed MySQL version.'),
            jsonb_build_object('heading','13. Monitoring Buffer Pool Status','body','Review SHOW GLOBAL STATUS LIKE ''Innodb_buffer_pool%''; and relevant Performance Schema or sys views. Track data pages, free pages, dirty pages, reads, read requests and related activity as trends rather than isolated values.'),
            jsonb_build_object('heading','14. Working Set and Memory Sizing','body','The working set is the portion of data and indexes actively accessed by the workload. Compare the working set with available buffer pool memory, but avoid assuming the entire database must fit in memory. Measure cache behavior during representative peak periods.'),
            jsonb_build_object('heading','15. Buffer Pool Contention and Workload Effects','body','High concurrency, uneven access patterns and large scans can affect buffer pool efficiency. Investigate wait events, query plans, scan behavior and storage activity before assuming that simply increasing buffer pool size will resolve the issue.'),
            jsonb_build_object('heading','16. Safe Buffer Pool Tuning Workflow','body','Capture current configuration and baseline metrics, inspect host memory, measure read activity and dirty pages, identify workload patterns, evaluate one controlled configuration change, monitor memory and I/O after the change, and document rollback steps.'),
            jsonb_build_object('heading','17. Production Scenario: High Physical Read Activity','body','Scenario: a MySQL server experiences elevated storage reads and query latency. The DBA compares logical and physical read rates, examines buffer pool size and working-set behavior, identifies a reporting scan that displaces frequently used pages, and tests a query or workload adjustment before changing memory allocation.'),
            jsonb_build_object('heading','18. DBA Buffer Pool Checklist','body','Review buffer pool size, host memory headroom, instance configuration, free and dirty pages, logical and physical read rates, hit behavior, flushing activity, storage capacity, warmup strategy and workload scans. Measure changes under representative load and preserve sufficient memory for the complete server and operating system.')
        ) AS content
    FROM target_module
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
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL CPU, Memory and Operating System Performance Tuning'::text AS title,
        'mysql-cpu-memory-operating-system-performance-tuning'::text AS slug,
        'Diagnose MySQL CPU utilization, memory pressure, operating system bottlenecks, process behavior and resource allocation in production.'::text AS summary,
        'advanced'::text AS difficulty,
        110::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. MySQL and Operating System Performance','body','MySQL performance depends on both database internals and operating system resources. CPU scheduling, physical memory, virtual memory, storage and network behavior influence database response times and throughput.'),
            jsonb_build_object('heading','2. CPU Utilization Fundamentals','body','CPU utilization measures processor activity over time. High CPU utilization may result from expensive SQL, excessive concurrency, inefficient execution plans, background operations or other processes on the host. High utilization alone does not identify the root cause.'),
            jsonb_build_object('heading','3. Linux CPU Monitoring','body','Linux tools such as top, htop, mpstat and vmstat help inspect CPU utilization, runnable processes, context switching and system load. Compare user CPU, system CPU, idle time and I/O wait to understand where processor time is being spent.'),
            jsonb_build_object('heading','4. MySQL Process Investigation','body','Use top -H or appropriate process monitoring tools to inspect MySQL threads where supported. Correlate operating system process activity with MySQL sessions, Performance Schema thread information and active SQL statements.'),
            jsonb_build_object('heading','5. CPU Saturation and Query Workload','body','CPU saturation can be caused by repeated expensive queries, large joins, sorting, aggregation, expression evaluation and excessive concurrency. Review statement digest summaries and execution plans before changing server configuration.'),
            jsonb_build_object('heading','6. Memory Architecture','body','MySQL memory usage includes global allocations such as the InnoDB buffer pool and per-connection allocations such as execution buffers. Additional memory is used by Performance Schema, internal caches, temporary operations and other server components.'),
            jsonb_build_object('heading','7. Connection Memory and Concurrency','body','Per-session memory can increase as connections execute operations that allocate sort, join, read and temporary buffers. Multiplying theoretical maximum allocations by max_connections can reveal dangerous configurations, although actual memory usage depends on workload and allocation behavior.'),
            jsonb_build_object('heading','8. Linux Memory Monitoring','body','Use free -h, vmstat and suitable operating system monitoring to examine available memory, page cache, swap activity and memory pressure. Distinguish memory used for beneficial filesystem caching from memory that is genuinely unavailable to the workload.'),
            jsonb_build_object('heading','9. Swap and Memory Pressure','body','Excessive swapping can cause severe database latency because memory pages must be transferred between RAM and storage. Investigate sustained swap-in and swap-out activity, memory pressure and process allocation before changing swap policy.'),
            jsonb_build_object('heading','10. MySQL Memory Configuration','body','Important memory settings include innodb_buffer_pool_size, max_connections, sort_buffer_size, join_buffer_size, read_buffer_size and read_rnd_buffer_size. Avoid increasing all buffers indiscriminately because many allocations can occur per session or operation.'),
            jsonb_build_object('heading','11. Linux Load Average','body','Load average represents the average number of tasks running or waiting in uninterruptible states over different time periods. Interpret it alongside CPU core count, runnable tasks, I/O waits and actual utilization. A high load average does not always mean CPU saturation.'),
            jsonb_build_object('heading','12. Context Switching and Thread Activity','body','Context switching occurs when the operating system switches CPU execution between tasks. Excessive concurrency can increase scheduling overhead. Review thread activity, active connections and workload patterns before reducing or increasing connection limits.'),
            jsonb_build_object('heading','13. NUMA Architecture','body','Non-Uniform Memory Access systems have different memory access costs depending on CPU and memory locality. Large MySQL deployments on NUMA systems may require platform-specific evaluation of memory placement and process behavior. Validate changes through workload testing.'),
            jsonb_build_object('heading','14. Huge Pages and Memory Mapping','body','Linux huge pages can reduce page-table overhead for suitable workloads. MySQL deployments may use large-page or other memory mapping capabilities depending on version and configuration. Evaluate support, allocation requirements and operational implications before enabling them.'),
            jsonb_build_object('heading','15. CPU and Memory Monitoring Correlation','body','Correlate MySQL statement latency, thread activity, connection counts and memory metrics with operating system CPU, memory and swap observations. Timestamp alignment helps distinguish database workload problems from host-level resource contention.'),
            jsonb_build_object('heading','16. Production Resource Tuning Workflow','body','Establish a baseline, identify the saturated resource, inspect active workload, review configuration and operating system evidence, test one controlled adjustment, measure its impact and retain rollback instructions. Avoid changing multiple unrelated variables simultaneously.'),
            jsonb_build_object('heading','17. Production Scenario: CPU and Memory Saturation','body','Scenario: application latency rises while CPU utilization and memory pressure increase. The DBA identifies a high-concurrency reporting workload, reviews statement summaries and per-session allocations, works with the application team to control workload concurrency and validates the result under representative traffic.'),
            jsonb_build_object('heading','18. DBA Resource Monitoring Checklist','body','Monitor CPU utilization, runnable tasks, load average, context switches, memory availability, swap activity, MySQL thread counts, connection levels, buffer pool sizing and per-session allocation risks. Correlate host metrics with SQL workload evidence and verify every tuning change against application performance.')
        ) AS content
    FROM target_module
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
    ld.module_id,
    ld.title,
    ld.slug,
    ld.summary,
    ld.content,
    ld.estimated_minutes,
    ld.difficulty,
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL Disk I/O, Storage Latency and InnoDB I/O Performance'::text AS title,
        'mysql-disk-io-storage-latency-innodb-io-performance'::text AS slug,
        'Diagnose MySQL storage bottlenecks, understand InnoDB I/O behavior, measure latency and tune production storage performance.'::text AS summary,
        'advanced'::text AS difficulty,
        110::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Disk I/O performance fundamentals','body','Disk I/O performance describes how quickly storage devices complete read and write operations. Database workloads depend on throughput, IOPS, latency and queue depth. A system may have high throughput but still suffer from slow individual requests. DBAs must evaluate these measurements together and distinguish storage limitations from CPU, memory, locking and query inefficiencies.'),
            jsonb_build_object('heading','2. IOPS, throughput and latency','body','IOPS measures completed input/output operations per second. Throughput measures bytes transferred per second. Latency measures the time required to complete an operation. Random small reads can be IOPS-sensitive, while large sequential operations can be throughput-sensitive. Transaction log synchronization can be particularly sensitive to write latency.'),
            jsonb_build_object('heading','3. MySQL storage I/O architecture','body','InnoDB uses the buffer pool to cache data and index pages. Reads that miss the buffer pool may require storage access. Dirty pages are written back through background flushing. Redo log writes support transaction durability, while undo data supports rollback and consistent reads. These different I/O paths have different performance characteristics.'),
            jsonb_build_object('heading','4. InnoDB data reads and writes','body','InnoDB reads pages into memory when required and modifies cached pages during transactions. Modified pages become dirty and are flushed later. Read-ahead can load pages expected to be needed by sequential workloads. Random access patterns, insufficient memory and excessive physical reads can increase storage pressure.'),
            jsonb_build_object('heading','5. Redo log I/O and commit latency','body','Redo records allow InnoDB to recover committed changes after a crash. Commit durability depends on redo log flushing and the innodb_flush_log_at_trx_commit setting. A value of 1 requests a redo log flush to durable storage at each transaction commit. Relaxed settings can improve throughput but may lose recent committed transactions after a failure.'),
            jsonb_build_object('heading','6. Doublewrite and storage protection','body','InnoDB doublewrite protects against partial page writes by writing page images to a separate area before final data-file placement. It adds I/O work but helps protect page integrity. Modern deployments should understand the storage guarantees and configuration of the deployed MySQL version before changing doublewrite behavior.'),
            jsonb_build_object('heading','7. InnoDB I/O diagnostic counters','body','Inspect InnoDB status and Performance Schema to understand read, write, flushing and pending I/O activity. SHOW ENGINE INNODB STATUS provides useful operational information. Performance Schema file summaries can help identify files with high wait time and operation counts. Interpret cumulative counters over a measured interval rather than treating totals as instantaneous rates.'),
            jsonb_build_object('heading','8. Inspecting file I/O activity','body','Use this query to review file-level I/O summaries: SELECT FILE_NAME, EVENT_NAME, COUNT_READ, SUM_NUMBER_OF_BYTES_READ, COUNT_WRITE, SUM_NUMBER_OF_BYTES_WRITE, SUM_TIMER_WAIT FROM performance_schema.file_summary_by_instance ORDER BY SUM_TIMER_WAIT DESC LIMIT 20; Confirm that the relevant Performance Schema instruments and consumers are enabled.'),
            jsonb_build_object('heading','9. Measuring I/O latency','body','File summary tables expose cumulative wait time and operation counts. Average wait can be estimated by dividing SUM_TIMER_WAIT by the relevant operation count, accounting for timer units. Compare measurements across intervals and correlate them with operating-system metrics. Averages can hide outliers, so use latency distributions where the platform provides them.'),
            jsonb_build_object('heading','10. Pending I/O and flushing pressure','body','Persistent pending reads or writes can indicate that storage cannot keep up with workload demand, although pending operations must be interpreted with workload volume and configuration. Review SHOW ENGINE INNODB STATUS for pending I/O and flushing information. Also inspect dirty page levels, checkpoint age, redo generation and storage latency.'),
            jsonb_build_object('heading','11. InnoDB I/O capacity settings','body','innodb_io_capacity and innodb_io_capacity_max influence background flushing behavior. They should reflect realistic storage capability and workload requirements. Excessively low values can allow dirty pages to accumulate, while excessive values can create unnecessary storage pressure. Validate changes under representative workload and monitor latency.'),
            jsonb_build_object('heading','12. Read-ahead and random I/O','body','InnoDB read-ahead attempts to fetch pages before queries request them. Linear read-ahead is associated with sequential access patterns, while random read-ahead behavior depends on configuration and version. Poorly matched read-ahead can increase unnecessary I/O. Evaluate read-ahead effectiveness using workload evidence before changing settings.'),
            jsonb_build_object('heading','13. Temporary files and sort I/O','body','Large sorts, temporary tables and intermediate query results can create additional disk activity when memory limits are exceeded. Investigate queries that create large internal temporary tables or spill work to disk. Improve query plans and indexes where appropriate rather than simply increasing memory settings without capacity analysis.'),
            jsonb_build_object('heading','14. Operating-system storage diagnostics','body','Use operating-system monitoring tools such as iostat, vmstat and platform-specific disk telemetry to inspect device utilization, queue depth, read/write throughput and latency. Tool availability and output vary by operating system. Correlate database timestamps with storage metrics to establish whether slow queries coincide with storage saturation.'),
            jsonb_build_object('heading','15. Cloud storage performance considerations','body','Cloud database storage may have provisioned IOPS, throughput limits, burst credits, volume classes and service-level caps. Review provider metrics for storage queue depth, latency, throughput and throttling. Understand whether performance scales with allocated capacity and whether a storage modification requires downtime or a service restart.'),
            jsonb_build_object('heading','16. Production I/O troubleshooting workflow','body','Start by identifying affected queries and the time window. Compare database file waits, InnoDB status, operating-system metrics and cloud storage telemetry. Determine whether the issue is random reads, sequential reads, redo writes, flushing, temporary files or storage throttling. Test one controlled change at a time and preserve a rollback plan.'),
            jsonb_build_object('heading','17. Practical DBA diagnostic exercise','body','A production application reports intermittent query latency. Performance Schema shows high file wait time, InnoDB reports pending writes, and storage telemetry shows elevated write latency. Identify whether redo log writes or data-file flushing are contributing. Compare transaction commit latency, dirty page behavior and device metrics. Recommend a measured remediation and define how improvement will be verified.'),
            jsonb_build_object('heading','18. Production best practices and verification','body','Establish storage baselines for IOPS, throughput and latency. Monitor data-file, redo-log and temporary-file activity separately where possible. Size storage for peak workload, not only average demand. Validate backup and recovery behavior after storage changes. Document configuration, expected behavior, rollback steps and post-change measurements. Never disable durability or integrity protections merely to hide an I/O bottleneck.')
        ) AS content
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
    sort_order,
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL Locking, Transactions, Deadlocks and Concurrency Tuning'::text AS title,
        'mysql-locking-transactions-deadlocks-concurrency-tuning'::text AS slug,
        'Understand InnoDB locking, transaction contention, deadlock investigation and production concurrency optimization.'::text AS summary,
        'advanced'::text AS difficulty,
        115::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Transaction concurrency fundamentals','body','Concurrency allows multiple transactions to execute at the same time. InnoDB coordinates concurrent access to shared data while maintaining isolation and consistency. High concurrency can improve throughput, but contention over the same rows, indexes or metadata can increase latency. DBAs must distinguish useful concurrency from excessive simultaneous work.'),
            jsonb_build_object('heading','2. InnoDB transaction lifecycle','body','A transaction begins, performs reads and writes, and commits or rolls back. Changes may acquire locks and generate undo and redo records. Long-running transactions can retain locks, delay cleanup and increase undo history. Monitor transaction age and application behavior when investigating concurrency problems.'),
            jsonb_build_object('heading','3. Row-level locking','body','InnoDB uses row-level locking for many transactional operations. Locks protect records and index ranges according to the access pattern and isolation level. Row-level locking allows unrelated transactions to proceed concurrently, but transactions accessing overlapping records may block one another.'),
            jsonb_build_object('heading','4. Record, gap and next-key locks','body','Record locks protect index records. Gap locks protect gaps between index records under applicable isolation and statement conditions. Next-key locks combine record and gap protection. These mechanisms help prevent certain phantom reads but can create unexpected contention when queries scan broad index ranges.'),
            jsonb_build_object('heading','5. Locking reads and SELECT FOR UPDATE','body','SELECT FOR UPDATE reads rows and acquires exclusive locks for rows it accesses. SELECT FOR SHARE acquires shared locks. These statements are useful for coordinated application workflows but can create contention if transactions hold locks for too long. Keep locking transactions short and access rows in a consistent order.'),
            jsonb_build_object('heading','6. Isolation levels and concurrency','body','InnoDB supports READ UNCOMMITTED, READ COMMITTED, REPEATABLE READ and SERIALIZABLE. Isolation level affects visibility and locking behavior. REPEATABLE READ is the common default in many MySQL deployments. Changing isolation levels can alter application correctness, so test transaction semantics before changing production settings.'),
            jsonb_build_object('heading','7. Lock waits and blocking transactions','body','A lock wait occurs when a transaction needs a lock held by another transaction. The waiting transaction may accumulate latency and eventually exceed innodb_lock_wait_timeout. Investigate both the waiting statement and the blocking transaction. The blocking transaction is often the actual source of the incident.'),
            jsonb_build_object('heading','8. Inspecting current lock waits','body','Use performance_schema.data_locks and performance_schema.data_lock_waits to investigate current InnoDB locks and waiting relationships. These tables provide lock and transaction context. Access and available columns can vary by MySQL version. Query the metadata carefully and avoid assuming a lock wait is a deadlock.'),
            jsonb_build_object('heading','9. Finding blocking sessions','body','The sys schema provides diagnostic views such as sys.innodb_lock_waits on supported MySQL versions. Review waiting transaction details, blocking transaction details and associated SQL where available. INFORMATION_SCHEMA.INNODB_TRX can also help identify active transactions and their age.'),
            jsonb_build_object('heading','10. Deadlock fundamentals','body','A deadlock occurs when transactions form a circular dependency in which each transaction waits for a resource held by another. InnoDB detects deadlocks and rolls back a victim transaction so other work can proceed. Applications must be prepared to retry transactions that fail because of deadlock detection.'),
            jsonb_build_object('heading','11. Deadlock investigation','body','Use SHOW ENGINE INNODB STATUS to inspect the latest detected deadlock. The output identifies transactions, statements, locks and the transaction selected as victim. For ongoing incident analysis, consider the innodb_print_all_deadlocks setting where supported and ensure logs are retained securely.'),
            jsonb_build_object('heading','12. Lock wait timeout versus deadlock','body','A lock wait timeout means a transaction waited longer than the configured limit for a lock. It does not necessarily indicate a circular dependency. A deadlock is a cycle detected by InnoDB. Error handling and recovery differ, so record the error code and transaction state before implementing application retries.'),
            jsonb_build_object('heading','13. Index design and lock footprint','body','Appropriate indexes help queries locate target rows efficiently and can reduce the number of records and ranges examined. Missing or unsuitable indexes may cause broader scans and larger locking footprints. Review execution plans and predicates before changing isolation or timeout settings to address lock contention.'),
            jsonb_build_object('heading','14. Transaction design and application behavior','body','Keep transactions short, avoid user interaction while transactions remain open, and commit promptly after required work. Access shared tables and rows in a consistent order across application workflows. Avoid unnecessary locking reads and ensure error handling reliably rolls back or closes failed transactions.'),
            jsonb_build_object('heading','15. Monitoring concurrency and contention','body','Track active transactions, lock waits, deadlocks, transaction duration and connection activity. Performance Schema transaction and statement events can provide workload context. Compare metrics across time intervals and correlate spikes with deployments, scheduled jobs and application traffic.'),
            jsonb_build_object('heading','16. Production lock incident workflow','body','Identify the affected query and waiting session. Find the blocking transaction and inspect its age, SQL and application owner. Determine whether the issue is a long transaction, missing index, inconsistent access order or excessive workload. Coordinate carefully before terminating a session because rollback can itself consume time and resources.'),
            jsonb_build_object('heading','17. Practical DBA diagnostic exercise','body','An application reports intermittent order-update failures. Several sessions are waiting on row locks and deadlock messages appear in the error log. Inspect the deadlock report, identify the statements and compare their row access order. Propose an index or transaction-order improvement and define safe application retry behavior.'),
            jsonb_build_object('heading','18. Production best practices and verification','body','Monitor lock waits and deadlocks continuously. Keep transactions short, use suitable indexes and maintain consistent row access order. Test retry logic and transaction isolation changes in a representative environment. Verify improvements using reduced lock wait duration, deadlock frequency and application latency. Preserve correctness rather than eliminating locks at the expense of data integrity.')
        ) AS content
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
    sort_order,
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL Query Optimization, SQL Rewriting and Advanced Tuning'::text AS title,
        'mysql-query-optimization-sql-rewriting-advanced-tuning'::text AS slug,
        'Master advanced MySQL query optimization, execution-plan interpretation, SQL rewriting and production tuning techniques.'::text AS summary,
        'advanced'::text AS difficulty,
        120::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Query optimization fundamentals','body','Query optimization aims to reduce execution time, resource consumption and unnecessary database work while preserving correct results. MySQL evaluates possible access paths, join strategies and other execution choices. DBAs should begin with workload evidence and execution plans instead of applying random configuration changes.'),
            jsonb_build_object('heading','2. SQL statement lifecycle','body','A SQL statement is parsed, validated, optimized and executed. The optimizer uses metadata and statistics to estimate costs and select an execution plan. Execution performance depends on query structure, indexes, data distribution, available memory, concurrency and storage behavior.'),
            jsonb_build_object('heading','3. EXPLAIN execution plans','body','EXPLAIN displays how MySQL intends to execute a statement. Review access type, possible keys, selected key, estimated rows, filtered percentage and additional information. Actual output differs by statement and MySQL version. Use plans to identify full scans, poor join order and inefficient access paths.'),
            jsonb_build_object('heading','4. EXPLAIN ANALYZE','body','EXPLAIN ANALYZE executes a statement and reports actual execution measurements alongside plan information on supported MySQL versions. It is available from MySQL 8.0.18. Because it executes the statement, use special care with statements that modify data or queries that are expensive in production.'),
            jsonb_build_object('heading','5. Access methods and index selection','body','MySQL may choose full table scans, index lookups, range scans, index condition pushdown and other access methods. The best method depends on selectivity, table size, index structure and estimated cost. A full scan is not automatically wrong when a query needs a large proportion of a table.'),
            jsonb_build_object('heading','6. Composite index optimization','body','Composite indexes contain multiple columns in a defined order. Their usefulness depends on the leftmost prefix and the predicates used by the query. Place columns according to workload patterns and selectivity considerations, then verify with EXPLAIN. Avoid creating overlapping indexes without measurable benefit.'),
            jsonb_build_object('heading','7. Sargable predicates and SQL rewriting','body','Sargable predicates allow efficient index access. Applying functions or transformations to indexed columns can prevent efficient use of ordinary indexes in some query patterns. Rewrite predicates where appropriate so indexed values can be compared directly. Validate semantics, data types and execution plans after each rewrite.'),
            jsonb_build_object('heading','8. Join optimization','body','Join performance depends on join order, join conditions, indexes and row estimates. Ensure join columns have compatible data types and suitable indexes. Review EXPLAIN output for unexpectedly large intermediate results, repeated lookups and inefficient access methods.'),
            jsonb_build_object('heading','9. Subqueries, EXISTS and derived tables','body','Subqueries can be transformed by the optimizer through semijoin strategies, materialization and other techniques. EXISTS can be effective for existence checks, while joins may be better for other result requirements. Do not assume one SQL form is always faster. Compare plans and measured execution behavior.'),
            jsonb_build_object('heading','10. Sorting, grouping and temporary tables','body','ORDER BY and GROUP BY operations may require sorting or temporary structures. Suitable indexes can sometimes reduce this work. Large intermediate results can consume memory and spill to disk. Review execution-plan details and temporary-table metrics to identify expensive operations.'),
            jsonb_build_object('heading','11. Cardinality and optimizer statistics','body','The optimizer estimates how many rows match predicates using table and index statistics. Stale or inaccurate estimates can result in poor plans. ANALYZE TABLE refreshes table statistics, but its effect should be evaluated against workload behavior. Histograms can improve estimates for selected columns on supported versions.'),
            jsonb_build_object('heading','12. Optimizer hints and switches','body','MySQL provides optimizer hints and optimizer switches for influencing selected execution decisions. Hints should be used only when a repeatable issue is understood and the chosen behavior is validated. They can become harmful when data distribution or workload changes. Document the reason and monitor plan stability.'),
            jsonb_build_object('heading','13. Query cache and prepared statements','body','The MySQL query cache was removed in MySQL 8.0, so it should not be recommended as a tuning feature for modern MySQL 8 deployments. Prepared statements can reduce repeated parsing overhead and improve safe parameter handling, but they do not guarantee a better execution plan for every workload.'),
            jsonb_build_object('heading','14. Query plan regression and stability','body','A query can become slower after data growth, statistics changes, index changes, upgrades or configuration changes. Capture representative plans and performance baselines for critical SQL. Use controlled testing and supported plan-management capabilities where available. Validate behavior after every major release or schema change.'),
            jsonb_build_object('heading','15. Workload-level query optimization','body','Prioritize queries by total resource consumption, execution frequency, average latency and business impact. A moderately slow query executed thousands of times may matter more than a rare expensive query. Use digest-level summaries and slow query analysis to identify the highest-value optimization targets.'),
            jsonb_build_object('heading','16. Production query tuning workflow','body','Capture the exact SQL, parameters, execution plan and relevant workload context. Establish a baseline, identify the dominant cost and formulate one change. Test correctness and performance with representative data. Compare latency, rows examined, rows returned and resource consumption before deploying gradually.'),
            jsonb_build_object('heading','17. Practical DBA optimization exercise','body','A reporting query takes several seconds and examines a large number of rows. EXPLAIN shows a broad scan and an expensive sort. Review filter predicates, join conditions, ordering and existing indexes. Propose a SQL rewrite or composite index, compare the new execution plan and measure performance with representative data.'),
            jsonb_build_object('heading','18. Production best practices and verification','body','Optimize based on evidence, not assumptions. Preserve query correctness and application compatibility. Avoid excessive indexes, unnecessary hints and unsafe production experiments. Maintain baselines for critical SQL, review plans after upgrades and verify improvements through repeatable measurements. Document changes and rollback options.')
        ) AS content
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
    sort_order,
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL Production Performance Troubleshooting and Optimization Runbooks'::text AS title,
        'mysql-production-performance-troubleshooting-optimization-runbooks'::text AS slug,
        'Learn structured production performance incident response, root cause analysis, optimization runbooks and post-incident verification for MySQL.'::text AS summary,
        'advanced'::text AS difficulty,
        120::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Production performance incident fundamentals','body','A production performance incident occurs when database behavior violates expected service levels or affects application availability. Symptoms may include slow queries, high connection usage, CPU saturation, storage latency, lock waits or replication lag. The DBA must assess impact, stabilize the system and preserve evidence before making changes.'),
            jsonb_build_object('heading','2. Incident severity and business impact','body','Classify incidents according to affected services, users, transaction volume and business consequences. Determine whether the issue is isolated or widespread. Record the start time, affected applications, error rates and service-level objectives. Prioritize restoration of critical business operations while keeping stakeholders informed.'),
            jsonb_build_object('heading','3. Initial performance triage','body','Capture current CPU, memory, storage latency, network activity, connection count and query latency. Review SHOW FULL PROCESSLIST, relevant Performance Schema summaries and MySQL error logs. Compare the current state with a known healthy baseline. Avoid assuming that the highest resource metric is automatically the root cause.'),
            jsonb_build_object('heading','4. High CPU troubleshooting runbook','body','When CPU usage is elevated, identify expensive statements, execution frequency and concurrency. Review statement digest summaries and slow query information. Inspect execution plans for excessive scans, joins, sorting and repeated work. Check whether recent application deployments or scheduled jobs changed workload volume.'),
            jsonb_build_object('heading','5. High memory troubleshooting runbook','body','Review global memory allocation, buffer pool sizing, connection count and per-session memory usage. Investigate unusually large sorts, joins and temporary operations. Do not multiply every per-session buffer by max_connections as though all sessions allocate every buffer simultaneously. Estimate realistic peak consumption and maintain operating-system headroom.'),
            jsonb_build_object('heading','6. High disk I/O troubleshooting runbook','body','Review Performance Schema file waits, InnoDB status, dirty pages, redo activity and storage telemetry. Determine whether the workload is dominated by random reads, writes, log synchronization or temporary files. Check cloud storage throttling and device latency. Address the underlying workload or storage limitation rather than blindly increasing I/O settings.'),
            jsonb_build_object('heading','7. Lock contention and deadlock incident response','body','Identify waiting and blocking transactions through Performance Schema lock tables and sys views where available. Inspect transaction age and statements. For deadlocks, capture SHOW ENGINE INNODB STATUS output. Coordinate session termination carefully, and validate application retry behavior before considering the incident resolved.'),
            jsonb_build_object('heading','8. Connection saturation troubleshooting','body','Review current and peak connections, connection errors, thread activity and application connection-pool behavior. Look for connection leaks, idle transactions and excessive connection creation. Increase max_connections only after assessing memory capacity and application demand. Connection pooling and sensible timeouts are often more effective long-term solutions.'),
            jsonb_build_object('heading','9. Replication lag and performance interaction','body','Replication lag can result from heavy source writes, slow replica storage, inefficient replica queries or limited apply parallelism. Inspect replica status and replication worker activity using commands supported by the installed version. Separate source workload problems from replica apply bottlenecks and confirm data consistency after remediation.'),
            jsonb_build_object('heading','10. Query regression investigation','body','Compare the affected SQL with previously captured plans and performance baselines. Check statistics, index changes, data growth, schema modifications and application releases. Use EXPLAIN and carefully selected EXPLAIN ANALYZE tests in a safe environment. Avoid expensive diagnostic executions on already overloaded production systems.'),
            jsonb_build_object('heading','11. Emergency stabilization and mitigation','body','Possible mitigations include pausing a nonessential batch job, reducing application concurrency, routing read traffic appropriately or temporarily disabling a newly introduced workload. Every action must be assessed for data correctness, availability and recovery impact. Record the original state and obtain appropriate operational approval.'),
            jsonb_build_object('heading','12. Controlled performance remediation','body','After stabilization, identify the dominant bottleneck and propose a targeted correction. Examples include adding a justified index, correcting SQL, shortening transactions, adjusting connection pools or changing storage capacity. Test the proposed change, define success metrics and maintain a rollback plan before production deployment.'),
            jsonb_build_object('heading','13. Performance baseline and capacity comparison','body','Maintain historical baselines for throughput, latency, CPU, memory, connections, I/O and replication. Compare incident measurements with normal periods and known peak workloads. Baselines help distinguish an actual regression from expected demand growth. Revisit thresholds as application usage and data volume change.'),
            jsonb_build_object('heading','14. Post-change verification','body','Verify that the original symptoms have improved and no new bottleneck has appeared. Compare query latency, resource usage, error rates, lock waits and replication behavior with the baseline. Confirm application functionality and data correctness. Continue monitoring long enough to cover representative traffic patterns.'),
            jsonb_build_object('heading','15. Root cause analysis and incident documentation','body','Document the timeline, impact, detection method, technical evidence, root cause, contributing factors, mitigation and permanent fix. Separate the trigger from deeper systemic weaknesses. Include the exact commands and observations needed to reproduce the diagnosis while protecting credentials and sensitive production data.'),
            jsonb_build_object('heading','16. Preventive monitoring and alerting','body','Create actionable alerts for sustained latency, connection saturation, storage pressure, replication lag, deadlocks and resource exhaustion. Tune thresholds to avoid excessive noise. Alerts should identify the affected database, time window, metric and recommended first diagnostic step. Review alert effectiveness after incidents.'),
            jsonb_build_object('heading','17. Practical production incident exercise','body','A business application experiences a sudden increase in transaction latency during a scheduled reporting workload. CPU is elevated, storage latency rises and several sessions are blocked. Build an incident timeline, identify the highest-impact workload, inspect execution plans and lock waits, propose a safe mitigation and define measurable recovery criteria.'),
            jsonb_build_object('heading','18. Production DBA performance runbook','body','A complete performance runbook should include incident classification, initial evidence collection, resource triage, query and lock investigation, mitigation options, change approval, rollback instructions and post-change verification. Keep procedures version-aware and test them regularly. Use lessons from each incident to improve capacity planning, monitoring, application design and operational readiness.')
        ) AS content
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
    sort_order,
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);
