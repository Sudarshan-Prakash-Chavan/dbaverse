WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Capacity Planning and Production Best Practices'
    LIMIT 1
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
    'PostgreSQL Capacity Planning, Workload Forecasting and Resource Management',
    'postgresql-capacity-planning-workload-forecasting-resource-management',
    'Learn PostgreSQL production capacity planning, database growth forecasting, CPU and memory sizing, storage planning, workload analysis and resource management.',
    jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Introduction to PostgreSQL Capacity Planning',
            'body', 'Capacity planning ensures that PostgreSQL infrastructure can support current workloads and expected business growth. A DBA must evaluate CPU, memory, storage, IOPS, network capacity, connections, transaction throughput and replication requirements. Capacity planning is an ongoing process based on actual workload measurements, historical trends and future business projections.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Understand the Main Capacity Dimensions',
            'body', 'PostgreSQL capacity is not determined by database size alone. CPU capacity influences query execution and concurrency. Memory affects caching and query operations. Storage capacity includes tables, indexes, WAL, temporary files and backups. IOPS and latency influence database response time. Network throughput affects client communication and replication. Connection capacity affects application concurrency.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Collect PostgreSQL Database Size',
            'body', 'Measure the size of every database in the PostgreSQL cluster.',
            'code', 'SELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size, pg_database_size(datname) AS size_bytes FROM pg_database WHERE datallowconn ORDER BY pg_database_size(datname) DESC;',
            'explanation', 'Use this as a baseline for database growth analysis. Database size does not include every external dependency such as backup archives or separate WAL archive storage.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Identify Largest Tables and Indexes',
            'body', 'Identify the largest user tables and their associated index sizes.',
            'code', 'SELECT schemaname, relname, pg_size_pretty(pg_relation_size(relid)) AS table_size, pg_size_pretty(pg_indexes_size(relid)) AS indexes_size, pg_size_pretty(pg_total_relation_size(relid)) AS total_size FROM pg_stat_user_tables ORDER BY pg_total_relation_size(relid) DESC LIMIT 30;',
            'explanation', 'Large tables and indexes can dominate storage consumption. Track their growth over time and identify tables that require partitioning, archiving or retention-policy improvements.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Database Growth Forecasting',
            'body', 'Collect database size measurements at regular intervals and calculate growth over daily, weekly and monthly periods. Identify seasonal workload changes, business expansion and unusually rapid growth. A simple linear forecast can be useful initially, but production planning should also consider workload changes, retention policies, index growth and operational headroom.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '6. Calculate Storage Growth',
            'body', 'Scenario: A database currently occupies 500 GB and has grown by approximately 25 GB per month over the last four months. Calculate projected size after 6 and 12 months using a linear estimate. Then add a capacity reserve for maintenance, temporary files, WAL and unexpected workload growth. Explain why the projected database size is not the same as the required infrastructure storage capacity.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. CPU Capacity Planning',
            'body', 'CPU requirements depend on query complexity, concurrent sessions, transaction rate, parallel execution, background workers and maintenance activity. High CPU utilization may indicate expensive queries, inefficient execution plans, excessive concurrency or insufficient compute resources. Establish normal utilization baselines and evaluate sustained saturation rather than reacting to isolated spikes.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Inspect Active Database Workload',
            'body', 'Review active sessions and query execution duration.',
            'code', 'SELECT state, wait_event_type, wait_event, count(*) AS session_count FROM pg_stat_activity WHERE backend_type = ''client backend'' GROUP BY state, wait_event_type, wait_event ORDER BY session_count DESC;',
            'explanation', 'Session counts help identify workload patterns and wait categories. Combine database observations with operating system CPU monitoring to understand actual compute pressure.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Memory Capacity Planning',
            'body', 'PostgreSQL memory planning includes shared_buffers, operating system page cache, work_mem, maintenance_work_mem and memory used by backend processes. work_mem is not a single global memory pool; individual operations can allocate memory, and multiple sessions may execute multiple operations concurrently. Avoid increasing work_mem based only on one slow query.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Review Important Memory Parameters',
            'body', 'Inspect the main PostgreSQL memory settings.',
            'code', 'SELECT name, setting, unit, source, pending_restart FROM pg_settings WHERE name IN (''shared_buffers'', ''work_mem'', ''maintenance_work_mem'', ''effective_cache_size'', ''temp_buffers'') ORDER BY name;',
            'explanation', 'Review these settings alongside operating system memory, concurrent workload and query plans. effective_cache_size is a planner estimate, not memory reserved by PostgreSQL.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Storage and IOPS Planning',
            'body', 'Storage planning must consider both capacity and performance. Database data, indexes, WAL, temporary files and maintenance operations can compete for storage. A system may have sufficient free disk space but still experience high latency because of inadequate IOPS or throughput. Monitor read and write latency, queue depth, storage utilization and peak workload requirements.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Inspect PostgreSQL Storage Consumption',
            'body', 'Review database-level relation storage and temporary file statistics.',
            'code', 'SELECT datname, temp_files, pg_size_pretty(temp_bytes) AS temporary_bytes, deadlocks, blk_read_time, blk_write_time FROM pg_stat_database ORDER BY temp_bytes DESC;',
            'explanation', 'Temporary file statistics can indicate queries spilling to disk. Block read and write timing depends on track_io_timing configuration. Compare cumulative statistics across known time intervals rather than treating them as instantaneous measurements.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. Connection Capacity and Concurrency',
            'body', 'Each PostgreSQL connection has resource overhead. Increasing max_connections without understanding memory and workload can reduce overall stability. Use application connection pools, sensible pool limits and workload isolation. Consider PgBouncer where appropriate. Capacity planning must distinguish application connections, active queries and idle sessions.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '14. Calculate Connection Utilization',
            'body', 'Compare current connection usage with the configured maximum.',
            'code', 'SELECT current_setting(''max_connections'')::integer AS max_connections, count(*) AS current_connections, count(*) FILTER (WHERE state = ''active'') AS active_connections, count(*) FILTER (WHERE state = ''idle'') AS idle_connections, count(*) FILTER (WHERE state = ''idle in transaction'') AS idle_in_transaction FROM pg_stat_activity;',
            'explanation', 'Monitor connection trends during peak business periods. Reserved connection slots and role-level limits can affect practical application capacity.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Replication and Backup Capacity Planning',
            'body', 'High availability and disaster recovery introduce additional capacity requirements. Replicas need storage, CPU, memory and network capacity. Replication slots can retain WAL when consumers fall behind. Backups require separate storage and sufficient throughput. Plan for base backup operations, WAL archives, retention periods, restore testing and temporary recovery infrastructure.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. Establish Capacity Thresholds and Alerts',
            'body', 'Define warning and critical thresholds for storage utilization, CPU, memory, connections, replication lag, WAL retention and backup storage. Thresholds should reflect workload characteristics and available response time. Use trend-based alerts for gradual growth and immediate alerts for dangerous conditions. Every critical alert should have an owner, diagnostic procedure and escalation path.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '17. Hands-On Production Capacity Assessment',
            'body', 'Scenario: A PostgreSQL production database has grown from 300 GB to 450 GB in six months. CPU reaches 85 percent during peak hours, connection usage reaches 80 percent of the configured maximum and the standby experiences intermittent lag. Prepare a capacity assessment covering storage forecasting, CPU investigation, memory settings, connection pooling, replication resources, backup capacity and alert thresholds. Recommend short-term and long-term improvements with measurable validation criteria.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '18. Senior DBA Interview Questions',
            'body', '1. How do you perform PostgreSQL capacity planning? 2. How do you forecast database storage growth? 3. Why is work_mem dangerous to increase without workload analysis? 4. How do you distinguish CPU saturation from I/O bottlenecks? 5. How do connection pools improve capacity management? 6. How do replication slots affect storage planning? 7. What is the difference between storage capacity and IOPS? 8. How do you establish production capacity alerts? 9. How would you present a six-month infrastructure capacity forecast to management?'
        )

    ),
    75,
    'advanced',
    10,
    true
FROM target_module tm
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-capacity-planning-workload-forecasting-resource-management'
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Capacity Planning and Production Best Practices'
    LIMIT 1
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
    'PostgreSQL Production Architecture, Infrastructure Sizing and Scalability',
    'postgresql-production-architecture-infrastructure-sizing-scalability',
    'Design scalable PostgreSQL production infrastructure, evaluate compute and storage sizing, plan workload growth, understand vertical and horizontal scaling, and establish resilient database architectures.',
    jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Production Database Architecture Fundamentals',
            'body', 'Production architecture defines how PostgreSQL compute, storage, networking, applications, monitoring, backups and recovery components work together. A good architecture must meet business requirements for availability, performance, security, scalability and recoverability. Begin with workload characteristics and service-level objectives rather than selecting infrastructure based only on database size.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Classify Database Workloads',
            'body', 'OLTP workloads typically involve many short transactions and concurrent users. OLAP workloads involve complex queries, aggregations and large scans. Mixed workloads combine transactional and reporting activity. Workload classification helps determine CPU, memory, storage, connection and replication requirements. Evaluate read/write ratios, transaction rates, query patterns, concurrency and peak periods.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '3. Workload Classification Exercise',
            'body', 'Scenario A: An online banking application executes many short account transactions. Scenario B: A reporting database runs complex monthly aggregations. Scenario C: An e-commerce platform handles transactions and operational analytics. Classify each workload and explain the infrastructure characteristics that would influence its design.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '4. Vertical Scaling and Horizontal Scaling',
            'body', 'Vertical scaling increases resources on an existing database server, such as CPU, RAM or storage performance. Horizontal scaling distributes work across multiple database instances, commonly through read replicas or application-level sharding. PostgreSQL supports read scaling with replicas, but replicas do not automatically provide transparent write scaling. Choose the architecture based on workload, consistency, operational complexity and application capabilities.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Compute Infrastructure Sizing',
            'body', 'Compute sizing should consider peak CPU demand, concurrent queries, query complexity, background workers, parallel execution, autovacuum and backup operations. A server that performs well during average traffic may become saturated during business peaks. Establish baseline and peak utilization, measure CPU saturation and test representative workload before selecting a production compute configuration.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '6. Inspect PostgreSQL Background Processes',
            'body', 'Inspect backend and background process activity.',
            'code', 'SELECT backend_type, state, count(*) AS process_count FROM pg_stat_activity GROUP BY backend_type, state ORDER BY process_count DESC;',
            'explanation', 'Use this to understand session distribution. It is not a complete CPU utilization measurement. Combine PostgreSQL statistics with operating system or infrastructure monitoring.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. Memory Architecture and Sizing Strategy',
            'body', 'PostgreSQL uses shared memory, backend-local memory, operating system caching and memory for query operations. shared_buffers is the primary PostgreSQL shared buffer cache. work_mem can be allocated by multiple operations in multiple sessions. maintenance_work_mem supports maintenance tasks. Memory sizing must account for concurrency, operating system requirements and other services running on the host.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Inspect Memory and Process Configuration',
            'body', 'Review memory settings and process limits.',
            'code', 'SELECT name, setting, unit, source, pending_restart FROM pg_settings WHERE name IN (''shared_buffers'', ''work_mem'', ''maintenance_work_mem'', ''effective_cache_size'', ''max_connections'', ''max_worker_processes'') ORDER BY name;',
            'explanation', 'Review the current settings before making changes. effective_cache_size is a planner estimate, not a memory allocation. Validate proposed values against actual host memory and concurrent workload.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Storage Architecture and Performance Sizing',
            'body', 'Storage architecture should consider capacity, throughput, IOPS, latency, durability and failure characteristics. Separate storage volumes may be appropriate for data, WAL and backups depending on infrastructure and operational requirements. Storage design should account for random reads, sequential writes, checkpoint activity, vacuum operations, temporary files and recovery workloads.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Inspect Database Storage Distribution',
            'body', 'Review database, table and index storage distribution.',
            'code', 'SELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size FROM pg_database WHERE datallowconn ORDER BY pg_database_size(datname) DESC;\nSELECT schemaname, relname, pg_size_pretty(pg_total_relation_size(relid)) AS total_size FROM pg_stat_user_tables ORDER BY pg_total_relation_size(relid) DESC LIMIT 20;',
            'explanation', 'Identify large databases and relations. Add historical measurements to understand growth. Current size alone does not establish storage performance or future capacity.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Network Architecture and Latency',
            'body', 'Network latency affects application response time, replication throughput and distributed application behaviour. Consider application-to-database distance, network bandwidth, firewall paths, DNS, encryption overhead and connection pooling. Keep latency-sensitive applications close to their database where architecture and compliance requirements allow. Test actual network performance rather than relying only on theoretical bandwidth.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. Read Scaling with PostgreSQL Replicas',
            'body', 'Read replicas distribute eligible read workloads away from the primary. Applications must tolerate replica lag and route queries appropriately. Not every read is safe on an asynchronous replica, particularly when immediate read-after-write consistency is required. Monitor replay lag, replica capacity, query performance and failover readiness.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '13. Assess Replication Health',
            'body', 'Inspect primary-side replication progress.',
            'code', 'SELECT application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, replay_lag FROM pg_stat_replication;',
            'explanation', 'Compare the LSN positions and connection state. Lag interval columns can be NULL in healthy or idle situations. Combine this query with workload and standby-side monitoring.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '14. Connection Pooling and Application Scalability',
            'body', 'Application connection pooling reduces the number of direct database connections and controls concurrency. PgBouncer is a common external pooling option. Pool sizing must consider transaction duration, workload class, connection limits and pooling mode. Transaction pooling changes session behaviour and may affect applications that depend on session-level state.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Partitioning and Data Scalability',
            'body', 'Partitioning divides a large logical table into smaller physical partitions. It can improve data lifecycle management and query performance when partition pruning is effective. Range, list and hash partitioning serve different use cases. Partitioning is not a substitute for appropriate indexes or query optimization. Design partition keys around real access patterns and retention requirements.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. High Availability and Infrastructure Resilience',
            'body', 'A production PostgreSQL design should address server failures, storage failures, network interruptions, availability-zone failures and regional disasters. Synchronous and asynchronous replication provide different commit and recovery characteristics. Backups and WAL archives remain necessary even when replicas exist. Design failure detection, fencing, failover and failback procedures before production deployment.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '17. Design a Scalable Production PostgreSQL Platform',
            'body', 'Scenario: An e-commerce platform expects transaction volume to double over the next year. Design a PostgreSQL platform with a primary, read replicas, connection pooling, backup infrastructure, monitoring and disaster recovery. Document compute sizing assumptions, memory strategy, storage performance, network architecture, consistency requirements, capacity alerts and scaling triggers. Explain how you would test the architecture before production rollout.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '18. Senior DBA Architecture Interview Questions',
            'body', '1. When would you choose vertical versus horizontal scaling? 2. How do you size PostgreSQL memory? 3. Why can increasing work_mem cause memory pressure? 4. How do you design read scaling with replicas? 5. What are the consistency implications of asynchronous replication? 6. When is partitioning useful? 7. How does connection pooling improve scalability? 8. What should a production database architecture include for regional disaster recovery? 9. How do you validate an infrastructure sizing recommendation?'
        )

    ),
    85,
    'advanced',
    20,
    true
FROM target_module tm
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-production-architecture-infrastructure-sizing-scalability'
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Capacity Planning and Production Best Practices'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Storage Forecasting, Data Lifecycle and Retention Architecture'::text AS title,
        'postgresql-storage-forecasting-data-lifecycle-retention-architecture'::text AS slug,
        'Learn to forecast PostgreSQL storage growth, analyze data lifecycle patterns, design retention policies and plan storage capacity for production databases.'::text AS summary,
        'advanced'::text AS difficulty,
        80::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type', 'concept',
                'title', '1. Understanding PostgreSQL storage growth',
                'body', 'PostgreSQL storage consumption includes table data, indexes, TOAST data, WAL, temporary files, replication-related retention, backups and operational overhead. Database size alone does not describe the complete storage requirement. Capacity planning must consider data growth, workload patterns, retention requirements, maintenance operations and available filesystem capacity.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '2. Measure database sizes',
                'code', 'SELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size FROM pg_database WHERE datallowconn ORDER BY pg_database_size(datname) DESC;',
                'explanation', 'This reports the current size of connectable databases. It provides a useful starting point for database-level capacity tracking, but does not include external backup storage or all operating-system storage consumption.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '3. Identify the largest tables',
                'code', 'SELECT schemaname, relname AS table_name, pg_size_pretty(pg_total_relation_size(relid)) AS total_size, pg_size_pretty(pg_relation_size(relid)) AS table_size, pg_size_pretty(pg_indexes_size(relid)) AS indexes_size FROM pg_catalog.pg_statio_user_tables ORDER BY pg_total_relation_size(relid) DESC LIMIT 20;',
                'explanation', 'This identifies large user tables and separates table storage from index storage. Total relation size includes associated TOAST and other relation forks where applicable. Review the largest objects to understand which data domains drive growth.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '4. Calculate historical growth',
                'body', 'Capture database and table sizes at consistent intervals. Calculate growth as the difference between two measurements and divide by elapsed days or months. Keep timestamps, environment details and measurement scope consistent. Sudden growth may result from normal business activity, bulk loads, index creation, table bloat, retained data or temporary operational changes.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '5. Forecast future storage requirements',
                'body', 'A simple linear forecast estimates future storage using observed average growth. For example, if a database grows by 12 GB per month, a basic six-month estimate adds approximately 72 GB. Real production growth may be seasonal or nonlinear, so include peak periods, business forecasts, planned features, index expansion and safety headroom.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'title', '6. Exercise: Build a storage forecast',
                'tasks', jsonb_build_array(
                    'Record database size at the start of each month.',
                    'Calculate monthly growth using consecutive measurements.',
                    'Calculate average growth over at least three periods.',
                    'Estimate storage required for the next six months.',
                    'Add separate allowances for indexes, WAL, maintenance and backup retention.',
                    'Document assumptions and forecast uncertainty.'
                ),
                'expected_outcome', 'A storage forecast with measured growth, projected demand and documented safety margins.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '7. Understand the data lifecycle',
                'body', 'Data lifecycle management defines how information is created, actively used, archived, retained and eventually deleted. Operational data may require fast access, while older records may be accessed less frequently. Retention decisions must account for business requirements, regulatory obligations, auditability, recovery objectives and application dependencies.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '8. Design a retention policy',
                'body', 'A retention policy defines which data is retained, for how long, where it is stored and how deletion is verified. Define retention by data category rather than applying one arbitrary period to every table. Confirm requirements with application owners, security teams, legal stakeholders and business owners before implementing deletion.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '9. Identify old records before retention changes',
                'code', 'SELECT date_trunc(''month'', created_at) AS data_month, count(*) AS row_count FROM public.example_events GROUP BY 1 ORDER BY 1;',
                'explanation', 'This illustrative query groups records by month. Replace public.example_events and created_at with an actual table and timestamp column. Inspect record distribution and application dependencies before designing archival or deletion operations.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '10. Partitioning for large historical datasets',
                'body', 'Declarative partitioning can divide a large logical table into smaller physical partitions, commonly by date or identifier range. Range partitioning is often useful for time-based retention. Partition pruning can reduce scans when queries filter on the partition key. Partitioning requires careful key selection, index design, uniqueness considerations and operational procedures.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '11. Inspect partitioned table structure',
                'code', 'SELECT parent.relname AS partitioned_table, child.relname AS partition_name FROM pg_inherits i JOIN pg_class parent ON parent.oid = i.inhparent JOIN pg_class child ON child.oid = i.inhrelid JOIN pg_namespace n ON n.oid = parent.relnamespace WHERE n.nspname = ''public'' ORDER BY parent.relname, child.relname;',
                'explanation', 'This lists inheritance relationships used by declarative partitioning and traditional inheritance. Review the table definitions to distinguish partitioned tables from other inheritance structures.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '12. Archiving versus deleting data',
                'body', 'Archiving moves older data into a separately managed storage or database tier while preserving access according to business needs. Deletion permanently removes records from the active dataset. Archiving can reduce operational database size, but introduces retrieval, security, consistency and recovery considerations. Ensure archived data remains protected and restorable.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '13. WAL and replication retention impact',
                'body', 'Write-ahead logs are required for crash recovery and replication. Replication slots can retain WAL until consumers advance, potentially causing disk growth. Archive failures and delayed replicas can also increase retained WAL. Monitor pg_replication_slots, WAL archive status and filesystem capacity. Do not remove WAL files manually from PostgreSQL storage directories.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '14. Review replication slot retention',
                'code', 'SELECT slot_name, slot_type, active, restart_lsn, confirmed_flush_lsn, pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)::bigint) AS retained_wal_estimate FROM pg_replication_slots ORDER BY slot_name;',
                'explanation', 'This estimates WAL retained behind each slot using the current WAL position and restart_lsn. Values can be NULL in some situations. Review inactive slots and consumer health before making changes. Never drop a slot without confirming its purpose and downstream recovery implications.'
            ),
            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '15. Unexpected storage growth',
                'symptom', 'Database storage increases much faster than the established growth forecast.',
                'diagnosis', 'Compare database and relation sizes, inspect recent bulk loads, index changes, table bloat, WAL retention, replication slots, archive status and temporary file activity.',
                'resolution', 'Identify the actual storage consumer. Correct failed archive processing, resolve stalled replication consumers, review retention jobs or investigate abnormal data ingestion. Use controlled maintenance procedures for reclaiming storage.',
                'prevention', 'Track storage trends, alert on filesystem headroom, monitor replication slots and review retention policies regularly.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Exercise: Design a partition retention strategy',
                'tasks', jsonb_build_array(
                    'Choose a hypothetical event table containing timestamped records.',
                    'Define a monthly range partitioning strategy.',
                    'Specify active-data and archive retention periods.',
                    'Identify application queries that need partition pruning.',
                    'Define a safe procedure for detaching or dropping expired partitions.',
                    'Document backup and restore requirements before deletion.'
                ),
                'expected_outcome', 'A documented lifecycle design that balances query performance, storage consumption and retention requirements.'
            ),
            jsonb_build_object(
                'type', 'interview',
                'title', '17. Senior DBA interview questions',
                'questions', jsonb_build_array(
                    'How do you forecast PostgreSQL storage growth?',
                    'Why is database size different from total infrastructure storage requirements?',
                    'When would you choose partitioning over archival?',
                    'How can replication slots cause unexpected disk growth?',
                    'What safeguards are required before dropping an expired partition?',
                    'How would you design a data retention policy for a regulated production system?'
                )
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '18. Production storage governance',
                'body', 'Maintain historical storage measurements, documented forecasts, ownership for retention policies and alerts for critical storage thresholds. Include database files, WAL, temporary space, backups and recovery staging in capacity reviews. Validate archival and deletion procedures in non-production environments. Review forecasts after major application changes and periodically reconcile predicted growth with actual consumption.'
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
        40,
        true
    FROM target_module tm
    CROSS JOIN lesson_data ld
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = ld.slug
    )
    RETURNING id, title, slug
)
SELECT id, title, slug
FROM inserted;

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Capacity Planning and Production Best Practices'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Resource Governance, Connection Management and Workload Isolation'::text AS title,
        'postgresql-resource-governance-connection-management-workload-isolation'::text AS slug,
        'Learn to govern PostgreSQL CPU, memory, connections and workload consumption through safe configuration, connection pooling, workload separation and operational controls.'::text AS summary,
        'advanced'::text AS difficulty,
        85::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type', 'concept',
                'title', '1. Resource governance fundamentals',
                'body', 'Resource governance defines how database resources are allocated, monitored and protected. PostgreSQL workloads compete for CPU, memory, storage I/O, connections and background worker capacity. A production DBA must understand both database configuration and operating-system limits. Resource governance aims to protect critical workloads while maintaining predictable performance.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '2. Connection capacity planning',
                'body', 'Each PostgreSQL client connection normally uses a backend process. Large connection counts increase memory consumption and scheduling overhead. Estimate peak application concurrency, administrative connections, monitoring connections, replication connections and reserved capacity. Set max_connections according to measured demand and available resources rather than increasing it whenever applications report connection errors.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '3. Inspect connection configuration',
                'code', 'SHOW max_connections;\nSHOW superuser_reserved_connections;\nSHOW reserved_connections;\nSELECT count(*) AS current_connections FROM pg_stat_activity;',
                'explanation', 'The reserved_connections setting is available in newer PostgreSQL releases. If your version does not support it, omit that command. Compare configured limits with actual connection demand and preserve administrative access during incidents.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '4. Analyze connection distribution',
                'code', 'SELECT usename, application_name, client_addr, state, count(*) AS connections FROM pg_stat_activity GROUP BY usename, application_name, client_addr, state ORDER BY connections DESC;',
                'explanation', 'This query groups sessions by user, application, client address and state. It can identify connection concentration, idle sessions and unexpected application behavior. Protect client address and application metadata when sharing diagnostic output.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '5. Connection pooling architecture',
                'body', 'Connection pooling reuses a controlled number of database connections across many application requests. Transaction pooling can reduce backend connection demand, but applications must not depend on session state surviving between transactions. Evaluate prepared statements, temporary tables, session-level settings, advisory locks and session-based features before choosing a pooling mode.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '6. PgBouncer pooling modes',
                'body', 'PgBouncer supports session, transaction and statement pooling modes. Session pooling assigns a server connection for the client session. Transaction pooling releases the server connection after each transaction. Statement pooling releases connections after each statement and does not support multi-statement transactions. Select a mode based on application compatibility and tested behavior.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '7. Memory resource governance',
                'body', 'PostgreSQL memory settings have different scopes. shared_buffers controls the shared buffer cache. work_mem is a per-operation allowance for sorts and hashes, so one query may consume it multiple times and concurrent queries multiply demand. maintenance_work_mem affects maintenance operations. Effective memory planning must consider concurrency, parallel workers, operating-system cache and other services on the host.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '8. Inspect memory-related settings',
                'code', 'SELECT name, setting, unit, source, pending_restart FROM pg_settings WHERE name IN (''shared_buffers'', ''work_mem'', ''maintenance_work_mem'', ''effective_cache_size'', ''max_connections'', ''max_parallel_workers'', ''max_worker_processes'') ORDER BY name;',
                'explanation', 'This displays selected configuration values and their sources. effective_cache_size is a planner estimate, not a memory allocation. Check pending_restart before assuming a configuration change has taken effect.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '9. CPU and parallel query governance',
                'body', 'Parallel query can improve large scans and analytical workloads, but it also increases concurrent CPU demand. Review max_worker_processes, max_parallel_workers and max_parallel_workers_per_gather. Actual parallelism depends on query plans, cost settings, worker availability and platform constraints. Monitor total system CPU usage rather than judging a query only by its execution plan.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '10. Identify long-running transactions',
                'code', 'SELECT pid, usename, application_name, state, now() - xact_start AS transaction_age, now() - query_start AS query_age, wait_event_type, wait_event, left(query, 200) AS query_sample FROM pg_stat_activity WHERE xact_start IS NOT NULL ORDER BY xact_start;',
                'explanation', 'Long-running transactions can retain locks, delay cleanup and contribute to table bloat. Investigate ownership and application behavior before terminating sessions. Query text may contain sensitive values, so handle diagnostic output carefully.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '11. Workload isolation strategies',
                'body', 'Separate workloads using database roles, connection pools, application queues, scheduling, dedicated replicas or separate database instances where appropriate. Reporting and batch workloads can otherwise compete with critical OLTP transactions. Role-level connection limits and statement timeouts can provide guardrails, but they must be designed around application behavior.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '12. Review role-level connection limits',
                'code', 'SELECT rolname, rolconnlimit, rolsuper, rolcanlogin FROM pg_roles WHERE rolcanlogin ORDER BY rolname;',
                'explanation', 'This displays login roles and their connection limits. A limit of -1 means no role-specific connection limit. Role limits do not replace global connection planning or application pooling.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '13. Statement timeouts and safeguards',
                'body', 'statement_timeout limits statement execution time. lock_timeout limits time spent waiting for locks. idle_in_transaction_session_timeout can terminate sessions that remain idle inside an open transaction. Configure safeguards at appropriate scopes after testing application compatibility. Aggressive values can interrupt legitimate long-running work.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '14. Inspect timeout configuration',
                'code', 'SELECT name, setting, unit, source FROM pg_settings WHERE name IN (''statement_timeout'', ''lock_timeout'', ''idle_in_transaction_session_timeout'') ORDER BY name;',
                'explanation', 'This query displays current timeout settings. PostgreSQL stores these settings in milliseconds where applicable. Review role, database, session and server-level overrides when investigating unexpected behavior.'
            ),
            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '15. Application connection exhaustion',
                'symptom', 'Applications report that no database connections are available, or new sessions are rejected.',
                'diagnosis', 'Compare pg_stat_activity counts with max_connections. Group sessions by application and user. Identify idle sessions, long-running transactions and unexpected connection growth.',
                'resolution', 'Correct application connection leaks, tune pool sizes, reduce unnecessary concurrency and preserve administrative access. Increase server capacity only after reviewing memory and operating-system limits.',
                'prevention', 'Monitor connection utilization, configure application pooling, set tested safeguards and maintain reserved operational capacity.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Exercise: Design a connection budget',
                'tasks', jsonb_build_array(
                    'Estimate peak application concurrency.',
                    'List separate application pools and their maximum sizes.',
                    'Add monitoring, replication and administrative connection requirements.',
                    'Calculate total expected connection demand.',
                    'Compare the estimate with PostgreSQL connection limits.',
                    'Document pooling and emergency access requirements.'
                ),
                'expected_outcome', 'A connection budget that explains expected concurrency and protects administrative access.'
            ),
            jsonb_build_object(
                'type', 'interview',
                'title', '17. Senior DBA interview questions',
                'questions', jsonb_build_array(
                    'Why can increasing max_connections make PostgreSQL performance worse?',
                    'How does transaction pooling differ from session pooling?',
                    'Why can work_mem create memory pressure under high concurrency?',
                    'How would you isolate reporting workloads from OLTP workloads?',
                    'What risks are associated with long-running transactions?',
                    'How would you investigate an application connection exhaustion incident?'
                )
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '18. Production resource governance checklist',
                'body', 'Maintain documented connection budgets, tested pooling configurations, memory and CPU baselines, role-level safeguards and workload ownership. Review resource usage during peak traffic and batch windows. Test configuration changes before production deployment, preserve emergency access and validate actual behavior after every significant change.'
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
        50,
        true
    FROM target_module tm
    CROSS JOIN lesson_data ld
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = ld.slug
    )
    RETURNING id, title, slug
)
SELECT id, title, slug
FROM inserted;

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Capacity Planning and Production Best Practices'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Cost Optimization and Infrastructure Right-Sizing'::text AS title,
        'postgresql-cost-optimization-infrastructure-right-sizing'::text AS slug,
        'Learn to optimize PostgreSQL infrastructure costs through workload analysis, resource right-sizing, storage planning, licensing awareness and operational efficiency.'::text AS summary,
        'advanced'::text AS difficulty,
        80::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type', 'concept',
                'title', '1. Cost optimization fundamentals',
                'body', 'Database cost optimization means delivering required performance, availability, security and recovery capability without unnecessary infrastructure spending. Evaluate compute, memory, storage, I/O, backups, replicas, network transfer, licensing and operational effort. Avoid reducing resources solely to lower a bill when doing so creates unacceptable business risk.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '2. Understand the total cost of ownership',
                'body', 'Total cost of ownership includes infrastructure charges, software licensing, managed service charges, backup retention, monitoring, data transfer, support and administration. On-premises deployments also include hardware, power, facilities and maintenance. Compare equivalent availability, security and recovery requirements when evaluating platforms.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '3. Identify resource utilization patterns',
                'body', 'Review CPU utilization, memory pressure, storage latency, IOPS, throughput, connection demand and database growth across normal and peak periods. A server that appears underutilized during quiet hours may still be correctly sized for business peaks. Use historical metrics rather than isolated snapshots.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '4. Review database size for cost analysis',
                'code', 'SELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size FROM pg_database WHERE datallowconn ORDER BY pg_database_size(datname) DESC;',
                'explanation', 'Database size helps estimate storage requirements. Include WAL, backups, temporary space, replicas and operational headroom separately when calculating total infrastructure demand.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '5. Compute right-sizing',
                'body', 'Right-sizing evaluates whether CPU and memory capacity match measured workload demand. Oversized instances can waste money, while undersized instances cause latency, queueing and operational instability. Evaluate peak utilization, CPU throttling, memory pressure, concurrency and growth forecasts. Test proposed changes with representative workloads before production implementation.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '6. Storage right-sizing',
                'body', 'Storage planning must account for capacity and performance separately. Provisioned storage size does not necessarily guarantee adequate IOPS or throughput. Review storage latency, queue depth, read/write patterns, growth, backup staging and recovery requirements. Understand whether the platform automatically scales storage and whether that scaling can be reversed.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '7. Evaluate replica costs',
                'body', 'Read replicas and standby servers improve availability, reporting capacity or geographic resilience, but add compute, storage, network and operational costs. Confirm the business purpose of each replica. Remove unused replicas only after validating recovery objectives, failover design, application dependencies and organizational approval.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '8. Backup and retention cost optimization',
                'body', 'Backup costs depend on database size, backup frequency, retention duration, change rate, compression and storage tier. Define recovery objectives before changing backup policies. Test restore procedures and verify that lower-cost archive tiers meet retrieval time and availability requirements.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '9. Analyze workload efficiency before scaling',
                'body', 'Inefficient SQL, missing indexes, unnecessary data retrieval and excessive connection churn can create avoidable infrastructure demand. Query optimization may reduce CPU and I/O requirements more effectively than upgrading hardware. However, additional indexes consume storage and increase write overhead, so assess their full impact.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '10. Find frequently executed SQL',
                'code', 'SELECT queryid, calls, round(total_exec_time::numeric, 2) AS total_ms, round(mean_exec_time::numeric, 2) AS mean_ms, rows FROM pg_stat_statements ORDER BY calls DESC LIMIT 20;',
                'explanation', 'Requires pg_stat_statements. High call counts can identify opportunities to reduce repeated database work. Review query plans, application behavior and workload requirements before changing SQL or introducing caching.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '11. Managed PostgreSQL cost considerations',
                'body', 'Managed PostgreSQL services may charge for compute size, storage, backup retention, I/O, network transfer, high availability and additional features. Pricing varies by provider, region, service tier and contract. Review current provider pricing calculators and service documentation before making a cost estimate.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '12. On-premises versus cloud cost comparison',
                'body', 'On-premises infrastructure can require upfront capital expenditure and ongoing facilities and hardware costs. Cloud services commonly convert some costs into recurring consumption charges. Compare multi-year total cost, utilization, migration effort, operational staffing, support, licensing, data transfer and exit costs. Avoid assuming cloud is always cheaper or always more expensive.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '13. Cost allocation and accountability',
                'body', 'Use ownership metadata, project tags, environment labels and cost centers where supported. Separate production, test, development and temporary workloads in reports. Attribute shared infrastructure costs using documented allocation rules. Cost visibility helps teams identify idle resources and make informed capacity decisions.'
            ),
            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '14. Unexpected database infrastructure bill',
                'symptom', 'Monthly database or cloud infrastructure spending increases unexpectedly.',
                'diagnosis', 'Compare billing periods and resource inventories. Inspect instance size changes, storage growth, backup retention, replica count, I/O charges, network transfer and monitoring usage.',
                'resolution', 'Identify the cost driver and validate whether it is necessary. Optimize workload efficiency, adjust non-production schedules or right-size resources after performance and recovery testing.',
                'prevention', 'Create budget alerts, review resource ownership, track unit costs and require approval for significant capacity changes.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'title', '15. Exercise: Build a right-sizing proposal',
                'tasks', jsonb_build_array(
                    'Choose a hypothetical PostgreSQL production workload.',
                    'Record average and peak CPU, memory, I/O and connection demand.',
                    'Document current infrastructure capacity and monthly cost.',
                    'Identify possible SQL, storage or configuration optimizations.',
                    'Compare alternative instance sizes and storage options.',
                    'Document risks, expected savings and rollback criteria.'
                ),
                'expected_outcome', 'A technical right-sizing proposal supported by workload evidence and operational safeguards.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Exercise: Compare two deployment models',
                'tasks', jsonb_build_array(
                    'Describe an on-premises PostgreSQL deployment.',
                    'Describe an equivalent managed PostgreSQL deployment.',
                    'Include compute, storage, backup, high availability and support costs.',
                    'Include migration and ongoing administration effort.',
                    'Compare three-year total cost of ownership.',
                    'List assumptions and service-level differences.'
                ),
                'expected_outcome', 'A documented cost comparison that includes operational and business requirements.'
            ),
            jsonb_build_object(
                'type', 'interview',
                'title', '17. Senior DBA interview questions',
                'questions', jsonb_build_array(
                    'How do you determine whether a PostgreSQL server is oversized?',
                    'Why should storage performance and storage capacity be evaluated separately?',
                    'How can SQL optimization reduce infrastructure spending?',
                    'What costs should be included in a managed database comparison?',
                    'How do replicas affect total database cost?',
                    'How would you justify a right-sizing recommendation to management?'
                )
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '18. Production cost governance',
                'body', 'Maintain cost baselines, resource ownership, workload metrics and documented capacity decisions. Review infrastructure utilization and actual bills regularly. Require performance, availability and recovery validation before reducing resources. Cost optimization is continuous governance, not a one-time infrastructure reduction exercise.'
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
        60,
        true
    FROM target_module tm
    CROSS JOIN lesson_data ld
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = ld.slug
    )
    RETURNING id, title, slug
)
SELECT id, title, slug
FROM inserted;

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Capacity Planning and Production Best Practices'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Production Security, Compliance and Operational Governance'::text AS title,
        'postgresql-production-security-compliance-operational-governance'::text AS slug,
        'Learn to govern PostgreSQL production security, access control, auditing, compliance requirements, configuration standards and operational accountability.'::text AS summary,
        'advanced'::text AS difficulty,
        85::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type', 'concept',
                'title', '1. Production security governance',
                'body', 'Production security governance defines how database access, sensitive data, configuration, changes and operational responsibilities are controlled. Establish documented standards for authentication, authorization, encryption, auditing, vulnerability management and incident response. Security controls should be reviewed regularly and aligned with organizational risk and applicable regulatory requirements.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '2. Principle of least privilege',
                'body', 'Users and applications should receive only the privileges required for their responsibilities. Separate login roles from group roles where practical. Avoid using superuser accounts for routine application access. Review inherited privileges, ownership, PUBLIC permissions and default privileges. Revoke access through a controlled process that accounts for dependencies.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '3. Review login roles and privilege attributes',
                'code', 'SELECT rolname, rolsuper, rolinherit, rolcreaterole, rolcreatedb, rolcanlogin, rolreplication, rolconnlimit FROM pg_roles ORDER BY rolname;',
                'explanation', 'This inventories role attributes. Investigate superuser, role-creation and replication privileges carefully. Some service-managed PostgreSQL environments restrict access to certain administrative capabilities.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '4. Review database-level privileges',
                'code', 'SELECT datname, datacl FROM pg_database ORDER BY datname;',
                'explanation', 'This displays database access control lists. ACL output can contain NULL when default privileges apply. Review CONNECT, CREATE and TEMP privileges together with schema and object permissions.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '5. Authentication and connection security',
                'body', 'PostgreSQL authentication is controlled by connection configuration such as pg_hba.conf on self-managed installations. Use approved authentication methods, restrict network access and require encrypted connections where appropriate. Validate changes carefully because an incorrect authentication rule can prevent legitimate users and applications from connecting.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '6. Inspect authentication configuration',
                'code', 'SHOW hba_file;\nSELECT line_number, type, database, user_name, address, auth_method, error FROM pg_hba_file_rules ORDER BY line_number;',
                'explanation', 'The query inspects parsed host-based authentication rules where the view is available. Review parsing errors and rule order. Managed database services may expose configuration differently or restrict direct file access.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '7. Encryption and sensitive data protection',
                'body', 'Protect data in transit using TLS and data at rest through approved storage encryption mechanisms. Manage certificates, keys and rotation procedures securely. Database encryption does not automatically protect data exposed through excessive privileges, application logs or exported backups. Include backups, replicas and temporary files in the security design.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '8. Auditing and accountability',
                'body', 'Auditing should establish who accessed or changed important database objects and when those activities occurred. PostgreSQL logging can capture connection events, disconnections, DDL and selected statements. The pgAudit extension can provide more detailed audit logging where supported. Audit design must consider performance, log volume, retention and sensitive information exposure.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '9. Inspect logging configuration',
                'code', 'SELECT name, setting, source FROM pg_settings WHERE name IN (''log_connections'', ''log_disconnections'', ''log_statement'', ''log_min_duration_statement'', ''logging_collector'', ''log_line_prefix'') ORDER BY name;',
                'explanation', 'This displays selected logging settings. Logging capabilities and supported values depend on PostgreSQL version and deployment model. Avoid enabling unrestricted statement logging without evaluating performance, storage and sensitive-data risks.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '10. Row-level security governance',
                'body', 'Row-level security can restrict which records a role can access within a table. Policies must be designed and tested for SELECT, INSERT, UPDATE and DELETE behavior as required. Table owners and roles with BYPASSRLS can have special behavior, so review ownership, FORCE ROW LEVEL SECURITY and privileged access carefully.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '11. Inventory row-level security policies',
                'code', 'SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check FROM pg_policies ORDER BY schemaname, tablename, policyname;',
                'explanation', 'This lists defined row-level security policies. Compare policies with application access requirements and test using representative application roles rather than relying only on an administrator session.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '12. Compliance evidence and retention',
                'body', 'Compliance programs may require evidence of access reviews, change approvals, backup testing, security patching and incident handling. Retain evidence according to organizational policy and applicable regulations. A DBA should not independently declare regulatory compliance; collaborate with security, legal, risk and audit teams.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '13. Configuration and vulnerability management',
                'body', 'Maintain an inventory of PostgreSQL versions, extensions, operating systems and deployment platforms. Review security advisories and vendor support lifecycles. Apply patches through controlled change processes, test extension compatibility and maintain rollback or recovery plans. Document exceptions and their owners.'
            ),
            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '14. Investigating suspicious database access',
                'symptom', 'Monitoring identifies an unexpected login, privilege change or unusual database activity.',
                'diagnosis', 'Review authentication logs, role changes, connection metadata, relevant audit records and recent configuration changes. Preserve evidence and coordinate with the security incident response team.',
                'resolution', 'Follow the approved incident response process. Contain affected credentials or access paths with authorized teams, assess exposure and restore secure access. Avoid deleting logs or altering evidence during investigation.',
                'prevention', 'Conduct periodic access reviews, protect credentials, monitor privileged actions and test incident response procedures.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'title', '15. Exercise: Design a production access review',
                'tasks', jsonb_build_array(
                    'Inventory database login roles and privileged roles.',
                    'Identify application, reporting, monitoring and administrative accounts.',
                    'Map each role to a documented owner and business purpose.',
                    'Review superuser, replication and role-management privileges.',
                    'Define an approval and revocation workflow.',
                    'Record evidence and exceptions for follow-up.'
                ),
                'expected_outcome', 'An auditable access review with clear ownership and least-privilege recommendations.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Exercise: Create a security governance checklist',
                'tasks', jsonb_build_array(
                    'Define authentication and network security standards.',
                    'Document encryption requirements for connections and storage.',
                    'Define logging and audit retention expectations.',
                    'Establish patch and vulnerability review schedules.',
                    'Document backup security and restore access controls.',
                    'Assign owners for each control and its evidence.'
                ),
                'expected_outcome', 'A practical database security governance checklist with accountable owners.'
            ),
            jsonb_build_object(
                'type', 'interview',
                'title', '17. Senior DBA interview questions',
                'questions', jsonb_build_array(
                    'How do you implement least privilege in PostgreSQL?',
                    'What is the difference between authentication and authorization?',
                    'How would you investigate suspicious database access?',
                    'What are the risks of unrestricted statement logging?',
                    'How does row-level security interact with table ownership and BYPASSRLS?',
                    'What evidence would you provide during a database access audit?'
                )
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '18. Production governance operating model',
                'body', 'Establish named owners for database access, security configuration, patching, audit evidence, backup protection and incident response. Review controls periodically and after significant architecture changes. Keep security standards versioned, test controls in non-production environments and track exceptions to closure. Effective governance combines technical controls, documented processes and accountable people.'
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
        70,
        true
    FROM target_module tm
    CROSS JOIN lesson_data ld
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = ld.slug
    )
    RETURNING id, title, slug
)
SELECT id, title, slug
FROM inserted;

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Capacity Planning and Production Best Practices'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Production Readiness, SLOs and Operational Excellence'::text AS title,
        'postgresql-production-readiness-slos-operational-excellence'::text AS slug,
        'Learn to assess PostgreSQL production readiness, define service-level objectives, establish operational standards and continuously improve database reliability.'::text AS summary,
        'advanced'::text AS difficulty,
        85::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type', 'concept',
                'title', '1. Production readiness fundamentals',
                'body', 'Production readiness is the process of verifying that a database platform can safely support its intended business workload. Evaluate architecture, performance, availability, security, backup and recovery, monitoring, operational ownership, capacity and incident response before launch. A successful deployment is not automatically production-ready.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '2. Service-level agreements, indicators and objectives',
                'body', 'An SLA is a formal service commitment. An SLI is a measurable indicator of service behavior, such as availability or query latency. An SLO is a target for an SLI over a defined period. Define these measures with application and business stakeholders. Database infrastructure metrics alone do not fully represent application experience.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '3. Define database availability objectives',
                'body', 'Availability objectives should specify what counts as a successful database service and how it is measured. Define the measurement window, exclusions, monitoring source and failure conditions. Distinguish database process availability from successful application transactions and end-to-end user experience.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '4. Understand error budgets',
                'body', 'An error budget is the permitted amount of unreliability within an SLO period. For a 99.9 percent availability objective over a 30-day period, the approximate allowable unavailability is 43.2 minutes. Error budgets help teams balance feature delivery and reliability improvements. Actual calculations depend on the agreed measurement method and period.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '5. Inspect PostgreSQL server activity',
                'code', 'SELECT now() AS captured_at, count(*) FILTER (WHERE state = ''active'') AS active_sessions, count(*) FILTER (WHERE state = ''idle'') AS idle_sessions, count(*) AS total_sessions FROM pg_stat_activity WHERE datname = current_database();',
                'explanation', 'This provides a point-in-time view of session activity. Use repeated measurements and external monitoring to build trends. A single query result is not a complete availability or performance SLI.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '6. Define performance objectives',
                'body', 'Performance objectives may include p95 transaction latency, p99 query latency, throughput and maximum acceptable queueing. Choose indicators that reflect important application operations. Define measurement boundaries, such as application-to-database latency or database execution time, so teams interpret results consistently.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '7. Backup and recovery readiness',
                'body', 'Production readiness requires documented backup schedules, retention policies, recovery objectives, protected backup storage and tested restore procedures. Define RPO as the acceptable data-loss interval and RTO as the acceptable recovery duration. Measure both during realistic recovery exercises rather than relying only on backup job success.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '8. Inspect backup-related configuration',
                'code', 'SHOW archive_mode;\nSHOW archive_timeout;\nSELECT slot_name, slot_type, active, restart_lsn FROM pg_replication_slots ORDER BY slot_name;',
                'explanation', 'These checks provide selected WAL archival and replication-slot information. Actual backup readiness also requires inspection of the backup platform, archive destination, retention, restore capability and recovery procedures.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '9. High availability readiness',
                'body', 'Validate replication health, failover procedures, standby capacity, client reconnection behavior and split-brain safeguards. Document who can initiate failover and how the primary is fenced. Test failure scenarios in a controlled environment and ensure monitoring detects degraded redundancy before an outage occurs.'
            ),
            jsonb_build_object(
                'type', 'command',
                'title', '10. Review replication health',
                'code', 'SELECT application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication ORDER BY application_name;',
                'explanation', 'This displays connected standby information from the primary. An empty result may be normal when no standbys are connected. Interpret lag fields with workload and network conditions, and confirm recovery health from the standby side as well.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '11. Monitoring and alert readiness',
                'body', 'Monitoring should cover database availability, connection utilization, CPU, memory, storage, I/O latency, WAL growth, replication lag, backup completion, failed jobs and important application transactions. Alerts should have severity, ownership, actionable context and escalation instructions. Avoid excessive alerts that cause teams to ignore important incidents.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '12. Change management and release readiness',
                'body', 'Database changes should include a documented purpose, impact assessment, testing evidence, approval, deployment plan and rollback or recovery strategy. Review schema changes, indexes, extensions, configuration modifications and major upgrades. Coordinate database changes with application releases and communicate expected service impact.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '13. Operational runbooks and ownership',
                'body', 'A runbook provides repeatable instructions for routine operations and incidents. Include symptoms, diagnostic steps, safe commands, escalation contacts, verification criteria and recovery procedures. Assign owners for database administration, application integration, infrastructure, security and backup operations. Keep runbooks versioned and tested.'
            ),
            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '14. Repeated production incidents',
                'symptom', 'The same database incident occurs repeatedly despite previous recovery actions.',
                'diagnosis', 'Review incident timelines, monitoring evidence, previous remediation, workload patterns and configuration changes. Determine whether the original root cause was corrected or only the immediate symptom was addressed.',
                'resolution', 'Create a corrective action with an accountable owner, measurable completion criteria and a verification plan. Update monitoring, architecture, configuration or application behavior as required.',
                'prevention', 'Conduct blameless post-incident reviews, track corrective actions and validate improvements through recurring operational tests.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'title', '15. Exercise: Build a production readiness checklist',
                'tasks', jsonb_build_array(
                    'Document database architecture and supported workload.',
                    'Define availability, performance, RPO and RTO objectives.',
                    'Verify backup and restore evidence.',
                    'Review replication and failover readiness.',
                    'Check access controls, encryption and audit requirements.',
                    'Validate monitoring, alert ownership and runbooks.',
                    'Record outstanding risks and launch approval requirements.'
                ),
                'expected_outcome', 'A production readiness assessment with evidence, risks, owners and launch conditions.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Exercise: Define database SLOs',
                'tasks', jsonb_build_array(
                    'Choose one critical application transaction.',
                    'Define an availability SLI and its measurement source.',
                    'Define a latency SLI with percentile measurement.',
                    'Set realistic SLO targets with business stakeholders.',
                    'Calculate the corresponding error budget.',
                    'Document alert thresholds and escalation rules.'
                ),
                'expected_outcome', 'A measurable database service objective linked to user-facing service behavior.'
            ),
            jsonb_build_object(
                'type', 'interview',
                'title', '17. Senior DBA interview questions',
                'questions', jsonb_build_array(
                    'What is the difference between an SLA, SLI and SLO?',
                    'How do you calculate an error budget?',
                    'What evidence is required before approving a database for production?',
                    'Why is a successful backup job insufficient proof of recoverability?',
                    'How would you validate high availability and failover readiness?',
                    'How do post-incident reviews improve database reliability?'
                )
            ),
            jsonb_build_object(
                'type', 'concept',
                'title', '18. Continuous operational excellence',
                'body', 'Operational excellence is a continuous cycle of measuring, reviewing, improving and validating database services. Review SLO performance, capacity trends, security controls, backup tests, incidents and operational debt. Turn findings into prioritized improvements with clear owners. Reassess production readiness after major workload, architecture or infrastructure changes.'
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
        80,
        true
    FROM target_module tm
    CROSS JOIN lesson_data ld
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.lessons existing
        WHERE existing.slug = ld.slug
    )
    RETURNING id, title, slug
)
SELECT id, title, slug
FROM inserted;

