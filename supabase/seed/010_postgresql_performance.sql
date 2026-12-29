
-- DBAverse
-- Part 3F - Chunk 1
-- PostgreSQL Performance Monitoring and pg_stat_activity
-- Safe, idempotent lesson seed.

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
        'PostgreSQL Performance Monitoring and pg_stat_activity'
            AS title,
        'postgresql-performance-monitoring-pg-stat-activity'
            AS slug,
        'Learn how PostgreSQL DBAs establish performance baselines, inspect sessions, identify long-running queries, understand wait events and diagnose connection-related performance issues.'
            AS summary,
        'beginner' AS difficulty,
        45 AS estimated_minutes,
        1 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Why PostgreSQL performance monitoring matters',
                'body', 'Performance monitoring helps DBAs identify problems before they become outages. A healthy database should be evaluated using trends and baselines rather than a single metric. Important indicators include query latency, throughput, active connections, CPU utilization, memory pressure, disk capacity, I/O latency, locks, checkpoints, WAL generation and replication lag. PostgreSQL exposes internal activity through system views and statistics collectors. Operating-system and cloud monitoring provide additional information that PostgreSQL alone cannot supply.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Establish a performance baseline',
                'body', 'A baseline describes normal database behaviour during representative workloads. Record normal and peak connection counts, query response times, transaction rates, CPU and memory consumption, disk read/write activity, cache behaviour, database size and checkpoint activity. Compare current measurements with historical values and application expectations. A sudden change from the normal baseline is often more useful than an isolated high metric. Monitor trends across business hours, batch windows and reporting workloads.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '3. Identify the PostgreSQL server version',
                'command', 'SELECT version();\n\nSHOW server_version;\nSHOW server_version_num;',
                'explanation', 'Confirm the server version before using version-specific monitoring columns or features. Managed database providers may restrict some operating-system-level visibility.',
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
                'explanation', 'This query helps identify active statements that have been running for a long time. A long-running query is not automatically a problem. Reporting queries, maintenance jobs and bulk operations may legitimately take longer. Compare duration with the normal workload and investigate waits, resource usage and business impact.',
                'expected_result', 'Active sessions ordered from longest-running to shortest-running.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '6. Identify idle and idle-in-transaction sessions',
                'command', 'SELECT\n    pid,\n    usename,\n    datname,\n    application_name,\n    state,\n    now() - state_change AS time_in_state,\n    now() - xact_start AS transaction_age,\n    LEFT(query, 200) AS last_query\nFROM pg_stat_activity\nWHERE state IN (''idle'', ''idle in transaction'')\nORDER BY state_change;',
                'explanation', 'Idle sessions are connected but not currently executing a statement. Idle-in-transaction sessions are more concerning because an open transaction can retain locks and prevent vacuum from cleaning up dead tuples. Investigate application connection handling, transaction boundaries and connection pool configuration before taking action.',
                'expected_result', 'Idle sessions and idle-in-transaction sessions with their state duration and transaction age.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '7. Check connection usage',
                'command', 'SELECT\n    current_setting(''max_connections'')::int AS max_connections,\n    COUNT(*) AS current_connections,\n    COUNT(*) FILTER (WHERE state = ''active'') AS active_connections,\n    COUNT(*) FILTER (WHERE state = ''idle'') AS idle_connections,\n    COUNT(*) FILTER (WHERE state = ''idle in transaction'') AS idle_in_transaction\nFROM pg_stat_activity;',
                'explanation', 'This provides a simple connection usage snapshot. Compare current connections with max_connections and leave room for administrative and reserved connections. Connection pools can reduce connection overhead, but pool sizes must be planned across all application instances.',
                'expected_result', 'One summary row containing configured connection capacity and current session counts.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '8. Understand PostgreSQL wait events',
                'body', 'A backend may be active but waiting for a resource. wait_event_type categorizes the wait, while wait_event identifies the specific event. Common categories include Lock, IO, LWLock, BufferPin and Client. A lock wait may indicate transaction contention. I/O waits may indicate storage pressure. Client waits can occur while PostgreSQL waits for the application to consume results. Interpret wait events together with query duration, application behaviour and system metrics.'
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
                'diagnosis', 'Start by checking pg_stat_activity for long-running queries, wait events and idle-in-transaction sessions. Check whether connections are close to max_connections. Compare query duration and active session counts with the normal baseline. Review CPU, memory, disk I/O and application connection-pool metrics.',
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
                'success_criteria', 'You can explain the difference between active, idle and idle-in-transaction sessions, and interpret the basic wait-event information.'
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
                        'answer', 'Inspect pg_stat_activity, connection states, application pool settings, idle transactions, connection limits and the workload before deciding on corrective action.'
                    )
                )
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
