-- =========================================================
-- DBAverse: Database Learning Catalogue
-- Migration 006 - Part 1
-- Creates database-specific learning paths and target links.
-- Safe to rerun.
-- =========================================================

INSERT INTO public.learning_paths
    (code, title, description, level, estimated_minutes, sort_order, is_published)
VALUES
(
    'postgresql-dba',
    'PostgreSQL Database Administration',
    'A practical learning path covering PostgreSQL architecture, installation, configuration, storage, security, backup and recovery, performance, high availability, monitoring, automation and production troubleshooting.',
    'beginner',
    2400,
    10,
    true
),
(
    'mysql-dba',
    'MySQL Database Administration',
    'Learn MySQL administration from fundamentals to production operations, including InnoDB, replication, backup and recovery, security, query optimization, monitoring, high availability and troubleshooting.',
    'beginner',
    2400,
    20,
    true
),
(
    'sqlserver-dba',
    'Microsoft SQL Server Database Administration',
    'A comprehensive SQL Server DBA path covering database engine architecture, installation, storage, security, backup and restore, Always On, performance tuning, monitoring, automation and troubleshooting.',
    'beginner',
    2600,
    30,
    true
),
(
    'oracle-dba',
    'Oracle Database Administration',
    'Learn Oracle DBA responsibilities including instance and database architecture, memory, storage, tablespaces, users, RMAN, Data Guard, performance tuning, patching, monitoring and production troubleshooting.',
    'beginner',
    2800,
    40,
    true
)
ON CONFLICT (code)
DO UPDATE SET
    title = EXCLUDED.title,
    description = EXCLUDED.description,
    level = EXCLUDED.level,
    estimated_minutes = EXCLUDED.estimated_minutes,
    sort_order = EXCLUDED.sort_order,
    is_published = EXCLUDED.is_published,
    updated_at = now();


-- Connect each learning path to its database system.
-- The target uses the existing database_systems record.
INSERT INTO public.learning_path_targets
    (path_id, target_type, database_system_id)
SELECT
    lp.id,
    'database',
    ds.id
FROM (
    VALUES
        ('postgresql-dba', 'postgresql'),
        ('mysql-dba', 'mysql'),
        ('sqlserver-dba', 'sqlserver'),
        ('oracle-dba', 'oracle')
) AS mapping(path_code, database_code)
JOIN public.learning_paths lp
    ON lp.code = mapping.path_code
JOIN public.database_systems ds
    ON ds.code = mapping.database_code
WHERE NOT EXISTS (
    SELECT 1
    FROM public.learning_path_targets existing
    WHERE existing.path_id = lp.id
      AND existing.target_type = 'database'
      AND existing.database_system_id = ds.id
);


-- Verify the four paths and their database connections.
SELECT
    lp.code AS learning_path,
    lp.title,
    ds.name AS database_system,
    lp.level,
    lp.is_published
FROM public.learning_paths lp
JOIN public.learning_path_targets lpt
    ON lpt.path_id = lp.id
JOIN public.database_systems ds
    ON ds.id = lpt.database_system_id
WHERE lp.code IN (
    'postgresql-dba',
    'mysql-dba',
    'sqlserver-dba',
    'oracle-dba'
)
ORDER BY lp.sort_order;

-- =========================================================
-- DBAverse: Database Learning Catalogue
-- Migration 006 - Part 2
-- Creates structured DBA learning modules.
-- Safe to rerun.
-- =========================================================

WITH module_catalogue (
    module_title,
    module_description,
    module_order
) AS (
    VALUES
    (
        'DBA Fundamentals and Architecture',
        'Understand database administrator responsibilities, database engine architecture, instances, processes, memory structures, background services and client connections.',
        10
    ),
    (
        'Installation and Configuration',
        'Install database software, configure instances, understand configuration parameters, initialize database environments and validate installations.',
        20
    ),
    (
        'Storage and Database Structures',
        'Understand data files, tablespaces, schemas, tables, indexes, transaction logs, storage allocation and capacity management.',
        30
    ),
    (
        'Users, Roles and Security',
        'Manage database accounts, authentication, authorization, roles, privileges, encryption, auditing and security best practices.',
        40
    ),
    (
        'Backup and Recovery',
        'Plan and execute backups, understand recovery models, transaction logs, point-in-time recovery, restore procedures and recovery validation.',
        50
    ),
    (
        'Performance Monitoring and Tuning',
        'Identify performance bottlenecks, analyze execution plans, tune queries, indexes and memory, and investigate CPU, memory and I/O utilization.',
        60
    ),
    (
        'High Availability and Disaster Recovery',
        'Understand replication, clustering, failover, standby databases, disaster recovery planning, recovery objectives and business continuity.',
        70
    ),
    (
        'Monitoring and Daily DBA Operations',
        'Perform routine health checks, monitor database availability, connections, storage, sessions, jobs, alerts and operational metrics.',
        80
    ),
    (
        'Maintenance, Upgrades and Patching',
        'Perform database maintenance, statistics updates, index maintenance, version upgrades, patching, validation and rollback planning.',
        90
    ),
    (
        'Automation and DBA Scripting',
        'Automate repetitive DBA tasks, schedule jobs, write administration scripts, generate reports and build operational runbooks.',
        100
    ),
    (
        'Production Troubleshooting',
        'Diagnose production incidents involving connectivity, locking, blocking, deadlocks, failed jobs, replication lag, storage and database availability.',
        110
    ),
    (
        'Capacity Planning and Production Best Practices',
        'Forecast database growth, plan infrastructure capacity, establish operational standards, review architecture and improve production reliability.',
        120
    )
),
database_paths AS (
    SELECT id, code
    FROM public.learning_paths
    WHERE code IN (
        'postgresql-dba',
        'mysql-dba',
        'sqlserver-dba',
        'oracle-dba'
    )
)
INSERT INTO public.learning_modules (
    path_id,
    title,
    description,
    sort_order
)
SELECT
    dp.id,
    mc.module_title,
    mc.module_description,
    mc.module_order
FROM database_paths dp
CROSS JOIN module_catalogue mc
WHERE NOT EXISTS (
    SELECT 1
    FROM public.learning_modules existing
    WHERE existing.path_id = dp.id
      AND existing.title = mc.module_title
);


-- =========================================================
-- Verification
-- Expected: 12 modules per database, 48 total.
-- =========================================================

SELECT
    lp.code AS learning_path,
    lp.title AS database_course,
    COUNT(lm.id) AS module_count
FROM public.learning_paths lp
LEFT JOIN public.learning_modules lm
    ON lm.path_id = lp.id
WHERE lp.code IN (
    'postgresql-dba',
    'mysql-dba',
    'sqlserver-dba',
    'oracle-dba'
)
GROUP BY lp.id, lp.code, lp.title, lp.sort_order
ORDER BY lp.sort_order;


-- Display all modules in learning order.
SELECT
    lp.code AS learning_path,
    lm.sort_order,
    lm.title AS module,
    lm.description
FROM public.learning_paths lp
JOIN public.learning_modules lm
    ON lm.path_id = lp.id
WHERE lp.code IN (
    'postgresql-dba',
    'mysql-dba',
    'sqlserver-dba',
    'oracle-dba'
)
ORDER BY lp.sort_order, lm.sort_order;
