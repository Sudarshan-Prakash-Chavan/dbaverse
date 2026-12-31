WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'MySQL Database Architecture: Complete Overview'::text AS title,
        'mysql-database-architecture-complete-overview'::text AS slug,
        'Understand MySQL architecture, server components, storage engines, connections, SQL processing and core DBA responsibilities.'::text AS summary,
        'beginner'::text AS difficulty,
        40::integer AS estimated_minutes,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. Introduction to MySQL',
                'body','MySQL is a relational database management system used to store, organize and retrieve structured data. It supports SQL, transactions, indexes, replication and multiple storage engines. DBAs are responsible for availability, security, performance, backups, recovery and operational stability.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. MySQL Server Architecture',
                'body','MySQL Server receives client requests, authenticates users, parses SQL, optimizes queries and executes operations. Its architecture includes connection handling, SQL processing, storage engine interfaces, transaction management and background services.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. MySQL Client and Server Model',
                'body','Applications connect to MySQL using client libraries or command-line tools. The server accepts connections, authenticates the account and processes SQL statements. Applications should use connection pooling where appropriate to control connection overhead.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','4. Connection Management',
                'body','MySQL manages client sessions and their associated resources. Important settings include max_connections, wait_timeout and interactive_timeout. A DBA should monitor current connections and investigate connection spikes rather than increasing limits blindly.'
            ),

            jsonb_build_object(
                'type','command',
                'title','5. Connect to MySQL',
                'command','mysql -h hostname -P 3306 -u username -p',
                'body','The MySQL command-line client connects to a database server. Replace hostname and username with approved environment values. The -p option prompts for a password; do not place passwords directly in shell commands or shared scripts.'
            ),

            jsonb_build_object(
                'type','command',
                'title','6. Identify MySQL Version',
                'command','SELECT VERSION();',
                'body','This query returns the server version. Version identification is essential before troubleshooting, planning upgrades or using version-specific SQL and configuration parameters.'
            ),

            jsonb_build_object(
                'type','command',
                'title','7. Inspect Server Configuration',
                'command','SHOW VARIABLES;',
                'body','SHOW VARIABLES displays server configuration values. Use SHOW VARIABLES LIKE ''max_connections''; to inspect an individual setting. Compare runtime values with the configuration files and managed-service settings.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','8. SQL Processing Lifecycle',
                'body','A SQL statement is received by the server, parsed and checked for validity and permissions. The optimizer evaluates execution strategies. The execution layer interacts with the selected storage engine, which performs the required data operations.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','9. Query Optimizer',
                'body','The MySQL optimizer chooses an execution plan using available indexes, table statistics, predicates and join strategies. DBAs examine plans using EXPLAIN and investigate unexpected full table scans, expensive joins and inaccurate estimates.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','10. Storage Engine Architecture',
                'body','MySQL uses a pluggable storage engine architecture. InnoDB is the default transactional storage engine in modern MySQL versions. Other engines may have different transaction, locking, indexing and recovery capabilities. Always identify the engine before investigating table behavior.'
            ),

            jsonb_build_object(
                'type','command',
                'title','11. Inspect Storage Engines',
                'command','SHOW ENGINES;',
                'body','This command lists storage engines supported by the server and indicates their availability. Do not assume every engine supports transactions, foreign keys or crash recovery.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','12. InnoDB Architecture',
                'body','InnoDB provides transactions, row-level locking, multi-version concurrency control, crash recovery and foreign-key support. Important internal components include the buffer pool, redo log, undo information, doublewrite mechanism and background threads.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','13. MySQL Memory Architecture',
                'body','MySQL uses global memory structures shared by server activity and session-level buffers used by individual connections. The InnoDB buffer pool caches table and index pages. Temporary tables, sort buffers and join buffers can also consume memory. Excessive per-session allocation can create memory pressure.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','14. MySQL Background Processes',
                'body','MySQL performs background work such as flushing dirty pages, writing redo information, purging obsolete row versions and managing I/O. InnoDB background activity helps maintain durability, recovery and storage efficiency.'
            ),

            jsonb_build_object(
                'type','command',
                'title','15. Inspect Database and Table Metadata',
                'command','SHOW DATABASES; SHOW TABLE STATUS;',
                'body','SHOW DATABASES lists databases visible to the connected account. SHOW TABLE STATUS provides table-level information including storage engine, approximate row count and data and index sizes. Exact output and available fields can vary by version.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','16. Common MySQL Architecture Issues',
                'body','Common issues include connection exhaustion, excessive memory consumption, slow queries, storage engine problems, disk capacity pressure and replication delays. Start with the reported symptom, collect evidence, inspect server status and logs, identify the responsible component and validate changes safely.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','17. Practical DBA Exercise',
                'body','Connect to a non-production MySQL instance. Run SELECT VERSION(), SHOW ENGINES, SHOW VARIABLES LIKE ''max_connections'', SHOW STATUS LIKE ''Threads_connected'' and SHOW DATABASES. Record the version, default storage engine, configured connection limit and current connection count. Explain what each result tells you about the server.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','18. DBA Interview Questions',
                'body','1. Explain MySQL client-server architecture. 2. What is the role of the query optimizer? 3. What is a storage engine? 4. Why is InnoDB commonly used? 5. What is the InnoDB buffer pool? 6. How would you investigate connection exhaustion? 7. What is the difference between global and session-level settings?'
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
            WHERE l.module_id = tm.module_id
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
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'MySQL Processes, Memory and Connection Management'::text AS title,
        'mysql-processes-memory-connection-management'::text AS slug,
        'Understand MySQL server threads, connection lifecycle, memory allocation, InnoDB memory structures and connection troubleshooting.'::text AS summary,
        'beginner'::text AS difficulty,
        45::integer AS estimated_minutes,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. Understanding MySQL Server Processes',
                'body','MySQL Server runs as a server process that accepts client connections and coordinates SQL execution, storage engine operations, background work and resource management. On Linux, the process is commonly named mysqld. Managed database services may hide operating-system process details from customers.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. MySQL Thread Architecture',
                'body','MySQL uses threads to handle client requests and background operations. Connection-handling threads process client activity, while InnoDB uses background threads for tasks such as flushing pages and performing I/O. Thread architecture and implementation details vary by MySQL version and configuration.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. Client Connection Lifecycle',
                'body','A client establishes a network connection, completes authentication and receives a session. The server processes statements within that session until the client disconnects or the connection is terminated. Authentication failures, network problems and connection limits can prevent successful connections.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','4. Global and Session Memory',
                'body','Global memory is shared across server activity. Session memory is allocated for individual connections or operations. Global allocations include the InnoDB buffer pool. Session-related allocations can include sort_buffer_size, join_buffer_size and read_buffer_size. Memory consumption depends on workload and concurrent operations.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','5. InnoDB Buffer Pool',
                'body','The InnoDB buffer pool caches frequently accessed data and index pages in memory. When a requested page is already cached, MySQL can avoid reading it from storage. Dirty pages are modified in memory and eventually flushed to data files. Buffer pool sizing must leave sufficient memory for the operating system and other server activity.'
            ),

            jsonb_build_object(
                'type','command',
                'title','6. Inspect Buffer Pool Configuration',
                'command','SHOW VARIABLES LIKE ''innodb_buffer_pool_size'';',
                'body','This query displays the configured InnoDB buffer pool size. The value is reported in bytes. Review actual memory availability and workload before changing it. Do not allocate nearly all physical RAM to the buffer pool.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','7. Redo Log Memory and Durability',
                'body','InnoDB uses redo logging to support crash recovery and durability. Changes generate redo records that are written to redo log files according to configured behavior. Redo logging is not the same as a database backup and does not replace a tested recovery strategy.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','8. Undo Information and MVCC',
                'body','InnoDB maintains undo information to support transaction rollback and consistent reads. Multi-version concurrency control allows transactions to observe appropriate row versions. Long-running transactions can prevent purge from removing obsolete versions and may contribute to undo history growth.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','9. Sort and Join Buffers',
                'body','MySQL can allocate session-related buffers for sorting and joins. These allocations may grow with concurrent workload. Increasing sort_buffer_size or join_buffer_size globally without workload analysis can create significant memory pressure.'
            ),

            jsonb_build_object(
                'type','command',
                'title','10. Inspect Current Connections',
                'command','SHOW STATUS LIKE ''Threads_connected'';',
                'body','Threads_connected reports the number of currently open connections. Compare it with max_connections and historical workload patterns. A single snapshot is not enough to establish whether connection exhaustion is occurring.'
            ),

            jsonb_build_object(
                'type','command',
                'title','11. Inspect Connection Limits',
                'command','SHOW VARIABLES LIKE ''max_connections'';',
                'body','max_connections controls the maximum permitted simultaneous client connections for the server, subject to administrative and version-specific behavior. Increasing it can increase potential memory consumption. First investigate application connection pooling, leaked sessions and idle connections.'
            ),

            jsonb_build_object(
                'type','command',
                'title','12. Inspect Connection Activity',
                'command','SHOW FULL PROCESSLIST;',
                'body','SHOW FULL PROCESSLIST displays active server threads and their connection details, including user, host, database, command, elapsed time and state. Review long-running statements and unexpected idle sessions. Access to other users sessions may require PROCESS privilege.'
            ),

            jsonb_build_object(
                'type','command',
                'title','13. Inspect Connection Statistics',
                'command','SHOW GLOBAL STATUS LIKE ''Connections''; SHOW GLOBAL STATUS LIKE ''Max_used_connections'';',
                'body','Connections counts connection attempts since server startup, including unsuccessful attempts. Max_used_connections records the maximum simultaneous connections observed since startup or the relevant status reset. Interpret these values alongside uptime and workload.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','14. Idle Connections and Timeouts',
                'body','wait_timeout controls how long the server waits for activity on a noninteractive connection before closing it. interactive_timeout applies to interactive sessions. Applications should manage connections responsibly. Timeouts should be selected based on application behavior rather than reduced blindly.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','15. Troubleshooting Too Many Connections',
                'body','When clients receive a too many connections error, check Threads_connected, max_connections, Max_used_connections and SHOW FULL PROCESSLIST. Identify idle sessions, application connection leaks, traffic spikes and missing pooling. Coordinate changes with application owners. Increasing max_connections alone may move the problem to memory or CPU.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','16. Troubleshooting Memory Pressure',
                'body','Investigate operating-system memory usage, MySQL process memory, buffer pool sizing, connection count and workload patterns. Look for unusually large session buffers, excessive concurrency, temporary table activity and long-running transactions. Use platform monitoring for managed services where OS-level access is unavailable.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','17. Practical Connection and Memory Assessment',
                'body','On a non-production MySQL server, run SHOW VARIABLES LIKE ''max_connections''; SHOW STATUS LIKE ''Threads_connected''; SHOW STATUS LIKE ''Max_used_connections''; SHOW VARIABLES LIKE ''innodb_buffer_pool_size''; and SHOW FULL PROCESSLIST. Record the values. Explain whether connection capacity or memory allocation needs further investigation. Do not change production settings as part of this exercise.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','18. DBA Interview Questions',
                'body','1. Explain MySQL connection lifecycle. 2. What is the InnoDB buffer pool? 3. Differentiate global and session memory. 4. What are redo and undo logs? 5. What is Threads_connected? 6. How do you investigate too many connections? 7. Why can increasing max_connections cause memory pressure? 8. What is the purpose of wait_timeout?'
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
            WHERE l.module_id = tm.module_id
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
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'MySQL SQL Execution, Query Optimizer and Execution Plans'::text AS title,
        'mysql-sql-execution-query-optimizer-execution-plans'::text AS slug,
        'Understand how MySQL parses, optimizes and executes SQL statements, how execution plans work, and how DBAs investigate inefficient queries.'::text AS summary,
        'beginner'::text AS difficulty,
        50::integer AS estimated_minutes,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. Overview of SQL Statement Processing',
                'body','When a client submits SQL, MySQL receives the statement, checks its syntax and validates required permissions. The optimizer evaluates possible execution strategies. The execution layer then requests the required operations from the storage engine. The actual work depends on the query, indexes, statistics, schema and data distribution.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. SQL Parsing',
                'body','Parsing checks whether a SQL statement follows the grammar supported by the server version. Invalid keywords, missing clauses, malformed expressions and unsupported syntax can produce parsing errors. Successful parsing does not guarantee that the query will execute efficiently.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. Object and Permission Validation',
                'body','MySQL validates referenced databases, tables, columns, functions and permissions. A statement can fail when an object does not exist or the account lacks the required privileges. DBAs should distinguish permission errors from query optimization and storage problems.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','4. Role of the Query Optimizer',
                'body','The optimizer evaluates alternative ways to execute a query. It considers indexes, join order, available statistics, filtering conditions and estimated costs. Its objective is to select an efficient execution plan, but estimates can be inaccurate when statistics or data distribution are not representative.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','5. Table Access Methods',
                'body','MySQL may use a full table scan, an index lookup, a range scan or another access method. A full table scan is not automatically bad: it can be efficient for small tables or queries that need a large proportion of rows. Evaluate the actual workload and rows examined.'
            ),

            jsonb_build_object(
                'type','command',
                'title','6. Basic EXPLAIN',
                'command','EXPLAIN SELECT * FROM employees WHERE employee_id = 100;',
                'body','EXPLAIN displays the execution plan chosen for a statement without executing the SELECT query. Replace the example table and column with objects in your own test environment. Review access type, possible keys, selected key, estimated rows and Extra information.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','7. Understanding EXPLAIN Columns',
                'body','Important traditional EXPLAIN columns include id, select_type, table, partitions, type, possible_keys, key, key_len, ref, rows, filtered and Extra. Their availability and interpretation can vary by MySQL version. Use the documentation for the deployed version when interpreting less common fields.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','8. Access Types and Index Usage',
                'body','Traditional EXPLAIN access types include system, const, eq_ref, ref, range, index and ALL. These describe different access strategies. ALL commonly indicates a full table scan, while range and ref can indicate selective index access. No single access type should be judged without considering table size and query requirements.'
            ),

            jsonb_build_object(
                'type','command',
                'title','9. EXPLAIN FORMAT JSON',
                'command','EXPLAIN FORMAT=JSON SELECT * FROM employees WHERE employee_id = 100;',
                'body','JSON format presents additional execution-plan information in a structured hierarchy. It can expose estimated costs, access paths, attached conditions and nested loop details. This is useful when traditional EXPLAIN output is insufficient.'
            ),

            jsonb_build_object(
                'type','command',
                'title','10. EXPLAIN ANALYZE',
                'command','EXPLAIN ANALYZE SELECT * FROM employees WHERE employee_id = 100;',
                'body','EXPLAIN ANALYZE executes the statement and reports actual execution information alongside estimates. It is available in MySQL 8.0.18 and later. Use it carefully: unlike ordinary EXPLAIN for SELECT, it runs the query and can consume production resources. Test expensive statements in a safe environment first.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','11. Estimated Rows Versus Actual Rows',
                'body','The optimizer estimates how many rows an operation will examine or return. EXPLAIN ANALYZE provides actual execution measurements. Large differences between estimates and actual results can indicate stale statistics, skewed data or limitations in the optimizer model. Investigate before changing indexes or server settings.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','12. Index Selectivity and Filtering',
                'body','An index is useful when it helps locate a relatively small subset of rows or supports ordering and joins. Selectivity describes how effectively a column distinguishes rows. A low-selectivity index may be less useful for some queries, but composite index order, covering behavior and workload patterns also matter.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','13. Join Order and Join Algorithms',
                'body','The optimizer determines how tables are combined and in what order. MySQL commonly uses nested-loop-based join strategies, with optimizations such as hash joins available for supported workloads and versions. Join performance depends on row estimates, indexes, filtering and the number of rows processed.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','14. Query Rewriting and Sargability',
                'body','A predicate is generally easier to optimize when an index can be used to locate matching values directly. Applying functions or transformations to indexed columns can prevent efficient index access in some cases. Review expressions, implicit conversions, leading wildcard patterns and data types before rewriting SQL.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','15. Investigating a Slow Query',
                'body','Start with the exact SQL statement, execution frequency, latency and business impact. Run EXPLAIN, inspect access paths and estimated rows, check indexes and table statistics, and compare with EXPLAIN ANALYZE in a safe environment. Identify whether time is spent scanning rows, sorting, joining, waiting on locks or performing storage I/O.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','16. Common Execution Plan Problems',
                'body','Common problems include unexpected full table scans, inefficient join order, excessive rows examined, filesort, temporary tables and inaccurate estimates. These are investigation signals rather than automatic defects. Confirm the data volume, query result requirements and workload before making changes.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','17. Practical Execution Plan Exercise',
                'body','On a non-production MySQL instance, select a sample table and run EXPLAIN for a filtered SELECT. Record the access type, possible_keys, selected key, estimated rows and Extra output. If your server is MySQL 8.0.18 or later, compare the estimate with EXPLAIN ANALYZE in a safe test environment. Explain any differences you observe.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','18. DBA Interview Questions',
                'body','1. Explain the MySQL SQL execution lifecycle. 2. What does the optimizer do? 3. What is the difference between EXPLAIN and EXPLAIN ANALYZE? 4. What does access type ALL indicate? 5. Why can optimizer row estimates be inaccurate? 6. What is index selectivity? 7. How would you investigate an inefficient join? 8. Why should EXPLAIN ANALYZE be used carefully in production?'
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
            WHERE l.module_id = tm.module_id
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
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'InnoDB Storage Engine Architecture and Internals'::text AS title,
        'mysql-innodb-storage-engine-architecture-internals'::text AS slug,
        'Explore InnoDB internal architecture, buffer pool, redo and undo logging, tablespaces, pages, indexes, transactions and crash recovery.'::text AS summary,
        'intermediate'::text AS difficulty,
        55::integer AS estimated_minutes,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. Introduction to InnoDB',
                'body','InnoDB is the default transactional storage engine in modern MySQL. It provides ACID transactions, row-level locking, multi-version concurrency control, foreign keys and crash recovery. Understanding its internal components helps DBAs investigate performance, storage and recovery issues.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. InnoDB Architecture Overview',
                'body','InnoDB combines memory structures, disk-based data structures and background processes. Important components include the buffer pool, redo log, undo information, tablespaces, doublewrite mechanism, change buffer and background threads. These components work together to support efficient and reliable data operations.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. InnoDB Buffer Pool',
                'body','The buffer pool caches data and index pages in memory. Frequently accessed pages can be served without repeated disk reads. The buffer pool also contains modified pages that must eventually be flushed to persistent storage. Its size and behavior should be evaluated against the workload and available physical memory.'
            ),

            jsonb_build_object(
                'type','command',
                'title','4. Inspect Buffer Pool Configuration',
                'command','SHOW VARIABLES LIKE ''innodb_buffer_pool_size'';',
                'body','The variable reports the configured buffer pool size in bytes. Compare it with total server memory, operating system requirements and other MySQL allocations before planning a change.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','5. Buffer Pool Pages and Page States',
                'body','InnoDB manages cached pages using internal page-management structures. Clean pages match their persisted versions, while dirty pages contain modifications that still need flushing. The buffer pool uses replacement and flushing mechanisms to manage memory pressure and persistent writes.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','6. InnoDB Redo Log',
                'body','Redo logging records changes needed to reproduce modifications during crash recovery. Redo records help InnoDB maintain durability without requiring every modified data page to be written immediately. Redo logging is distinct from binary logging, which primarily supports replication and point-in-time recovery workflows.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','7. InnoDB Undo Information',
                'body','Undo information supports transaction rollback and consistent reads. InnoDB uses older row versions to provide multi-version concurrency control. Long-running transactions can delay purge activity because older versions may still be required by active transactions.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','8. InnoDB Doublewrite Mechanism',
                'body','The doublewrite mechanism helps protect against partial page writes caused by failures during storage operations. InnoDB writes page data through a protected mechanism before its final data-file location. Exact implementation and configuration options depend on the MySQL version and platform.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','9. InnoDB Tablespaces',
                'body','InnoDB stores data in tablespaces. Common types include the system tablespace, file-per-table tablespaces, general tablespaces and undo tablespaces. A tablespace contains pages and other internal structures. Storage planning should account for data growth, indexes, temporary activity and recovery requirements.'
            ),

            jsonb_build_object(
                'type','command',
                'title','10. Inspect InnoDB Tables',
                'command','SELECT TABLE_SCHEMA, TABLE_NAME, ENGINE, TABLE_ROWS, DATA_LENGTH, INDEX_LENGTH FROM information_schema.TABLES WHERE ENGINE = ''InnoDB'' ORDER BY DATA_LENGTH DESC;',
                'body','This query lists InnoDB tables and their approximate row counts and storage sizes. TABLE_ROWS may be an estimate for InnoDB. DATA_LENGTH and INDEX_LENGTH are useful for capacity investigation but should not be treated as exact filesystem usage.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','11. InnoDB Page Structure',
                'body','InnoDB organizes data using fixed-size pages. Pages contain records and structural metadata. The common default InnoDB page size is 16 KiB, although it can vary based on instance initialization and configuration. Page size affects storage layout and compatibility considerations.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','12. Clustered Index Architecture',
                'body','InnoDB stores table rows in the clustered index, typically organized by the primary key. Secondary index records contain the secondary key and the corresponding primary key value. This is why primary-key design affects both table organization and secondary-index storage.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','13. Change Buffer and Adaptive Hash Index',
                'body','The change buffer can defer certain secondary-index page changes when the relevant pages are not in memory. The adaptive hash index can accelerate some repeated lookup patterns. Both features are managed internally by InnoDB and should be evaluated using workload evidence rather than changed without a clear reason.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','14. InnoDB Background Threads',
                'body','InnoDB background threads perform tasks such as flushing dirty pages, reading and writing data, purging obsolete versions and managing internal operations. Their activity influences storage I/O, checkpoint progress and overall database performance.'
            ),

            jsonb_build_object(
                'type','command',
                'title','15. Inspect InnoDB Engine Status',
                'command','SHOW ENGINE INNODB STATUS;',
                'body','This command provides diagnostic information about InnoDB transactions, semaphore activity, buffer pool statistics, file I/O, log activity and other internal operations. The output is detailed and version-dependent. Capture it during an incident and compare repeated samples rather than relying on one snapshot.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','16. InnoDB Performance and Storage Troubleshooting',
                'body','When investigating InnoDB issues, examine buffer pool pressure, dirty page activity, redo log behavior, long-running transactions, lock waits, disk latency and tablespace growth. Correlate engine status with query plans, operating-system metrics and application symptoms. Avoid changing multiple InnoDB settings simultaneously.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','17. Practical InnoDB Investigation',
                'body','On a non-production MySQL instance, run SHOW ENGINE INNODB STATUS, inspect innodb_buffer_pool_size and query information_schema.TABLES for InnoDB table sizes. Identify the largest tables, review the primary-key design of a sample table and explain how the clustered index affects secondary indexes. Do not modify internal InnoDB files manually.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','18. DBA Interview Questions',
                'body','1. Explain InnoDB architecture. 2. What is the buffer pool? 3. Differentiate redo and undo information. 4. What is a tablespace? 5. What is a clustered index? 6. Why do secondary indexes contain primary-key values? 7. What does the doublewrite mechanism protect against? 8. How would you investigate InnoDB storage growth?'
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
            WHERE l.module_id = tm.module_id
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
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'MySQL Data Dictionary, System Schemas and Metadata'::text AS title,
        'mysql-data-dictionary-system-schemas-metadata'::text AS slug,
        'Learn MySQL system schemas, transactional data dictionary, INFORMATION_SCHEMA, performance_schema, sys schema and metadata investigation.'::text AS summary,
        'intermediate'::text AS difficulty,
        50::integer AS estimated_minutes,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. Introduction to MySQL Metadata',
                'body','Metadata describes database objects and server activity rather than the business records stored in application tables. DBAs use metadata to inspect schemas, tables, columns, indexes, privileges, storage engines and operational behavior.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. MySQL System Schemas',
                'body','MySQL includes system schemas that expose server metadata and operational information. Important schemas include mysql, information_schema, performance_schema and sys. Their purposes differ, and application accounts should not receive unnecessary access to sensitive system information.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. The mysql System Schema',
                'body','The mysql schema contains system tables used for server operation, including account and privilege information and other internal metadata. Its structure can vary across versions. Never modify internal system tables directly unless the official documentation explicitly describes a supported procedure.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','4. INFORMATION_SCHEMA Overview',
                'body','INFORMATION_SCHEMA provides read-oriented views of database metadata. It exposes information about databases, tables, columns, indexes, constraints, routines and other objects. It is a primary source for SQL-based schema discovery and inventory.'
            ),

            jsonb_build_object(
                'type','command',
                'title','5. List Databases',
                'command','SELECT SCHEMA_NAME FROM information_schema.SCHEMATA ORDER BY SCHEMA_NAME;',
                'body','This query lists schemas visible through INFORMATION_SCHEMA. Visibility depends on the connected account privileges and server behavior.'
            ),

            jsonb_build_object(
                'type','command',
                'title','6. Inspect Tables and Storage Engines',
                'command','SELECT TABLE_SCHEMA, TABLE_NAME, ENGINE, TABLE_ROWS, DATA_LENGTH, INDEX_LENGTH FROM information_schema.TABLES WHERE TABLE_SCHEMA = ''your_database'' ORDER BY TABLE_NAME;',
                'body','Replace your_database with the target schema. This query provides a table inventory with engine and approximate storage information. InnoDB row counts can be estimates, so use appropriate counting queries when exact counts are required.'
            ),

            jsonb_build_object(
                'type','command',
                'title','7. Inspect Column Definitions',
                'command','SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, COLUMN_KEY FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = ''your_database'' ORDER BY TABLE_NAME, ORDINAL_POSITION;',
                'body','This query lists column definitions for a schema. It helps DBAs investigate data types, nullability, defaults and key indicators without manually opening every table definition.'
            ),

            jsonb_build_object(
                'type','command',
                'title','8. Inspect Index Metadata',
                'command','SELECT TABLE_NAME, INDEX_NAME, NON_UNIQUE, SEQ_IN_INDEX, COLUMN_NAME, INDEX_TYPE FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = ''your_database'' ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;',
                'body','The STATISTICS view exposes index columns and ordering. Use it to review composite indexes, uniqueness and index definitions. Confirm the exact index definition with SHOW CREATE TABLE when investigating complex cases.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','9. MySQL Data Dictionary',
                'body','MySQL 8.0 introduced a transactional data dictionary that stores metadata in InnoDB-backed internal structures. This replaced many older file-based metadata mechanisms. The server manages dictionary information and exposes supported metadata through SQL interfaces.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','10. Metadata Consistency and DDL',
                'body','Data definition statements such as CREATE, ALTER, RENAME and DROP change database metadata. MySQL 8.0 supports atomic DDL for many operations, improving consistency across failures. Exact behavior depends on the operation, storage engine and version. Always consult version-specific documentation before planning critical schema changes.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','11. PERFORMANCE_SCHEMA Overview',
                'body','PERFORMANCE_SCHEMA provides instrumentation for server execution and resource activity. It can expose statement events, waits, stages, memory instrumentation, file activity and other operational details. Instrumentation availability and collection settings affect what can be observed.'
            ),

            jsonb_build_object(
                'type','command',
                'title','12. Inspect Performance Schema Availability',
                'command','SHOW VARIABLES LIKE ''performance_schema'';',
                'body','This query checks whether Performance Schema is enabled. Many modern MySQL installations enable it by default, but DBAs should verify the actual configuration and available instruments before relying on monitoring queries.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','13. sys Schema Overview',
                'body','The sys schema provides human-readable views and helper routines built on Performance Schema and other metadata sources. It simplifies common investigations involving statements, indexes, waits and memory. Its exact views and definitions can differ between MySQL releases.'
            ),

            jsonb_build_object(
                'type','command',
                'title','14. Inspect Schema Inventory',
                'command','SELECT TABLE_SCHEMA, COUNT(*) AS table_count FROM information_schema.TABLES GROUP BY TABLE_SCHEMA ORDER BY table_count DESC;',
                'body','This query summarizes the number of tables and views reported for each schema. It is useful for database inventory and initial environment assessment.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','15. Metadata Query Performance and Permissions',
                'body','Metadata queries can be expensive when they inspect large numbers of objects or repeatedly scan detailed instrumentation. Restrict queries to the relevant schema, use appropriate filters and review account permissions. Avoid granting broad system-schema privileges simply to make a monitoring query work.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','16. Diagnosing Missing or Unexpected Metadata',
                'body','If a table or object does not appear, verify the schema name, account privileges, object type and server version. Check SHOW CREATE TABLE and relevant INFORMATION_SCHEMA views. Some metadata is filtered according to privileges, and some instrumentation may not be enabled.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','17. Practical Metadata Investigation',
                'body','On a non-production MySQL server, list schemas, inspect tables, review column definitions and examine indexes using INFORMATION_SCHEMA. Check Performance Schema availability and explore a few sys views. Record which queries work for your account and identify any visibility restrictions.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','18. DBA Interview Questions',
                'body','1. What is INFORMATION_SCHEMA? 2. What is the purpose of the mysql schema? 3. What changed in the MySQL 8.0 data dictionary? 4. Differentiate INFORMATION_SCHEMA and PERFORMANCE_SCHEMA. 5. What is the sys schema? 6. How do you inspect indexes through metadata? 7. Why might metadata be invisible to an account? 8. Why should internal system tables not be modified directly?'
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
            WHERE l.module_id = tm.module_id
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
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'MySQL Transactions, ACID and Isolation Levels'::text AS title,
        'mysql-transactions-acid-isolation-levels'::text AS slug,
        'Understand MySQL transaction processing, ACID guarantees, autocommit, isolation levels, MVCC, locking, deadlocks and transaction troubleshooting.'::text AS summary,
        'intermediate'::text AS difficulty,
        55::integer AS estimated_minutes,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. Introduction to Database Transactions',
                'body','A transaction is a logical unit of database work. It can contain one or more SQL statements that should be treated as a single operation. Transactions are essential for maintaining consistency when applications modify related records. In MySQL, transaction support depends on the storage engine; InnoDB provides transactional behavior.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. ACID Properties',
                'body','ACID represents Atomicity, Consistency, Isolation and Durability. Atomicity means a transaction succeeds or is rolled back as a unit. Consistency means transactions preserve defined database rules. Isolation controls interaction between concurrent transactions. Durability ensures committed changes survive failures according to the configured durability guarantees.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. Atomicity and Rollback',
                'body','Atomicity prevents a partially completed transaction from being treated as successfully committed. If an error occurs before commit, the application or DBA can roll back the transaction. InnoDB uses undo information to support rollback and recovery.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','4. Consistency and Constraints',
                'body','Consistency is supported by application logic and database constraints such as primary keys, foreign keys, unique constraints and check constraints. A successful transaction must leave the database in a valid state according to the rules enforced by the system.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','5. Isolation and Concurrent Workloads',
                'body','Isolation determines what one transaction can observe while other transactions are running. It helps prevent unwanted interference between concurrent operations. Stronger isolation can reduce some anomalies but may increase locking, contention or retry requirements.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','6. Durability and Commit',
                'body','Durability means committed transactions are preserved across failures within the guarantees of the database configuration and storage platform. InnoDB redo logging and settings such as innodb_flush_log_at_trx_commit influence durability behavior. Binary logging and replication durability settings also matter in recovery and replication designs.'
            ),

            jsonb_build_object(
                'type','command',
                'title','7. Basic Transaction Syntax',
                'command','START TRANSACTION; UPDATE accounts SET balance = balance - 100 WHERE account_id = 1; UPDATE accounts SET balance = balance + 100 WHERE account_id = 2; COMMIT;',
                'body','This example transfers an amount between two accounts within one transaction. Use only test data and ensure both accounts exist. Applications should validate balances and business rules before committing. If any operation fails, use ROLLBACK rather than committing an incomplete transfer.'
            ),

            jsonb_build_object(
                'type','command',
                'title','8. Rollback a Transaction',
                'command','START TRANSACTION; UPDATE test_accounts SET balance = balance - 50 WHERE account_id = 1; ROLLBACK;',
                'body','ROLLBACK cancels uncommitted transactional changes in the current transaction. Run this example only against a test table. Changes already committed cannot normally be reversed by issuing ROLLBACK.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','9. Autocommit Behavior',
                'body','MySQL commonly operates with autocommit enabled. Each statement outside an explicit transaction is committed automatically when successful. Applications can use explicit transactions to group multiple statements. The autocommit setting is session-specific and should be understood when troubleshooting unexpected commit behavior.'
            ),

            jsonb_build_object(
                'type','command',
                'title','10. Inspect Transaction Settings',
                'command','SELECT @@autocommit, @@transaction_isolation;',
                'body','This query reports the current session autocommit setting and transaction isolation level. MySQL versions and compatibility environments may expose different variable names, so confirm availability for the deployed version.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','11. Transaction Isolation Levels',
                'body','The standard isolation levels are READ UNCOMMITTED, READ COMMITTED, REPEATABLE READ and SERIALIZABLE. They differ in the anomalies they permit and the concurrency behavior they provide. InnoDB commonly uses REPEATABLE READ by default, but DBAs must verify the actual configuration.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','12. Read Phenomena',
                'body','A dirty read occurs when a transaction sees another transaction uncommitted data. A nonrepeatable read occurs when the same row produces different committed values during a transaction. A phantom read involves a repeated range query returning a different set of rows. Isolation level and locking behavior determine which phenomena can occur.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','13. MVCC and Consistent Reads',
                'body','InnoDB uses multi-version concurrency control to provide consistent reads. A transaction can read an appropriate earlier row version without always blocking writers. Undo information supports the required row versions. Long-running transactions can retain old versions and delay purge.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','14. Locks and Transaction Contention',
                'body','InnoDB uses record locks, gap locks and next-key locks in supported operations to coordinate concurrent transactions. Locking behavior depends on isolation level, index access and statement type. Poor indexing and long transactions can increase contention and reduce throughput.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','15. Deadlocks and Lock Wait Timeouts',
                'body','A deadlock occurs when transactions form a circular dependency on locks. InnoDB detects deadlocks and rolls back a transaction chosen as the victim. A lock wait timeout occurs when a transaction waits longer than the configured limit. Applications should handle retryable transaction errors safely and DBAs should investigate transaction patterns and access order.'
            ),

            jsonb_build_object(
                'type','command',
                'title','16. Inspect InnoDB Transaction Status',
                'command','SHOW ENGINE INNODB STATUS;',
                'body','The TRANSACTIONS section of InnoDB status can provide information about active transactions, lock waits and recent deadlocks. Output is a diagnostic snapshot, so collect it promptly during an incident and correlate it with application logs and process-list information.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','17. Practical Transaction Exercise',
                'body','In a non-production MySQL database, create a small InnoDB test table and insert sample rows. Open two separate sessions. Start transactions in both sessions and update the same row to observe locking behavior. Commit or roll back each transaction. Repeat with different isolation levels and document the results. Do not perform concurrency experiments on production business tables.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','18. DBA Interview Questions',
                'body','1. Explain ACID properties. 2. What is autocommit? 3. What are the four isolation levels? 4. What is MVCC? 5. Differentiate a deadlock and a lock wait timeout. 6. What are record, gap and next-key locks? 7. Why can long-running transactions cause undo growth? 8. How does InnoDB support transaction durability?'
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
            WHERE l.module_id = tm.module_id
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
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'MySQL Binary Logs, Redo Logs and Recovery Architecture'::text AS title,
        'mysql-binary-logs-redo-logs-recovery-architecture'::text AS slug,
        'Understand MySQL binary logging, InnoDB redo and undo logs, crash recovery, replication events, point-in-time recovery and log retention.'::text AS summary,
        'intermediate'::text AS difficulty,
        60::integer AS estimated_minutes,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. Introduction to MySQL Logging Architecture',
                'body','MySQL uses several logging mechanisms for different purposes. The binary log records database changes for replication and point-in-time recovery. InnoDB redo logging supports crash recovery and durability. Undo information supports rollback and consistent reads. These mechanisms complement one another but are not interchangeable.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. Binary Log Fundamentals',
                'body','The binary log records events generated by database changes and certain administrative statements, depending on configuration. Replicas can consume these events to reproduce changes. DBAs also use binary logs with backups to recover a database to a point in time.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. Binary Logging Formats',
                'body','MySQL supports STATEMENT, ROW and MIXED binary logging formats. STATEMENT records SQL statements, ROW records row changes, and MIXED selects formats according to server rules. ROW is commonly used for reliable replication behavior, but log volume and operational requirements should be evaluated.'
            ),

            jsonb_build_object(
                'type','command',
                'title','4. Check Binary Logging Configuration',
                'command','SHOW VARIABLES LIKE ''log_bin''; SHOW VARIABLES LIKE ''binlog_format'';',
                'body','These queries check whether binary logging is enabled and identify the configured format. Configuration changes can require restart depending on the variable and MySQL version. Verify the deployed server behavior before planning changes.'
            ),

            jsonb_build_object(
                'type','command',
                'title','5. Inspect Binary Log Files',
                'command','SHOW BINARY LOGS;',
                'body','SHOW BINARY LOGS lists binary log files known to the server and their sizes. The command requires appropriate privileges. Review available disk capacity and retention policies before manually managing logs.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','6. Binary Log Rotation and Retention',
                'body','MySQL rotates binary logs when configured conditions are met and during relevant server operations. Retention settings determine how long logs remain available. Expiring logs too early can break replica recovery or point-in-time recovery. Retention must be aligned with backup schedules and recovery objectives.'
            ),

            jsonb_build_object(
                'type','command',
                'title','7. Inspect Binary Log Position',
                'command','SHOW MASTER STATUS;',
                'body','This command reports the current binary log file and position on MySQL versions that support the legacy naming. Newer MySQL versions also support SHOW BINARY LOG STATUS. Confirm the command supported by your deployed release and use consistent coordinates when configuring replication or recovery.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','8. InnoDB Redo Log Fundamentals',
                'body','Redo logging records changes required to reproduce modifications during crash recovery. It allows InnoDB to acknowledge transactional work without immediately flushing every modified data page. Redo logging works together with checkpoints and data-file flushing.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','9. Redo Log and Checkpoints',
                'body','InnoDB tracks the relationship between redo log progress and data pages flushed to storage. Checkpoints indicate progress in making changes persistent in data files. If checkpoint progress falls behind, redo space pressure and write activity can become operational concerns.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','10. Undo Logs and Rollback',
                'body','Undo information stores older row versions and supports transaction rollback. It also enables consistent reads under MVCC. Long-running transactions can prevent old versions from being purged, leading to increased undo history and additional storage pressure.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','11. Crash Recovery Process',
                'body','After an unexpected restart, InnoDB performs crash recovery using redo information to reapply required changes and transaction state to handle incomplete work. Recovery time depends on workload, redo activity, storage performance and the amount of outstanding work.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','12. Binary Log and Redo Log Differences',
                'body','Binary logs record logical database events for replication and point-in-time recovery. InnoDB redo logs support physical crash recovery within the storage engine. Binary logs are managed at the MySQL server level, while redo logs are part of InnoDB internal recovery architecture. A backup strategy should account for both where required.'
            ),

            jsonb_build_object(
                'type','command',
                'title','13. Inspect Binary Log Events',
                'command','SHOW BINLOG EVENTS LIMIT 20;',
                'body','This command displays events from the current or selected binary log, depending on syntax and version. Use it to investigate event types and positions. For detailed offline inspection, mysqlbinlog can decode binary log files when access to those files is available.'
            ),

            jsonb_build_object(
                'type','command',
                'title','14. Inspect Logging and Transaction Status',
                'command','SHOW GLOBAL STATUS LIKE ''Binlog%''; SHOW ENGINE INNODB STATUS;',
                'body','These commands provide binary-log-related status counters and InnoDB diagnostic information. Available status variables vary by version. Capture repeated samples and correlate them with workload, storage metrics and replication status.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','15. Binary Log Disk Growth',
                'body','Unexpected binary log growth can result from high write volume, long retention, replica delays or incorrect expiration settings. Review SHOW BINARY LOGS, replication health, backup requirements and disk usage. Do not manually delete active binary log files from the filesystem. Use supported MySQL purge operations only after confirming that replicas and recovery processes no longer need the files.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','16. Recovery and Logging Failure Scenarios',
                'body','Recovery problems may result from missing binary logs, incomplete backups, insufficient storage, damaged files or incompatible restore procedures. Validate backups, log continuity and recovery commands in a separate environment. Preserve original evidence and avoid overwriting the only available recovery copy.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','17. Practical Logging Investigation',
                'body','On a non-production MySQL instance, inspect log_bin, binlog_format and SHOW BINARY LOGS. Review InnoDB status and identify redo and transaction information. Document which logs are available, their purpose and the retention requirements for replication and point-in-time recovery. Do not purge logs during this exercise.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','18. DBA Interview Questions',
                'body','1. What is the binary log used for? 2. Differentiate STATEMENT and ROW formats. 3. Explain the difference between binary logs and redo logs. 4. What is undo information used for? 5. How does InnoDB perform crash recovery? 6. What is a binary log position? 7. Why can aggressive log expiration break recovery? 8. How would you investigate binary log disk growth?'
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
            WHERE l.module_id = tm.module_id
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
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'MySQL Replication Architecture and Fundamentals'::text AS title,
        'mysql-replication-architecture-fundamentals'::text AS slug,
        'Understand MySQL source-replica architecture, binary log replication, GTIDs, replication threads, consistency, lag and operational troubleshooting.'::text AS summary,
        'intermediate'::text AS difficulty,
        60::integer AS estimated_minutes,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. Introduction to MySQL Replication',
                'body','MySQL replication copies database changes from a source server to one or more replicas. It supports read scaling, reporting workloads, disaster recovery architectures and data distribution. Replication is not a replacement for independent backups because logical errors and unwanted changes can also propagate.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. Source and Replica Architecture',
                'body','The source records changes in its binary log. A replica retrieves the relevant events, records them in its relay log and applies them to its own data. Modern MySQL documentation uses source and replica terminology; older versions and tools may still display master and slave terminology.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. Binary Log Replication Flow',
                'body','A transaction commits on the source and produces binary log events. The replica I/O receiver retrieves events from the source and stores them in relay logs. The SQL applier processes the relay log events and applies changes locally. The exact implementation depends on replication mode and server version.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','4. Replica I/O Receiver Thread',
                'body','The replica I/O receiver connects to the source and retrieves binary log events. It writes received events into relay log files. Network interruptions, authentication errors, source availability and replication configuration can affect this process.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','5. Replica SQL Applier',
                'body','The SQL applier reads events from relay logs and applies them to the replica. It can encounter data conflicts, missing objects, unsupported statements or resource pressure. Parallel replication can improve throughput for suitable workloads but introduces additional scheduling and ordering considerations.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','6. Relay Logs',
                'body','Relay logs are local files on a replica that store events received from the source before application. They allow retrieval and application to progress independently. A replica that stops applying events can accumulate relay logs and consume disk space.'
            ),

            jsonb_build_object(
                'type','command',
                'title','7. Inspect Replication Status',
                'command','SHOW REPLICA STATUS\\G',
                'body','On supported MySQL versions, this command displays replica configuration and status, including receiver and applier state, source log coordinates, relay log information and replication errors. Some older releases use SHOW SLAVE STATUS. Use the syntax supported by your deployed version.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','8. Replication Coordinates',
                'body','File-and-position replication identifies progress using binary log file names and positions. The replica tracks the source coordinates associated with received and applied events. Correct coordinates are important when configuring or recovering replication.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','9. Global Transaction Identifiers',
                'body','GTID-based replication identifies transactions using globally unique transaction identifiers. GTIDs simplify failover and replica provisioning by reducing reliance on manually tracking file-and-position coordinates. GTID configuration must be planned consistently across participating servers.'
            ),

            jsonb_build_object(
                'type','command',
                'title','10. Inspect GTID Configuration',
                'command','SHOW VARIABLES LIKE ''gtid_mode''; SHOW VARIABLES LIKE ''enforce_gtid_consistency''; SELECT @@GLOBAL.gtid_executed;',
                'body','These queries inspect GTID-related settings and the set of executed GTIDs. Confirm the server version and topology before changing GTID settings. Enabling GTID in an established topology requires a carefully planned transition.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','11. Replication Consistency',
                'body','Replication consistency depends on transaction ordering, logging format, source and replica configuration, and the workload. ROW-based logging records row changes and generally provides predictable replication behavior. Applications should not assume a replica immediately reflects every transaction committed on the source.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','12. Replication Lag',
                'body','Replication lag describes how far a replica is behind the source in processing changes. Lag can arise from heavy source writes, slow replica storage, insufficient CPU, long-running transactions, network delays or applier contention. Seconds-behind metrics are useful but do not describe every form of replication delay accurately.'
            ),

            jsonb_build_object(
                'type','command',
                'title','13. Inspect Replication-Related Status',
                'command','SHOW GLOBAL STATUS LIKE ''Threads_running''; SHOW GLOBAL STATUS LIKE ''Questions'';',
                'body','These counters provide general server activity information that can help assess workload pressure. Combine them with replica status, operating-system metrics and query analysis. They are not direct substitutes for replication-lag measurements.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','14. Read Scaling and Replica Workloads',
                'body','Read replicas can serve reporting, analytics and selected application reads. Applications must account for replication delay and read-after-write consistency requirements. Long-running reports can also compete with replication appliers for CPU, memory and storage I/O.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','15. Replication Stopped or Broken',
                'body','If replication stops, inspect receiver and applier status, last error numbers and messages, source connectivity, authentication, relay logs and available disk space. Identify the failing stage before attempting repair. Do not skip transactions or reset replication metadata without understanding the data-consistency impact.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','16. High Replication Lag',
                'body','Investigate source transaction volume, replica CPU and I/O, long-running transactions, applier worker utilization, network conditions and lock contention. Compare received and executed transaction progress. Avoid assuming that increasing parallel workers alone will resolve lag; identify the actual bottleneck.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','17. Practical Replication Architecture Exercise',
                'body','In a non-production lab, draw a source-replica architecture showing binary logs, receiver thread, relay logs and SQL applier. Inspect a configured replica with SHOW REPLICA STATUS\\G. Identify connection status, applier status, errors and progress indicators. Do not change replication configuration on production servers.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','18. DBA Interview Questions',
                'body','1. Explain MySQL replication architecture. 2. What is the role of the receiver thread? 3. What is a relay log? 4. Differentiate file-position and GTID replication. 5. What causes replication lag? 6. Why is replication not a backup? 7. How would you investigate a stopped replica? 8. What risks arise when reading from an asynchronous replica?'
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
            WHERE l.module_id = tm.module_id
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
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL GTID, Binary Log Coordinates and Replication Consistency'::text AS title,
        'mysql-gtid-binary-log-coordinates-replication-consistency'::text AS slug,
        'Understand GTID-based replication, binary log positions, transaction identity, consistency checks and safe replication troubleshooting.'::text AS summary,
        'intermediate'::text AS difficulty,
        60 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. Why replication coordinates matter','body','MySQL replication requires a reliable way to identify which source transactions a replica has received and applied. Traditional file-and-position replication identifies progress using a binary log filename and byte position. GTID-based replication identifies transactions using globally unique transaction identifiers. Correct coordinate tracking helps DBAs configure replicas, diagnose lag, recover from interruptions and prevent skipped or duplicated transaction execution.'),
            jsonb_build_object('type','concept','title','2. Binary log file and position','body','The binary log records database changes in an ordered sequence of events. A replication coordinate consists of a binary log file name and a position within that file. A replica uses these coordinates to request events from the source. The coordinate represents a location in the binary log stream, not a row number or application transaction count. File rotation creates new binary log files.'),
            jsonb_build_object('type','command','title','3. Inspect binary logging configuration','body','SHOW VARIABLES LIKE ''log_bin''; SHOW VARIABLES LIKE ''log_bin_basename''; SHOW VARIABLES LIKE ''binlog_format''; SHOW VARIABLES LIKE ''server_id'';','note','Run on the MySQL server. Binary logging must be enabled on a source that provides binary log events to replicas.'),
            jsonb_build_object('type','command','title','4. Inspect the current binary log coordinate','body','SHOW BINARY LOG STATUS;','note','Use on MySQL versions that support SHOW BINARY LOG STATUS, including MySQL 8.4. Older releases commonly use SHOW MASTER STATUS. Check the server version and available syntax before relying on either command.'),
            jsonb_build_object('type','concept','title','5. Understanding GTID','body','A Global Transaction Identifier uniquely identifies a committed transaction within a MySQL replication topology. A GTID has the form source_uuid:transaction_number. The source UUID identifies the originating MySQL server, while the sequence number identifies the transaction from that source. GTIDs allow replicas to track transaction history without depending solely on binary log filenames and positions.'),
            jsonb_build_object('type','concept','title','6. GTID sets','body','A GTID set represents one or more intervals of transactions from one or more source UUIDs. MySQL uses GTID sets to describe transaction history and compare executed or available transactions. A GTID set can contain multiple UUID entries and ranges. Understanding the set is essential when investigating replication gaps, failover readiness and replica provisioning.'),
            jsonb_build_object('type','command','title','7. Inspect GTID configuration and transaction history','body','SHOW VARIABLES LIKE ''gtid_mode''; SHOW VARIABLES LIKE ''enforce_gtid_consistency''; SELECT @@GLOBAL.gtid_executed; SELECT @@GLOBAL.gtid_purged;','note','gtid_executed describes GTIDs executed by the server. gtid_purged describes purged GTIDs that are no longer available in the server binary logs.'),
            jsonb_build_object('type','concept','title','8. GTID-based replication workflow','body','With GTID-based auto-positioning, a replica communicates its executed GTID set to the source. The source determines which transactions the replica still needs and sends the required events when they remain available. This reduces the need for manually calculating binary log coordinates during routine provisioning and recovery. It does not eliminate the need to validate data consistency and binary log retention.'),
            jsonb_build_object('type','command','title','9. Configure GTID auto-positioning','body','CHANGE REPLICATION SOURCE TO SOURCE_HOST=''source.example.internal'', SOURCE_PORT=3306, SOURCE_USER=''replication_user'', SOURCE_PASSWORD=''replace_with_secret'', SOURCE_AUTO_POSITION=1;','note','Illustrative MySQL 8.0+ syntax. Configure credentials securely and use an approved secret-management process. Older versions use CHANGE MASTER TO terminology. This command changes replication configuration; validate the target and maintenance plan first.'),
            jsonb_build_object('type','concept','title','10. File-position versus GTID replication','body','File-position replication depends on the source binary log filename and position. GTID replication tracks transaction identities and can automatically locate missing transactions. File-position replication can be useful in legacy environments or special recovery scenarios. GTID is generally easier to manage in modern topologies, but requires compatible configuration and careful transaction-history management.'),
            jsonb_build_object('type','troubleshooting','title','11. Replica cannot find requested binary log events','symptoms','Replication stops because the source no longer has the binary log file or events requested by the replica.','diagnosis','Review replica error details, source binary log inventory, binary log expiration settings and the replica executed GTID set. Determine whether the missing transactions have been purged.','resolution','If required transactions are unavailable, provision the replica again from a consistent backup or snapshot and configure replication from a valid starting point. Do not guess a new position or skip unknown transactions.'),
            jsonb_build_object('type','troubleshooting','title','12. GTID consistency errors','symptoms','Transactions fail under GTID consistency enforcement or replication reports GTID-related errors.','diagnosis','Inspect the exact server error, GTID mode, enforce_gtid_consistency setting, transaction statements and replication topology. Some statement patterns and storage-engine combinations can be incompatible with GTID consistency requirements.','resolution','Correct the transaction pattern or application behavior, validate the required configuration transition procedure and test in a non-production environment. Avoid disabling consistency enforcement as an immediate workaround.'),
            jsonb_build_object('type','concept','title','13. Replication consistency and data correctness','body','A replica reporting no replication error does not prove that its data is identical to the source. Differences can arise from skipped transactions, manual writes, non-deterministic operations, incorrect filters or earlier recovery mistakes. Validate replication status and use an approved data-comparison process for critical databases.'),
            jsonb_build_object('type','command','title','14. Inspect replica execution status','body','SHOW REPLICA STATUS\\G','note','This is a MySQL command-line client display terminator. It is not portable SQL syntax for every SQL editor. Older MySQL versions use SHOW SLAVE STATUS. Review receiver and applier status, source coordinates, retrieved and executed GTID sets, and last error fields.'),
            jsonb_build_object('type','exercise','title','15. Exercise: compare source and replica GTID sets','body','On the source and replica, capture @@GLOBAL.gtid_executed. Compare the sets and identify transactions present on the source but not yet executed on the replica. Investigate whether the difference represents normal replication delay or a genuine gap. Do not manually modify GTID history during this exercise.'),
            jsonb_build_object('type','exercise','title','16. Exercise: investigate a purged transaction','body','Assume a replica requests transactions that have already been purged from the source binary logs. Document the evidence you would collect, how you would determine whether the required transactions are recoverable elsewhere, and how you would rebuild the replica from a consistent backup if necessary.'),
            jsonb_build_object('type','interview','title','17. DBA interview questions','body','1. What is a GTID in MySQL? 2. What information does a binary log file-position coordinate contain? 3. How does SOURCE_AUTO_POSITION work? 4. What is the difference between gtid_executed and gtid_purged? 5. Why can a replica require reprovisioning after binary logs are purged? 6. Does a healthy replication status guarantee identical source and replica data?'),
            jsonb_build_object('type','concept','title','18. Production DBA checklist','body','Before changing replication coordinates or GTID configuration, capture source and replica status, server UUIDs, executed GTID sets, available binary logs and recent errors. Confirm backup consistency, retention requirements, server versions and topology. Never skip transactions or manipulate GTID history without a documented recovery plan, impact assessment and validation.')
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
    COALESCE((
        SELECT MAX(l.sort_order) + 1
        FROM public.lessons l
        WHERE l.module_id = ld.module_id
    ), 1),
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
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Group Replication and InnoDB Cluster Architecture'::text AS title,
        'mysql-group-replication-innodb-cluster-architecture'::text AS slug,
        'Learn MySQL Group Replication, quorum, distributed consistency, InnoDB Cluster components, failure handling and production operations.'::text AS summary,
        'advanced'::text AS difficulty,
        70 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. Group Replication overview','body','MySQL Group Replication is a distributed database replication technology that coordinates transactions across a group of MySQL servers. Members exchange information and use group communication to coordinate transaction delivery and certification. It supports single-primary and multi-primary operating modes. It is commonly used as the replication foundation for MySQL InnoDB Cluster.'),
            jsonb_build_object('type','concept','title','2. Group membership and communication','body','A Group Replication group consists of participating MySQL members identified by server UUIDs. Members communicate through the group communication system and maintain group membership information. Membership changes occur when servers join, leave or are expelled. A DBA must monitor membership health and ensure that network communication is reliable between members.'),
            jsonb_build_object('type','concept','title','3. Single-primary mode','body','In single-primary mode, one member accepts application writes while other members act as secondaries. The primary coordinates write transactions through the group. When the primary becomes unavailable, the group can elect another eligible member. This model simplifies write routing and reduces conflicts compared with unrestricted multi-primary writes.'),
            jsonb_build_object('type','concept','title','4. Multi-primary mode','body','In multi-primary mode, multiple group members can accept writes. Transactions are certified to detect conflicts before they are committed across the group. Conflicting transactions can be rejected, requiring application retry handling. Multi-primary operation requires careful application design, key distribution and awareness of certification conflicts.'),
            jsonb_build_object('type','concept','title','5. Transaction certification','body','Group Replication uses transaction certification to determine whether concurrent transactions can be committed consistently across the group. Certification considers transaction write sets and ordering information. A transaction that conflicts with an already certified transaction may be rejected. Applications must handle retryable transaction failures safely.'),
            jsonb_build_object('type','concept','title','6. Quorum and majority','body','Group membership decisions rely on a majority of participating members. A group with a majority can continue membership decisions, while a group without quorum may become unable to make progress safely. A three-member group can generally tolerate one unavailable member while retaining a majority. Network partitions must be treated as serious availability events.'),
            jsonb_build_object('type','command','title','7. Inspect Group Replication configuration','body','SHOW VARIABLES LIKE ''group_replication%'';','note','Review the actual configuration and version-specific defaults. Important settings include group name, local address, communication stack, seeds, consistency mode and recovery configuration. Do not copy example addresses into production.'),
            jsonb_build_object('type','command','title','8. Inspect group member health','body','SELECT MEMBER_ID, MEMBER_HOST, MEMBER_PORT, MEMBER_STATE, MEMBER_ROLE, MEMBER_VERSION FROM performance_schema.replication_group_members;','note','This Performance Schema table provides the current group membership view. Check member state and role rather than relying only on process availability.'),
            jsonb_build_object('type','concept','title','9. Member states','body','Group members can move through states such as joining, recovering, online and error-related states. A joining member must obtain the required transactions before it becomes fully operational. A member in recovery is not equivalent to a healthy online member. Investigate state transitions, recovery progress and communication errors.'),
            jsonb_build_object('type','concept','title','10. Distributed recovery','body','When a member joins or rejoins a group, distributed recovery brings it up to date. MySQL can use available binary logs from donors or a state transfer mechanism depending on configuration and available history. Recovery may fail if required transactions are unavailable. Ensure binary log retention and recovery credentials are designed for expected outages.'),
            jsonb_build_object('type','concept','title','11. InnoDB Cluster architecture','body','MySQL InnoDB Cluster combines Group Replication with MySQL Shell administration and MySQL Router connectivity. Group Replication provides the replication and membership foundation. MySQL Shell manages cluster lifecycle operations. MySQL Router directs client connections to appropriate cluster members.'),
            jsonb_build_object('type','concept','title','12. MySQL Router responsibilities','body','MySQL Router provides an application connection layer that routes client connections according to cluster metadata and routing configuration. In a single-primary cluster, read-write traffic is directed to the primary while read-only traffic can be directed to secondary members. Applications should use Router endpoints rather than hardcoding individual database members where appropriate.'),
            jsonb_build_object('type','concept','title','13. MySQL Shell administration','body','MySQL Shell provides cluster administration through its AdminAPI. DBAs can create clusters, add or remove instances, inspect cluster status and perform supported topology changes. AdminAPI operations should be executed with appropriate privileges and after reviewing the cluster health and intended change.'),
            jsonb_build_object('type','command','title','14. Example cluster administration commands','body','mysqlsh --uri admin@db-node-1.example.internal:3306;\\n\\n\\connect admin@db-node-1.example.internal:3306;\\n\\nvar cluster = dba.getCluster();\\ncluster.status();','note','These are MySQL Shell examples, not PostgreSQL SQL. Run in the JavaScript mode of MySQL Shell with appropriate credentials. The cluster object is available only when connecting to a configured InnoDB Cluster.'),
            jsonb_build_object('type','troubleshooting','title','15. Group loses quorum','symptoms','Members become unavailable for group operations or the cluster cannot accept writes after multiple member or network failures.','diagnosis','Inspect performance_schema.replication_group_members, member error logs, network connectivity and the number of reachable members. Determine whether the failure is caused by server outages, network partitioning or communication configuration.','resolution','Restore connectivity or recover members using the documented Group Replication recovery procedure. Do not force a new primary or bootstrap a group without confirming the state of every member and the risk of divergent histories.'),
            jsonb_build_object('type','troubleshooting','title','16. Member stuck in recovery','symptoms','A member remains in a recovery state and does not become online.','diagnosis','Inspect recovery status, donor availability, binary log retention, distributed recovery credentials, network access and server logs. Determine whether the required transaction history is still available.','resolution','Correct the underlying connectivity or recovery configuration. If the required history is unavailable, use an approved instance reprovisioning and rejoin procedure. Verify that the member reaches ONLINE before routing production traffic to it.'),
            jsonb_build_object('type','exercise','title','17. Exercise: design a three-member cluster','body','Design a three-member single-primary InnoDB Cluster. Document member addresses, network requirements, MySQL Router endpoints, recovery approach, monitoring checks and failure scenarios. Explain what happens when one member fails and what happens when the group loses its majority.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What is MySQL Group Replication? 2. What is the difference between single-primary and multi-primary modes? 3. What is transaction certification? 4. Why is quorum important? 5. What is distributed recovery? 6. What are the responsibilities of MySQL Shell and MySQL Router?')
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
    COALESCE((
        SELECT MAX(l.sort_order) + 1
        FROM public.lessons l
        WHERE l.module_id = ld.module_id
    ), 1),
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
      AND lm.title = 'DBA Fundamentals and Architecture'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL InnoDB ClusterSet, Replica Sets and Disaster Recovery'::text AS title,
        'mysql-innodb-clusterset-replica-sets-disaster-recovery'::text AS slug,
        'Understand MySQL InnoDB ClusterSet, asynchronous cluster replication, Replica Sets, disaster recovery architecture, failover planning and recovery validation.'::text AS summary,
        'advanced'::text AS difficulty,
        70 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. MySQL disaster recovery architecture','body','A MySQL disaster recovery design protects database services against failures that affect an entire site, region or infrastructure environment. A production architecture may combine local high availability with remote disaster recovery. The design must define recovery point objective, recovery time objective, data replication behavior, application routing and operational ownership.'),
            jsonb_build_object('type','concept','title','2. InnoDB Cluster versus ClusterSet','body','InnoDB Cluster provides high availability using Group Replication within a cluster. InnoDB ClusterSet extends this architecture by connecting a primary InnoDB Cluster with one or more replica clusters in different locations. ClusterSet is designed to support disaster recovery across locations while retaining the cluster-level high availability capabilities of each InnoDB Cluster.'),
            jsonb_build_object('type','concept','title','3. ClusterSet architecture','body','An InnoDB ClusterSet contains a primary cluster and replica clusters. The primary cluster accepts application writes. Changes are replicated asynchronously to replica clusters. Each cluster has its own Group Replication membership. This creates a layered architecture: Group Replication provides local cluster coordination, while ClusterSet replication distributes changes between clusters.'),
            jsonb_build_object('type','concept','title','4. Asynchronous replication between clusters','body','Replication between ClusterSet clusters is asynchronous. A replica cluster can therefore lag behind the primary cluster. During a primary-site failure, recent transactions may not yet have reached the replica cluster. The DBA must understand this data-loss exposure and communicate the expected recovery point based on observed replication delay.'),
            jsonb_build_object('type','concept','title','5. InnoDB ReplicaSet overview','body','MySQL InnoDB ReplicaSet manages a source and one or more replicas using asynchronous replication. It is a different topology from InnoDB Cluster, which uses Group Replication. ReplicaSet can provide read scaling and a managed source-replica topology, but it does not provide the same automatic group membership and quorum behavior as Group Replication.'),
            jsonb_build_object('type','concept','title','6. Choosing the right topology','body','Use InnoDB Cluster when local high availability and Group Replication coordination are required. Consider ClusterSet when disaster recovery across separate locations is required. Consider ReplicaSet for a managed asynchronous source-replica architecture when its failover and consistency characteristics meet requirements. Evaluate application write behavior, network latency, operational complexity and recovery objectives.'),
            jsonb_build_object('type','command','title','7. Inspect ClusterSet status using MySQL Shell','body','var clusterSet = dba.getClusterSet();\\nclusterSet.status();','note','Run in MySQL Shell JavaScript mode while connected to a member of a configured InnoDB ClusterSet. This is an AdminAPI command, not a SQL statement. Review the returned cluster roles, status and replication information.'),
            jsonb_build_object('type','concept','title','8. Primary cluster responsibilities','body','The primary cluster is the active write location in a ClusterSet. Applications normally send write traffic to this cluster through the supported routing architecture. The primary cluster must be monitored for member health, transaction processing, storage capacity and outbound replication health. Its availability and replication history influence disaster recovery readiness.'),
            jsonb_build_object('type','concept','title','9. Replica cluster responsibilities','body','A replica cluster receives transactions from the primary cluster and maintains a copy of the database workload. It should be monitored for replication delay, member health, storage capacity and recovery readiness. A replica cluster is not automatically equivalent to a fully active production site; application routing and promotion procedures must be designed and tested.'),
            jsonb_build_object('type','concept','title','10. Planned switchover','body','A planned ClusterSet switchover moves the primary role to a selected replica cluster under controlled conditions. The operation should account for replication synchronization, application write traffic, routing changes and validation. Planned switchover is preferable for scheduled maintenance because the DBA can coordinate the transition and reduce uncertainty.'),
            jsonb_build_object('type','concept','title','11. Emergency failover','body','An emergency ClusterSet failover promotes an eligible replica cluster when the original primary cluster is unavailable or cannot safely continue operating. Because replication is asynchronous, some transactions may be missing. The DBA must assess the last received and applied transactions, document possible data loss and prevent the former primary from accepting conflicting writes when it returns.'),
            jsonb_build_object('type','troubleshooting','title','12. Replica cluster replication delay','symptoms','A remote replica cluster falls increasingly behind the primary cluster.','diagnosis','Inspect ClusterSet status, replication channel health, network latency, source workload, replica apply capacity and storage performance. Identify whether the delay is caused by network transfer, transaction apply throughput or resource saturation.','resolution','Resolve the bottleneck, validate replication recovery and confirm that the replica cluster is receiving and applying transactions. Reassess recovery objectives using measured lag rather than assumed replication speed.'),
            jsonb_build_object('type','troubleshooting','title','13. Disaster recovery promotion risk','symptoms','The primary site is unavailable and the organization needs to activate a remote replica cluster.','diagnosis','Confirm the actual primary-site failure, replica cluster health, last replicated transactions, possible data loss and whether the former primary can still accept writes. Check network isolation and the approved incident decision process.','resolution','Follow the documented ClusterSet emergency failover procedure using MySQL Shell AdminAPI. Ensure the old primary is prevented from creating a conflicting write history. Validate application connectivity and data integrity after promotion.'),
            jsonb_build_object('type','concept','title','14. RPO and RTO planning','body','Recovery point objective defines the acceptable amount of data loss measured in time. Recovery time objective defines the maximum acceptable time to restore service. Asynchronous replication can produce non-zero data loss during an emergency failover. Measure replication lag, test promotion procedures and include application recovery time in the RTO calculation.'),
            jsonb_build_object('type','concept','title','15. Returning the former primary site','body','After a disaster recovery event, the former primary site must not simply resume production writes. It must be assessed, reconciled with the new primary history and reintroduced using the supported recovery workflow. Depending on its state, it may need to be reprovisioned or rejoined as a replica cluster. Validate topology and application routing before considering recovery complete.'),
            jsonb_build_object('type','exercise','title','16. Exercise: regional outage','body','Design a ClusterSet with one primary cluster and one remote replica cluster. Simulate a regional outage. Document how you would assess replication lag, decide whether to fail over, isolate the former primary, route application traffic and validate the recovered service.'),
            jsonb_build_object('type','exercise','title','17. Exercise: test disaster recovery readiness','body','Create a DR test checklist containing cluster health, replication status, backup availability, application connection validation, DNS or Router routing, RPO measurement, RTO measurement and post-failover data validation. Identify the evidence that must be captured for an audit.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What is MySQL InnoDB ClusterSet? 2. How does it differ from InnoDB Cluster? 3. Why can asynchronous replication cause data loss during emergency failover? 4. What is the difference between switchover and failover? 5. What is MySQL InnoDB ReplicaSet? 6. How do you prevent split-brain after a regional failure?')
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
    COALESCE((
        SELECT MAX(l.sort_order) + 1
        FROM public.lessons l
        WHERE l.module_id = ld.module_id
    ), 1),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);

