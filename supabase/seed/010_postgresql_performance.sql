
-- DBAverse
-- Part 3F - Chunk 1 (Corrected)
-- PostgreSQL Performance Monitoring and pg_stat_activity

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Performance Monitoring and pg_stat_activity' AS title,
        'postgresql-performance-monitoring-pg-stat-activity' AS slug,
        'Learn how PostgreSQL DBAs establish performance baselines, inspect sessions, identify long-running queries, understand wait events and diagnose connection-related performance issues.' AS summary,
        'beginner' AS difficulty,
        45 AS estimated_minutes,
        1 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Why PostgreSQL performance monitoring matters',
                'body', 'Performance monitoring helps DBAs identify problems before they become outages. Important indicators include query latency, throughput, active connections, CPU utilization, memory pressure, disk capacity, I/O latency, locks, checkpoints, WAL generation and replication lag. PostgreSQL exposes internal activity through system views and statistics collectors. Operating-system and cloud monitoring provide additional information that PostgreSQL alone cannot supply.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Establish a performance baseline',
                'body', 'A baseline describes normal database behaviour during representative workloads. Record normal and peak connection counts, query response times, transaction rates, CPU and memory consumption, disk activity, cache behaviour, database size and checkpoint activity. Compare current measurements with historical values and application expectations. A sudden change from normal workload behaviour can be more useful than an isolated high metric.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '3. Identify the PostgreSQL server version',
                'command', 'SELECT version();\n\nSHOW server_version;\nSHOW server_version_num;',
                'explanation', 'Confirm the PostgreSQL version before using version-specific monitoring columns or features. Managed database providers may restrict some operating-system-level visibility.',
                'expected_result', 'The queries return the PostgreSQL version and numeric version identifier.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '4. Inspect current database activity',
                'command', 'SELECT\n    pid,\n    usename,\n    datname,\n    application_name,\n    client_addr,\n    state,\n    wait_event_type,\n    wait_event,\n    query_start,\n    now() - query_start AS query_duration,\n    LEFT(query, 200) AS query_text\nFROM pg_stat_activity\nWHERE pid <> pg_backend_pid()\nORDER BY query_start NULLS LAST;',
                'explanation', 'pg_stat_activity provides one row per server process. The state column indicates whether a session is active, idle, idle in transaction or in another state. Wait event columns help identify whether a backend is waiting for a lock, I/O or another resource. Query text visibility depends on permissions.',
                'expected_result', 'A list of database sessions with their users, databases, states, query start times and wait information.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '5. Find long-running active queries',
                'command', 'SELECT\n    pid,\n    usename,\n    datname,\n    now() - query_start AS duration,\n    wait_event_type,\n    wait_event,\n    LEFT(query, 300) AS query_text\nFROM pg_stat_activity\nWHERE state = ''active''\n  AND query_start IS NOT NULL\n  AND pid <> pg_backend_pid()\nORDER BY duration DESC;',
                'explanation', 'This query helps identify active statements that have been running for a long time. A long-running query is not automatically a problem. Reporting queries, maintenance jobs and bulk operations may legitimately take longer. Compare duration with normal workload and business impact.',
                'expected_result', 'Active sessions ordered from longest-running to shortest-running.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '6. Identify idle and idle-in-transaction sessions',
                'command', 'SELECT\n    pid,\n    usename,\n    datname,\n    application_name,\n    state,\n    now() - state_change AS time_in_state,\n    now() - xact_start AS transaction_age,\n    LEFT(query, 200) AS last_query\nFROM pg_stat_activity\nWHERE state IN (''idle'', ''idle in transaction'')\nORDER BY state_change;',
                'explanation', 'Idle sessions are connected but not currently executing a statement. Idle-in-transaction sessions are more concerning because an open transaction can retain locks and prevent vacuum from cleaning up dead tuples. Investigate application connection handling and transaction boundaries before taking action.',
                'expected_result', 'Idle sessions and idle-in-transaction sessions with their state duration and transaction age.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '7. Check connection usage',
                'command', 'SELECT\n    current_setting(''max_connections'')::int AS max_connections,\n    COUNT(*) AS current_connections,\n    COUNT(*) FILTER (WHERE state = ''active'') AS active_connections,\n    COUNT(*) FILTER (WHERE state = ''idle'') AS idle_connections,\n    COUNT(*) FILTER (WHERE state = ''idle in transaction'') AS idle_in_transaction\nFROM pg_stat_activity;',
                'explanation', 'This provides a connection usage snapshot. Compare current connections with max_connections and leave room for administrative and reserved connections. Connection pools can reduce connection overhead, but pool sizes must be planned across all application instances.',
                'expected_result', 'One summary row containing configured connection capacity and current session counts.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '8. Understand PostgreSQL wait events',
                'body', 'A backend may be active but waiting for a resource. wait_event_type categorizes the wait, while wait_event identifies the specific event. Common categories include Lock, IO, LWLock, BufferPin and Client. A lock wait may indicate transaction contention. I/O waits may indicate storage pressure. Interpret wait events together with query duration, application behaviour and system metrics.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '9. Summarize sessions by state and wait category',
                'command', 'SELECT\n    COALESCE(state, ''unknown'') AS session_state,\n    COALESCE(wait_event_type, ''not waiting'') AS wait_category,\n    COUNT(*) AS session_count\nFROM pg_stat_activity\nGROUP BY state, wait_event_type\nORDER BY session_count DESC;',
                'explanation', 'This groups sessions by their current state and wait category. It is a quick overview for spotting unusual concentrations of active, idle or waiting sessions.',
                'expected_result', 'A grouped summary of session states and wait categories.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '10. Production scenario: application reports slow database response',
                'symptoms', 'Application users report slow response times. Some requests time out, but the database server is still reachable.',
                'diagnosis', 'Check pg_stat_activity for long-running queries, wait events and idle-in-transaction sessions. Check whether connections are close to max_connections. Compare query duration and active session counts with the normal baseline. Review CPU, memory, disk I/O and application connection-pool metrics.',
                'possible_root_causes', 'Possible causes include slow SQL, lock contention, connection exhaustion, storage latency, resource saturation or an application holding transactions open.',
                'resolution', 'Address the identified cause. Optimize expensive SQL, resolve the responsible transaction safely, correct application transaction handling, or adjust connection-pool settings after capacity analysis.',
                'verification', 'Confirm that query latency and connection usage return to expected ranges. Check that wait events and application timeouts reduce.',
                'prevention', 'Create monitoring thresholds, review slow-query trends, establish connection-pool limits and regularly inspect long-running transactions.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '11. Hands-on DBA exercise',
                'tasks', jsonb_build_array(
                    'Run SELECT version() and record the PostgreSQL version.',
                    'Inspect pg_stat_activity and identify your own session.',
                    'Group sessions by state and wait category.',
                    'Find active queries and sort them by duration.',
                    'Check current connection usage against max_connections.',
                    'Identify whether any idle-in-transaction sessions exist.'
                ),
                'success_criteria', 'You can explain the difference between active, idle and idle-in-transaction sessions, and interpret basic wait-event information.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '12. DBA interview questions',
                'questions', jsonb_build_array(
                    jsonb_build_object(
                        'question', 'What is pg_stat_activity?',
                        'answer', 'It is a PostgreSQL system view that exposes information about current server processes, including database sessions, query activity, state and wait events.'
                    ),
                    jsonb_build_object(
                        'question', 'What is the difference between active and idle sessions?',
                        'answer', 'An active session is executing a query. An idle session is connected but waiting for the client to send its next command.'
                    ),
                    jsonb_build_object(
                        'question', 'Why are idle-in-transaction sessions dangerous?',
                        'answer', 'They leave transactions open, potentially retaining locks and preventing vacuum from removing dead tuples that are still potentially visible to the transaction.'
                    ),
                    jsonb_build_object(
                        'question', 'Does a long-running query always indicate a performance problem?',
                        'answer', 'No. Its duration must be evaluated against workload expectations, resource consumption, wait events and application impact.'
                    ),
                    jsonb_build_object(
                        'question', 'What is the difference between wait_event_type and wait_event?',
                        'answer', 'wait_event_type identifies the broad category of a wait, while wait_event identifies the specific event within that category.'
                    ),
                    jsonb_build_object(
                        'question', 'What should a DBA check when connections are exhausted?',
                        'answer', 'Inspect pg_stat_activity, connection states, application pool settings, idle transactions and connection limits before deciding on corrective action.'
                    )
                )
            )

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
    ld.sort_order,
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
JOIN public.learning_modules lm
  ON lm.id = l.module_id
JOIN public.learning_paths lp
  ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-performance-monitoring-pg-stat-activity';


-- DBAverse
-- Part 3F - Chunk 2
-- EXPLAIN, EXPLAIN ANALYZE and Query Optimization

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL EXPLAIN, EXPLAIN ANALYZE and Query Optimization' AS title,
        'postgresql-explain-query-optimization' AS slug,
        'Understand PostgreSQL execution plans, sequential scans, index scans, join strategies, cost estimates and practical SQL optimization techniques used by production DBAs.' AS summary,
        'intermediate' AS difficulty,
        55 AS estimated_minutes,
        2 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. What is a PostgreSQL execution plan?',
                'body', 'An execution plan describes how PostgreSQL intends to execute a SQL statement. The planner evaluates available access paths, indexes, join methods, statistics and estimated costs to select a plan. A plan is represented as a tree of operations. Each node performs work and may consume rows from child nodes. DBAs use execution plans to understand expensive queries, identify inefficient access paths and investigate performance regressions.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Understanding EXPLAIN',
                'body', 'EXPLAIN displays the execution plan selected by PostgreSQL without executing the statement. It shows estimated startup cost, total cost, estimated rows and estimated row width. Cost is an internal planner estimate, not elapsed time in milliseconds. Estimated rows are particularly important because inaccurate cardinality estimates can result in poor join choices and access paths.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '3. Basic EXPLAIN example',
                'command', 'EXPLAIN\nSELECT *\nFROM pg_database\nWHERE datname = ''postgres'';',
                'explanation', 'This displays the planned execution strategy for a simple catalog query. The actual plan can differ between PostgreSQL versions and database environments.',
                'expected_result', 'A plan tree showing an access method and estimated cost and row information.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '4. Understand execution plan fields',
                'body', 'Startup cost estimates the work required before a node can return its first row. Total cost estimates the work required to complete the node. Rows represents estimated output rows. Width represents estimated average row size in bytes. Actual plans may also show actual time, actual rows and loops. Always interpret node values in context. A child node may execute multiple times when its parent uses a nested loop.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '5. Sequential scan versus index scan',
                'body', 'A sequential scan reads table pages and checks rows against a filter. An index scan uses an index to locate matching rows and may then fetch corresponding table rows. A sequential scan is not automatically bad: it can be cheaper for small tables or queries returning a large percentage of rows. Index scans are often beneficial for selective conditions, but random heap access can make them expensive for large result sets.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '6. Inspect available indexes on a table',
                'command', 'SELECT\n    schemaname,\n    tablename,\n    indexname,\n    indexdef\nFROM pg_indexes\nWHERE schemaname NOT IN (''pg_catalog'', ''information_schema'')\nORDER BY schemaname, tablename, indexname;',
                'explanation', 'pg_indexes provides index definitions visible to the current user. Review the indexed columns, index methods and uniqueness before deciding whether a query needs a new index.',
                'expected_result', 'A list of visible index definitions in user schemas.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '7. PostgreSQL join strategies',
                'body', 'PostgreSQL commonly uses nested loop, hash join and merge join strategies. Nested loops are useful when the outer input is small and the inner side can be accessed efficiently. Hash joins build a hash table from one input and probe it using the other. Merge joins process suitably ordered inputs. The best method depends on estimated row counts, available ordering, memory and data distribution. Do not force a join strategy before understanding the plan.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '8. Read join plans',
                'command', 'EXPLAIN\nSELECT\n    d.datname,\n    r.rolname\nFROM pg_database d\nCROSS JOIN pg_roles r\nWHERE d.datname = ''postgres''\n  AND r.rolname = current_user;',
                'explanation', 'This small example allows you to inspect a plan involving multiple relations. The chosen strategy depends on PostgreSQL version, statistics and planner estimates.',
                'expected_result', 'An execution plan showing the operations selected for the query.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '9. EXPLAIN ANALYZE: estimated versus actual execution',
                'body', 'EXPLAIN ANALYZE executes the statement and reports actual execution information alongside planner estimates. Important fields include actual time, actual rows, loops and execution time. Compare estimated rows with actual rows to identify cardinality estimation problems. Remember that EXPLAIN ANALYZE executes the query: do not blindly run it against expensive production statements or modifying SQL. For modifying statements, execution can change production data.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '10. Safe EXPLAIN ANALYZE example',
                'command', 'EXPLAIN (ANALYZE, BUFFERS)\nSELECT\n    datname,\n    pg_database_size(datname) AS database_size_bytes\nFROM pg_database\nWHERE datallowconn = true;',
                'explanation', 'This read-only query demonstrates actual execution timing and buffer reporting. BUFFERS provides information about shared, local and temporary buffer activity. The query still executes, so use representative and appropriately scoped statements when investigating production systems.',
                'expected_result', 'An execution plan with actual timing, actual rows and buffer information.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '11. Understand buffer statistics',
                'body', 'Buffer statistics help explain how a query interacts with PostgreSQL shared buffers and temporary storage. Shared hit indicates that a required block was found in shared buffers. Shared read indicates that PostgreSQL had to read a block into shared buffers. A shared read does not necessarily mean a physical disk read because the operating system cache may satisfy the request. Temporary block activity can indicate operations spilling to temporary storage.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '12. Refresh table statistics',
                'command', 'ANALYZE public.your_table_name;',
                'explanation', 'Replace your_table_name with a real table you are authorized to analyze. ANALYZE collects statistics used by the planner to estimate row counts and data distribution. On production systems, consider workload impact and maintenance scheduling. PostgreSQL autovacuum normally performs automatic analysis as well.',
                'expected_result', 'ANALYZE completes and refreshes planner statistics for the specified table.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '13. Production scenario: query becomes slower after data growth',
                'symptoms', 'An application query that previously completed quickly now takes significantly longer as the table grows.',
                'diagnosis', 'Capture EXPLAIN output first. In a controlled environment, compare it with EXPLAIN ANALYZE. Inspect estimated versus actual rows, scan type, join method, filter conditions, buffer activity and execution loops. Check whether statistics are stale and whether the query returns more rows than before.',
                'possible_root_causes', 'Possible causes include missing or unsuitable indexes, stale statistics, data skew, inefficient joins, non-selective filters, unnecessary columns or a changed data distribution.',
                'resolution', 'Update statistics where appropriate, rewrite inefficient SQL, review existing indexes and test any proposed index using representative data. Validate improvements using execution plans and application-level latency.',
                'verification', 'Confirm that the optimized query returns the same correct results and performs consistently better under representative workload conditions.',
                'prevention', 'Monitor query latency, maintain statistics, review plan changes and test query performance after significant data growth or application releases.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '14. Practical SQL optimization principles',
                'body', 'Avoid SELECT * when the application needs only a few columns. Filter rows as early as practical. Use suitable predicates and data types. Avoid unnecessary casts or expressions on indexed columns when they prevent efficient index use. Review correlated subqueries and repeated operations. Avoid adding indexes without measuring their read benefit and write overhead. Optimize for real workload behaviour rather than an isolated test query.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '15. Hands-on DBA exercise',
                'tasks', jsonb_build_array(
                    'Run EXPLAIN on a read-only query against pg_database.',
                    'Identify startup cost, total cost and estimated rows.',
                    'Inspect available indexes using pg_indexes.',
                    'Run EXPLAIN (ANALYZE, BUFFERS) on a safe read-only query.',
                    'Identify actual rows, execution time and buffer information.',
                    'Explain why estimated rows can differ from actual rows.',
                    'Compare sequential scan and index scan behaviour conceptually.'
                ),
                'success_criteria', 'You can read a basic PostgreSQL execution plan and explain the difference between planner estimates and actual execution measurements.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '16. DBA interview questions',
                'questions', jsonb_build_array(
                    jsonb_build_object(
                        'question', 'What is the difference between EXPLAIN and EXPLAIN ANALYZE?',
                        'answer', 'EXPLAIN displays the planned execution strategy without executing the statement. EXPLAIN ANALYZE executes the statement and reports actual execution measurements.'
                    ),
                    jsonb_build_object(
                        'question', 'Does a sequential scan always indicate poor performance?',
                        'answer', 'No. Sequential scans can be efficient for small tables or queries returning a large percentage of table rows.'
                    ),
                    jsonb_build_object(
                        'question', 'What does the cost in an execution plan represent?',
                        'answer', 'It is an internal planner estimate of execution work, not elapsed time in milliseconds.'
                    ),
                    jsonb_build_object(
                        'question', 'What is a hash join?',
                        'answer', 'A hash join builds a hash table from one input and uses it to find matching rows from another input.'
                    ),
                    jsonb_build_object(
                        'question', 'Why should actual rows be compared with estimated rows?',
                        'answer', 'Large differences can indicate inaccurate statistics or data distribution assumptions and may lead to poor execution plan choices.'
                    ),
                    jsonb_build_object(
                        'question', 'What is the purpose of ANALYZE?',
                        'answer', 'ANALYZE collects table statistics that the PostgreSQL query planner uses to estimate data distribution and choose execution plans.'
                    ),
                    jsonb_build_object(
                        'question', 'Why should EXPLAIN ANALYZE be used carefully in production?',
                        'answer', 'It executes the statement. Expensive queries can consume significant resources, and modifying statements can change production data.'
                    )
                )
            )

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
    ld.sort_order,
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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-explain-query-optimization';



-- DBAverse
-- Part 3F - Chunk 3
-- PostgreSQL Index Optimization, Locks and Deadlocks

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Index Optimization, Locks and Deadlocks' AS title,
        'postgresql-index-optimization-locks-deadlocks' AS slug,
        'Master PostgreSQL index selection, index usage monitoring, index maintenance, lock monitoring, blocking transactions and deadlock troubleshooting in production environments.' AS summary,
        'advanced' AS difficulty,
        60 AS estimated_minutes,
        3 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Why indexes matter',
                'body', 'Indexes help PostgreSQL locate rows without scanning every table page. They can improve filtering, joins, ordering and uniqueness enforcement. However, indexes consume storage and add overhead to INSERT, UPDATE and DELETE operations. Every additional index must be maintained when relevant table data changes. Index design should be based on real query patterns, selectivity, data distribution and workload requirements.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. PostgreSQL index types',
                'body', 'B-tree is the default index type and supports equality, range comparisons and ordered retrieval. Hash indexes support equality comparisons. GIN indexes are useful for composite values such as arrays, JSONB and full-text search. GiST provides extensible indexing for geometric and other specialized data types. BRIN summarizes physically correlated data ranges and can be effective for very large tables where values correlate with physical row order. Choose an index type based on operators and workload requirements.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '3. Inspect existing index definitions',
                'command', 'SELECT\n    schemaname,\n    tablename,\n    indexname,\n    indexdef\nFROM pg_indexes\nWHERE schemaname = ''public''\nORDER BY tablename, indexname;',
                'explanation', 'Review the indexes defined on public schema tables. Check indexed columns, index method, uniqueness and partial index predicates. Avoid creating duplicate or overlapping indexes without a clear reason.',
                'expected_result', 'Index definitions for tables in the public schema.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '4. Composite and partial indexes',
                'body', 'A composite index contains multiple columns. For a B-tree index on columns (a, b, c), queries using the leading columns generally have the strongest opportunity to benefit. A partial index stores entries only for rows satisfying its predicate and can reduce index size when queries consistently target a subset of data. Expression indexes store the result of an expression and can support queries that use that expression. Validate all designs against actual application queries.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '5. Inspect index usage statistics',
                'command', 'SELECT\n    schemaname,\n    relname AS table_name,\n    indexrelname AS index_name,\n    idx_scan,\n    idx_tup_read,\n    idx_tup_fetch\nFROM pg_stat_user_indexes\nORDER BY idx_scan ASC, schemaname, relname;',
                'explanation', 'These statistics provide information about index scans and tuples read or fetched. A low idx_scan count does not prove an index is unused. Consider statistics reset time, workload cycles, constraints, uniqueness requirements and queries that run infrequently before proposing removal.',
                'expected_result', 'User index statistics ordered by scan count.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '6. Identify large indexes',
                'command', 'SELECT\n    schemaname,\n    relname AS table_name,\n    indexrelname AS index_name,\n    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size\nFROM pg_stat_user_indexes\nORDER BY pg_relation_size(indexrelid) DESC;',
                'explanation', 'This helps identify indexes consuming significant storage. Large indexes are not necessarily inefficient. Compare size with query importance, table size, index definition and write overhead.',
                'expected_result', 'User indexes ordered by physical size.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '7. Safe index creation and maintenance',
                'body', 'CREATE INDEX builds an index but can block concurrent writes while building. CREATE INDEX CONCURRENTLY reduces blocking of normal writes, but takes longer, performs additional work and cannot execute inside a transaction block. A failed concurrent build may leave an invalid index that requires investigation. REINDEX rebuilds an index and should be planned according to locking, availability and storage requirements. Never remove production indexes based only on a single statistics snapshot.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '8. Example of concurrent index creation',
                'command', 'CREATE INDEX CONCURRENTLY idx_example_created_at\nON public.example_table (created_at);',
                'explanation', 'This is an illustrative command only. Replace the table and column with verified application objects. Run CREATE INDEX CONCURRENTLY as a standalone statement outside an explicit transaction block. Confirm the index does not already exist and assess disk capacity before execution.',
                'expected_result', 'A valid index is created while allowing normal reads and writes to continue, subject to operational impact.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '9. Inspect invalid indexes',
                'command', 'SELECT\n    n.nspname AS schema_name,\n    t.relname AS table_name,\n    i.relname AS index_name,\n    x.indisvalid,\n    x.indisready\nFROM pg_index x\nJOIN pg_class i ON i.oid = x.indexrelid\nJOIN pg_class t ON t.oid = x.indrelid\nJOIN pg_namespace n ON n.oid = t.relnamespace\nWHERE NOT x.indisvalid\n   OR NOT x.indisready;',
                'explanation', 'An invalid index may remain after an unsuccessful concurrent index build. Investigate the cause and dependencies before attempting cleanup or rebuilding.',
                'expected_result', 'Rows describing indexes that are not valid or ready. An empty result indicates none were found.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '10. Understanding PostgreSQL locks',
                'body', 'PostgreSQL uses locks to maintain transaction consistency and protect database objects. Table-level locks control access to relations, while row-level locks coordinate concurrent modifications to individual rows. Many lock modes are compatible, but conflicting operations may wait. A waiting transaction can increase application latency and create a chain of blocked sessions.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '11. Inspect current locks',
                'command', 'SELECT\n    a.pid,\n    a.usename,\n    a.datname,\n    a.state,\n    l.locktype,\n    l.mode,\n    l.granted,\n    l.relation::regclass AS relation_name,\n    now() - a.query_start AS query_duration,\n    LEFT(a.query, 200) AS query_text\nFROM pg_locks l\nLEFT JOIN pg_stat_activity a\n    ON a.pid = l.pid\nORDER BY l.granted, a.query_start NULLS LAST;',
                'explanation', 'pg_locks exposes outstanding locks. The granted column distinguishes acquired locks from requested locks that are waiting. Relation names are available when the lock references a relation. Some lock types do not reference a relation.',
                'expected_result', 'Lock records with session information and granted status.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '12. Identify blocking and blocked sessions',
                'command', 'SELECT\n    blocked.pid AS blocked_pid,\n    blocked.usename AS blocked_user,\n    blocking.pid AS blocking_pid,\n    blocking.usename AS blocking_user,\n    now() - blocked.query_start AS blocked_duration,\n    LEFT(blocked.query, 200) AS blocked_query,\n    LEFT(blocking.query, 200) AS blocking_query\nFROM pg_stat_activity blocked\nCROSS JOIN LATERAL\n    unnest(pg_blocking_pids(blocked.pid)) AS blocker(pid)\nJOIN pg_stat_activity blocking\n    ON blocking.pid = blocker.pid\nORDER BY blocked.query_start;',
                'explanation', 'pg_blocking_pids identifies processes blocking another backend. This query connects blocked and blocking sessions so the DBA can investigate both transactions. A blocking session may be idle while retaining locks from an open transaction.',
                'expected_result', 'Rows showing blocked sessions and the sessions responsible for blocking them. No rows means no blocking relationships were detected at query time.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '13. What is a deadlock?',
                'body', 'A deadlock occurs when transactions wait on each other in a cycle and none can proceed. For example, Transaction A holds a lock needed by Transaction B, while Transaction B holds a lock needed by Transaction A. PostgreSQL detects deadlocks and aborts one transaction to break the cycle. The application must handle the failed transaction and retry safely when appropriate.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '14. Production scenario: application requests are blocked',
                'symptoms', 'Users report slow updates and application requests are waiting for database operations to finish.',
                'diagnosis', 'Inspect pg_stat_activity, pg_locks and pg_blocking_pids. Identify the blocked PID and blocking PID. Review transaction age, application name, query text and transaction state. Determine whether the blocking transaction is actively working or idle in transaction.',
                'possible_root_causes', 'Possible causes include long-running transactions, inconsistent transaction ordering, missing application transaction boundaries, concurrent batch jobs and conflicting updates.',
                'resolution', 'Coordinate with the application owner. Allow valid transactions to finish where possible. If intervention is necessary, verify the session owner, business impact and transaction consequences before considering cancellation or termination. Never indiscriminately terminate database backends.',
                'verification', 'Confirm blocked sessions have progressed, application latency has reduced and no unexpected transaction rollback occurred.',
                'prevention', 'Keep transactions short, access shared objects in a consistent order, monitor blocking relationships and implement safe application retry handling.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '15. Deadlock logs and investigation',
                'body', 'PostgreSQL reports deadlocks in server logs. Review log_lock_waits and deadlock_timeout settings when diagnosing lock behaviour. log_lock_waits can provide visibility into prolonged lock waits, while deadlock_timeout controls when PostgreSQL checks for a deadlock after waiting. Changing these settings requires workload-aware evaluation. Correlate log entries with application timestamps and transaction identifiers where available.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Hands-on DBA exercise',
                'tasks', jsonb_build_array(
                    'Inspect indexes using pg_indexes.',
                    'Review index usage using pg_stat_user_indexes.',
                    'Identify the largest indexes in a database.',
                    'Inspect granted and waiting locks using pg_locks.',
                    'Run the blocking-session query using pg_blocking_pids.',
                    'Explain why an index with low scan counts should not automatically be dropped.',
                    'Describe how PostgreSQL handles deadlocks.'
                ),
                'success_criteria', 'You can interpret index statistics, identify blocking relationships and describe a safe production investigation process.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '17. DBA interview questions',
                'questions', jsonb_build_array(
                    jsonb_build_object(
                        'question', 'What is the difference between B-tree and GIN indexes?',
                        'answer', 'B-tree supports common equality and range operations on ordered values. GIN is designed for composite values such as arrays, JSONB and full-text search.'
                    ),
                    jsonb_build_object(
                        'question', 'What is a composite index?',
                        'answer', 'It is an index built on multiple columns. Column order influences which query predicates can efficiently use it.'
                    ),
                    jsonb_build_object(
                        'question', 'What is a partial index?',
                        'answer', 'A partial index contains entries only for rows satisfying a specified predicate, which can reduce index size and maintenance work.'
                    ),
                    jsonb_build_object(
                        'question', 'Why can too many indexes affect performance?',
                        'answer', 'Every relevant data modification may need to update multiple indexes, increasing write overhead and storage consumption.'
                    ),
                    jsonb_build_object(
                        'question', 'What is the purpose of pg_blocking_pids?',
                        'answer', 'It returns the process IDs of sessions currently blocking a specified PostgreSQL backend.'
                    ),
                    jsonb_build_object(
                        'question', 'What happens when PostgreSQL detects a deadlock?',
                        'answer', 'PostgreSQL aborts one transaction to break the deadlock cycle, allowing the other transaction to continue.'
                    ),
                    jsonb_build_object(
                        'question', 'Can CREATE INDEX CONCURRENTLY run inside a transaction block?',
                        'answer', 'No. CREATE INDEX CONCURRENTLY must run outside an explicit transaction block.'
                    )
                )
            )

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
    ld.sort_order,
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
JOIN public.learning_modules lm
    ON lm.id = l.module_id
JOIN public.learning_paths lp
    ON lp.id = lm.path_id
WHERE l.slug = 'postgresql-index-optimization-locks-deadlocks';


-- DBAverse: PostgreSQL VACUUM, Autovacuum, Table Bloat and Statistics
-- Part 3F - Chunk 4
-- Run this complete script independently in Supabase SQL Editor.

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL VACUUM, Autovacuum, Table Bloat and Statistics'::text AS title,
        'postgresql-vacuum-autovacuum-table-bloat-statistics'::text AS slug,
        'Understand dead tuples, VACUUM, autovacuum, table bloat and planner statistics in PostgreSQL production environments.'::text AS summary,
        60 AS estimated_minutes,
        'advanced'::text AS difficulty,
        4 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Why PostgreSQL needs VACUUM',
                'body', 'PostgreSQL uses MVCC (Multi-Version Concurrency Control). Updates and deletes generally leave old row versions, called dead tuples, until they can be reclaimed. VACUUM makes space reusable and helps prevent transaction ID wraparound. Unlike VACUUM FULL, regular VACUUM normally does not return most reclaimed space to the operating system.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Understanding dead tuples',
                'body', 'A dead tuple is an obsolete row version that is no longer visible to any active transaction. Frequent updates and deletes can increase dead tuples. Long-running transactions and replication-related horizons can delay cleanup. Monitor dead tuple estimates and transaction age rather than assuming every dead tuple means an immediate emergency.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '3. Inspect table-level vacuum statistics',
                'body', 'Use pg_stat_user_tables to review estimated live and dead tuples, vacuum activity and analyze activity.',
                'sql', 'SELECT schemaname, relname, n_live_tup, n_dead_tup, last_vacuum, last_autovacuum, last_analyze, last_autoanalyze, vacuum_count, autovacuum_count FROM pg_stat_user_tables ORDER BY n_dead_tup DESC LIMIT 20;',
                'expected_result', 'Tables with higher estimated dead tuple counts appear near the top. These values are statistics estimates, not exact row counts.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '4. VACUUM versus VACUUM FULL',
                'body', 'Regular VACUUM makes dead-tuple space reusable and generally permits normal concurrent reads and writes. VACUUM FULL rewrites the table to compact it and return space to the operating system, but requires an ACCESS EXCLUSIVE lock and can block application activity. It also needs additional disk space during the rewrite. Do not use VACUUM FULL as a routine response to every bloat concern.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '5. Run regular VACUUM safely',
                'body', 'Regular VACUUM can be run against a selected table during normal operations, subject to workload and maintenance planning. Replace the example table with a real table you are authorized to maintain.',
                'sql', 'VACUUM (VERBOSE, ANALYZE) public.your_table;',
                'expected_result', 'PostgreSQL reports vacuum activity and updates planner statistics. VACUUM cannot run inside an explicit transaction block.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '6. What autovacuum does',
                'body', 'Autovacuum automatically launches vacuum and analyze workers based on table activity and configured thresholds. It helps reclaim reusable space, refresh planner statistics and protect against transaction ID wraparound. Autovacuum is normally expected to remain enabled in production.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '7. Check autovacuum configuration',
                'body', 'Review the main autovacuum settings. Effective behavior can also be influenced by table-level storage parameters.',
                'sql', 'SELECT name, setting, unit, source FROM pg_settings WHERE name IN (''autovacuum'', ''autovacuum_vacuum_threshold'', ''autovacuum_vacuum_scale_factor'', ''autovacuum_analyze_threshold'', ''autovacuum_analyze_scale_factor'', ''autovacuum_max_workers'', ''autovacuum_naptime'') ORDER BY name;',
                'expected_result', 'The query displays the active setting, unit and configuration source where available.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '8. How autovacuum thresholds work',
                'body', 'A simplified vacuum trigger is the configured base threshold plus a scale factor multiplied by the estimated table row count. Analyze uses its own threshold and scale factor. Large tables can therefore wait for many changes when default scale factors are unsuitable. Tune per table only after measuring workload, dead tuples, vacuum duration and system capacity.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '9. Inspect table-specific storage settings',
                'body', 'Table storage parameters can override selected autovacuum settings. This query helps identify tables with custom settings.',
                'sql', 'SELECT schemaname, tablename, reloptions FROM pg_tables WHERE schemaname NOT IN (''pg_catalog'', ''information_schema'') AND reloptions IS NOT NULL ORDER BY schemaname, tablename;',
                'expected_result', 'Tables with custom reloptions are listed. An empty result means no matching custom table options were found.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '10. Understanding table bloat',
                'body', 'Bloat is inefficient use of allocated table or index space. It can result from update/delete patterns, long-running transactions, insufficient cleanup, fillfactor choices and workload characteristics. Dead tuple estimates alone do not prove physical bloat. Use multiple signals, including relation size, dead tuple estimates, vacuum history and workload patterns.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '11. Review table and index sizes',
                'body', 'Use PostgreSQL size functions to identify large relations and compare table storage with associated index storage.',
                'sql', 'SELECT schemaname, relname, pg_size_pretty(pg_relation_size(relid)) AS table_size, pg_size_pretty(pg_indexes_size(relid)) AS indexes_size, pg_size_pretty(pg_total_relation_size(relid)) AS total_size FROM pg_stat_user_tables ORDER BY pg_total_relation_size(relid) DESC LIMIT 20;',
                'expected_result', 'The largest user tables appear first, with table, index and total relation sizes.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '12. Why ANALYZE matters',
                'body', 'The query planner uses statistics to estimate row counts and choose execution plans. ANALYZE samples table data and updates column statistics. Stale or insufficient statistics can lead to poor cardinality estimates and inefficient query plans. VACUUM ANALYZE combines cleanup and statistics collection.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '13. Inspect planner statistics',
                'body', 'Review when tables were last analyzed and the estimated number of modifications since then.',
                'sql', 'SELECT schemaname, relname, last_analyze, last_autoanalyze, n_mod_since_analyze, n_live_tup FROM pg_stat_user_tables ORDER BY n_mod_since_analyze DESC LIMIT 20;',
                'expected_result', 'Tables with more modifications since their last analyze appear first. Estimates and timestamps should be interpreted in workload context.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '14. Production issue: dead tuples keep increasing',
                'body', 'Symptoms include rising n_dead_tup, growing relation sizes and autovacuum not keeping up. Check last_autovacuum, active transactions, vacuum configuration, worker availability, I/O pressure and table-level overrides. Investigate long-running transactions and replication slots that may hold back cleanup. Do not immediately disable autovacuum or run VACUUM FULL.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '15. Production issue: transaction ID wraparound risk',
                'body', 'PostgreSQL must freeze old transaction IDs to prevent wraparound. Monitor database age and maintenance warnings. Investigate databases approaching configured freeze limits and ensure autovacuum can complete required work. Do not disable anti-wraparound autovacuum. Managed database services may expose different monitoring and maintenance controls.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Hands-on DBA exercise',
                'body', 'Choose a non-critical test table. Record its relation size, n_live_tup, n_dead_tup and last_autovacuum. Run ANALYZE on the test table, then compare statistics. In a suitable test environment, run regular VACUUM and observe the maintenance statistics again. Do not run VACUUM FULL on a production table as part of this exercise.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '17. PostgreSQL DBA interview questions',
                'questions', jsonb_build_array(
                    'Why does PostgreSQL need VACUUM?',
                    'What is the difference between VACUUM and VACUUM FULL?',
                    'How does autovacuum decide when to run?',
                    'Why can long-running transactions delay dead-tuple cleanup?',
                    'What is the purpose of ANALYZE?',
                    'How would you investigate increasing table bloat?',
                    'Why should autovacuum generally not be disabled?',
                    'Why can VACUUM FULL cause production blocking?'
                )
            )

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
    ld.sort_order,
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
WHERE l.slug = 'postgresql-vacuum-autovacuum-table-bloat-statistics';



-- DBAverse: PostgreSQL pg_stat_statements and Production Performance Troubleshooting
-- Part 3F - Chunk 5
-- Run this complete script independently in Supabase SQL Editor.

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Performance Monitoring and Tuning'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL pg_stat_statements and Production Performance Troubleshooting'::text AS title,
        'postgresql-pg-stat-statements-production-performance-troubleshooting'::text AS slug,
        'Learn to identify expensive SQL, analyze workload patterns and troubleshoot real PostgreSQL production performance incidents.'::text AS summary,
        65 AS estimated_minutes,
        'advanced'::text AS difficulty,
        5 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Why workload-level monitoring matters',
                'body', 'Database performance tuning should begin with evidence. CPU, memory, storage and connection metrics show system behavior, while query-level statistics help identify which SQL statements contribute most to workload cost. A DBA should prioritize the queries with the greatest overall impact rather than tuning random individual statements.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Introduction to pg_stat_statements',
                'body', 'pg_stat_statements is a PostgreSQL extension that tracks planning and execution statistics for SQL statements. It groups normalized statements and exposes metrics such as execution count, total execution time, mean execution time, rows and block activity. Availability and permissions can differ between self-managed PostgreSQL and managed database services.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '3. Requirements before enabling the extension',
                'body', 'The extension generally requires pg_stat_statements to be included in shared_preload_libraries. Changing this setting normally requires a PostgreSQL server restart. The extension must also be created in each database where its views are needed. Check provider documentation and permissions before changing configuration. Do not assume a managed service permits direct access to every configuration parameter.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '4. Check whether pg_stat_statements is available',
                'body', 'Check the preload configuration and whether the extension is installed in the current database.',
                'sql', 'SHOW shared_preload_libraries; SELECT extname, extversion FROM pg_extension WHERE extname = ''pg_stat_statements'';',
                'expected_result', 'The first command displays configured preload libraries. The second returns the installed extension version if it exists in the current database.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '5. Create the extension when permitted',
                'body', 'After the required server configuration has been applied and the server restarted, create the extension in the target database. This operation requires suitable privileges and provider support.',
                'sql', 'CREATE EXTENSION IF NOT EXISTS pg_stat_statements;',
                'expected_result', 'PostgreSQL creates the extension if it is available and not already installed. If the extension is unavailable or permissions are insufficient, contact the database administrator or managed-service provider.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '6. Identify queries with the highest total execution time',
                'body', 'Total execution time helps identify statements that consume the largest cumulative execution time across the measured workload.',
                'sql', 'SELECT queryid, calls, round(total_exec_time::numeric, 2) AS total_exec_ms, round(mean_exec_time::numeric, 2) AS mean_exec_ms, rows, left(query, 500) AS query_sample FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 20;',
                'expected_result', 'The highest cumulative execution-time statements appear first. Statistics may be reset, incomplete or collected over different observation periods.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '7. Find frequently executed SQL statements',
                'body', 'A query with low individual execution time can still create significant workload when called very frequently.',
                'sql', 'SELECT queryid, calls, round(mean_exec_time::numeric, 2) AS mean_exec_ms, round(total_exec_time::numeric, 2) AS total_exec_ms, left(query, 500) AS query_sample FROM pg_stat_statements ORDER BY calls DESC LIMIT 20;',
                'expected_result', 'Frequently executed statements appear first. Compare calls, mean time and total time before deciding what to optimize.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '8. Understanding query statistics',
                'body', 'Calls indicates executions counted for a normalized statement. Mean execution time is an average, not a guarantee for each execution. Total execution time reflects cumulative execution cost. Rows and block counters provide additional workload clues. PostgreSQL versions can expose different columns, so verify the view definition for the deployed version.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '9. Review block activity for expensive statements',
                'body', 'Block counters can help identify statements with substantial shared-buffer reads and hits. A shared read does not necessarily mean a physical disk read because operating-system caching can also be involved.',
                'sql', 'SELECT queryid, calls, shared_blks_hit, shared_blks_read, shared_blks_dirtied, shared_blks_written, left(query, 400) AS query_sample FROM pg_stat_statements ORDER BY shared_blks_read DESC LIMIT 20;',
                'expected_result', 'Statements with higher shared block read counts appear first. Correlate these values with execution plans and operating-system or provider storage metrics.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '10. Planning time and execution time',
                'body', 'Planning time represents time spent creating execution plans, while execution time represents time spent executing statements. Where planning tracking is enabled and supported, planning statistics can reveal workloads with significant planning overhead. Do not confuse planning time with application network latency or total user-perceived response time.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '11. Check active and waiting sessions',
                'body', 'Combine query statistics with current session activity. This query identifies active sessions and their wait information.',
                'sql', 'SELECT pid, usename, application_name, state, wait_event_type, wait_event, now() - query_start AS query_duration, left(query, 300) AS query_sample FROM pg_stat_activity WHERE state = ''active'' AND pid <> pg_backend_pid() ORDER BY query_start;',
                'expected_result', 'Currently active sessions appear with duration and wait information. A wait event is not automatically evidence of a problem; interpret it in context.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '12. Production incident: application response time increases',
                'body', 'Start by confirming the scope and time of the slowdown. Check application latency, connection counts, CPU, memory pressure, storage latency, active queries and wait events. Identify whether the issue affects one query, one application, one database or the entire instance. Compare current behavior with a known healthy baseline.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '13. Production incident: one SQL statement becomes slow',
                'body', 'Identify the query using workload statistics or application monitoring. Review parameter values and execution plans using EXPLAIN. Check estimated versus actual rows, scan methods, join choices, buffer activity, locks and statistics freshness. Validate any index or SQL change in a test environment before production rollout.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '14. Production incident: high database CPU',
                'body', 'Review the statements with the highest cumulative execution time and high call counts. Check expensive joins, repeated scans, inefficient expressions, excessive concurrency and plan changes. Correlate query-level evidence with operating-system and provider metrics. Adding CPU capacity without addressing inefficient workload patterns may only postpone recurrence.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '15. Resetting pg_stat_statements statistics',
                'body', 'Statistics resets remove accumulated evidence and can make before-and-after comparisons difficult. Reset only with an approved monitoring plan, record the reset time and ensure monitoring systems capture relevant baselines. The function pg_stat_statements_reset may require elevated privileges. Avoid routine resets merely to make dashboards look clean.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Hands-on performance investigation',
                'body', 'In a suitable test environment, inspect pg_stat_statements. Identify one statement with high total execution time and another with high call count. Compare their mean times and block activity. Review the selected statement using EXPLAIN. Record a baseline, propose one change, test it safely and compare results. If the extension is unavailable, use pg_stat_activity and EXPLAIN as alternative investigation tools.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '17. Advanced PostgreSQL performance interview questions',
                'questions', jsonb_build_array(
                    'What is pg_stat_statements and how does it work?',
                    'Why does shared_preload_libraries matter?',
                    'Why can enabling pg_stat_statements require a restart?',
                    'How do you identify the most expensive SQL statements?',
                    'What is the difference between mean execution time and total execution time?',
                    'How would you investigate a sudden increase in database CPU?',
                    'Why should statistics resets be controlled?',
                    'How would you troubleshoot a slow query without pg_stat_statements?',
                    'Why should query optimization be based on measured workload evidence?'
                )
            )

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
    ld.sort_order,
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
WHERE l.slug = 'postgresql-pg-stat-statements-production-performance-troubleshooting';


