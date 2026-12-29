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
