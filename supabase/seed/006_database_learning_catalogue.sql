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

-- =========================================================
-- DBAverse: Database Learning Catalogue
-- Migration 006 - Part 3A
-- PostgreSQL: DBA Fundamentals and Architecture
-- Safe to rerun.
-- =========================================================

WITH lesson_data (
    module_title,
    lesson_title,
    lesson_slug,
    summary,
    lesson_content,
    estimated_minutes,
    difficulty,
    lesson_order
) AS (
    VALUES

    (
        'DBA Fundamentals and Architecture',
        'PostgreSQL Architecture: Complete Overview',
        'postgresql-architecture-overview',
        'Understand how PostgreSQL organizes its server process, shared memory, background processes, database storage and client connections.',
        jsonb_build_array(
            jsonb_build_object(
                'type', 'concept',
                'heading', 'What is PostgreSQL architecture?',
                'body', 'PostgreSQL uses a client-server architecture. Applications connect to a PostgreSQL server through a connection. The server processes requests, accesses shared memory and storage, coordinates transactions and returns results. A PostgreSQL cluster contains database catalogs, configuration and multiple databases.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'heading', 'Main architectural components',
                'body', 'The main components include the postmaster server process, backend processes, shared memory, WAL buffers, shared buffers, background writer, checkpointer, WAL writer, autovacuum launcher, statistics infrastructure and database storage files.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'heading', 'Client-server request lifecycle',
                'body', 'A client establishes a connection. PostgreSQL authenticates it, assigns a backend process, parses and analyzes SQL, plans the statement, executes it, accesses data and returns results. Transaction handling ensures consistency and durability according to the configured settings.'
            ),
            jsonb_build_object(
                'type', 'responsibility',
                'heading', 'DBA responsibilities',
                'body', 'A PostgreSQL DBA monitors connections, memory, CPU, storage, WAL generation, checkpoints, vacuum activity, locks, replication, backups, configuration and database availability. The DBA also plans capacity and investigates production incidents.'
            ),
            jsonb_build_object(
                'type', 'command',
                'heading', 'Identify PostgreSQL version',
                'code', 'SELECT version();',
                'explanation', 'Returns the PostgreSQL server version and build information.',
                'expected_observation', 'A result containing the PostgreSQL version, platform and compiler information.'
            ),
            jsonb_build_object(
                'type', 'command',
                'heading', 'Inspect database and connection context',
                'code', 'SELECT current_database(), current_user, inet_server_addr(), inet_server_port();',
                'explanation', 'Identifies the current database, authenticated user and server network endpoint.',
                'expected_observation', 'Database name, login role, server address and port. Some local socket connections can return a NULL server address.'
            ),
            jsonb_build_object(
                'type', 'production_scenario',
                'heading', 'Production scenario: Database is reachable but application is slow',
                'body', 'A reachable database does not guarantee healthy performance. The DBA should inspect active sessions, wait events, blocking transactions, CPU, memory, storage latency, query plans and connection utilization before identifying the bottleneck.'
            ),
            jsonb_build_object(
                'type', 'best_practice',
                'heading', 'Architecture best practices',
                'body', 'Understand the workload before changing memory parameters. Monitor connection counts and WAL generation. Maintain tested backups. Track replication health. Avoid treating a restart as the default response to performance problems.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'heading', 'Practical exercise',
                'tasks', jsonb_build_array(
                    'Connect to a PostgreSQL database.',
                    'Run SELECT version().',
                    'Identify the current database and user.',
                    'Explain the difference between a PostgreSQL cluster and an individual database.',
                    'Describe what happens when an application submits a SELECT statement.'
                )
            ),
            jsonb_build_object(
                'type', 'interview',
                'heading', 'Interview questions',
                'questions', jsonb_build_array(
                    'Explain PostgreSQL client-server architecture.',
                    'What is the role of the postmaster process?',
                    'What is shared memory used for?',
                    'What is the difference between a PostgreSQL cluster and a database?',
                    'Why should a DBA monitor background processes?'
                )
            )
        ),
        25,
        'beginner',
        10
    ),

    (
        'DBA Fundamentals and Architecture',
        'PostgreSQL Processes, Memory and Connections',
        'postgresql-processes-memory-connections',
        'Learn how PostgreSQL handles client connections, backend processes, shared buffers, WAL buffers and important background processes.',
        jsonb_build_array(
            jsonb_build_object(
                'type', 'concept',
                'heading', 'PostgreSQL process model',
                'body', 'PostgreSQL normally uses a process-per-connection model. The main server process manages incoming connections and starts a dedicated backend process for each accepted client connection. Each backend executes work for its client.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'heading', 'Important background processes',
                'body', 'The background writer helps write dirty shared buffers. The checkpointer coordinates checkpoints. The WAL writer writes WAL buffers to WAL files. The autovacuum launcher manages automatic maintenance workers. The WAL sender and receiver processes support streaming replication.'
            ),
            jsonb_build_object(
                'type', 'concept',
                'heading', 'Important memory areas',
                'body', 'Shared buffers cache database pages. WAL buffers temporarily hold WAL records before they are written. Work memory is used by operations such as sorting and hashing. Maintenance work memory supports operations such as VACUUM and index creation. Some memory settings apply per operation or per process, so total memory demand can exceed a simple single-session calculation.'
            ),
            jsonb_build_object(
                'type', 'command',
                'heading', 'Inspect active connections',
                'code', 'SELECT state, count(*) AS connection_count FROM pg_stat_activity GROUP BY state ORDER BY connection_count DESC;',
                'explanation', 'Groups sessions by their current activity state.',
                'expected_observation', 'States such as active, idle and idle in transaction, depending on current workload.'
            ),
            jsonb_build_object(
                'type', 'command',
                'heading', 'Inspect active sessions',
                'code', 'SELECT pid, usename, datname, application_name, client_addr, state, wait_event_type, wait_event FROM pg_stat_activity ORDER BY state, pid;',
                'explanation', 'Shows backend process IDs, users, databases, client applications and wait information.',
                'expected_observation', 'A row for each visible session. Permissions can limit visibility into other sessions.'
            ),
            jsonb_build_object(
                'type', 'command',
                'heading', 'Inspect important memory settings',
                'code', 'SELECT name, setting, unit, source FROM pg_settings WHERE name IN (''shared_buffers'', ''work_mem'', ''maintenance_work_mem'', ''wal_buffers'', ''max_connections'') ORDER BY name;',
                'explanation', 'Displays important memory and connection settings and where their current values originate.',
                'expected_observation', 'Current configured values, units where applicable and configuration sources.'
            ),
            jsonb_build_object(
                'type', 'troubleshooting',
                'heading', 'Problem: Too many connections',
                'symptoms', jsonb_build_array(
                    'Applications report connection failures.',
                    'New database sessions cannot be established.',
                    'Connection count approaches max_connections.'
                ),
                'diagnostic_steps', jsonb_build_array(
                    'Check total connections using pg_stat_activity.',
                    'Group connections by user, database and application_name.',
                    'Identify idle and idle-in-transaction sessions.',
                    'Review application connection pooling and connection leaks.',
                    'Check whether a connection storm or workload spike occurred.'
                ),
                'root_cause', 'Common causes include missing connection pooling, leaked connections, excessive application concurrency or long-running sessions.',
                'resolution', 'Correct application connection lifecycle, configure an appropriate pool such as PgBouncer when suitable, and terminate sessions only after assessing transaction and application impact. Increase max_connections only after evaluating memory and workload implications.',
                'verification', 'Confirm that connection counts stabilize, applications reconnect successfully and database memory and latency remain healthy.',
                'prevention', 'Set connection limits, monitor connection utilization, configure application timeouts and maintain connection-pooling policies.'
            ),
            jsonb_build_object(
                'type', 'best_practice',
                'heading', 'Memory and connection tuning precautions',
                'body', 'Do not increase work_mem or max_connections blindly. Work memory can be consumed by multiple operations in a query and across concurrent sessions. Estimate memory using realistic workload concurrency and monitor operating-system memory pressure.'
            ),
            jsonb_build_object(
                'type', 'exercise',
                'heading', 'Practical exercise',
                'tasks', jsonb_build_array(
                    'Count active and idle sessions.',
                    'Identify sessions waiting on database resources.',
                    'Inspect shared_buffers and work_mem.',
                    'Explain why max_connections affects memory planning.',
                    'Describe how connection pooling can reduce backend process pressure.'
                )
            ),
            jsonb_build_object(
                'type', 'interview',
                'heading', 'Interview questions',
                'questions', jsonb_build_array(
                    'Does PostgreSQL use threads or processes for client connections?',
                    'What is shared_buffers?',
                    'What is the difference between work_mem and maintenance_work_mem?',
                    'What does the checkpointer do?',
                    'How would you troubleshoot connection exhaustion?',
                    'Why can increasing max_connections create memory pressure?'
                )
            )
        ),
        35,
        'beginner',
        20
    )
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
    lm.id,
    ld.lesson_title,
    ld.lesson_slug,
    ld.summary,
    ld.lesson_content,
    ld.estimated_minutes,
    ld.difficulty,
    ld.lesson_order,
    true
FROM lesson_data ld
JOIN public.learning_paths lp
    ON lp.code = 'postgresql-dba'
JOIN public.learning_modules lm
    ON lm.path_id = lp.id
   AND lm.title = ld.module_title
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.lesson_slug
);


-- =========================================================
-- Verification: PostgreSQL architecture lessons
-- Expected: 2 lessons.
-- =========================================================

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
WHERE l.slug IN (
    'postgresql-architecture-overview',
    'postgresql-processes-memory-connections'
)
ORDER BY l.sort_order;

-- =========================================================
-- DBAverse: Database Learning Catalogue
-- Migration 006 - Part 3B
-- PostgreSQL: Installation and Configuration
-- Safe to rerun.
-- =========================================================

WITH lesson_data (
    module_title,
    lesson_title,
    lesson_slug,
    summary,
    lesson_content,
    estimated_minutes,
    difficulty,
    lesson_order
) AS (
    VALUES

    (
        'Installation and Configuration',
        'PostgreSQL Installation and Cluster Initialization',
        'postgresql-installation-cluster-initialization',
        'Learn PostgreSQL installation concepts, cluster initialization, service management, connectivity validation and post-installation checks.',
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'heading', 'Before installing PostgreSQL',
                'body', 'Plan the PostgreSQL version, operating system, CPU and memory requirements, storage layout, network access, authentication, backup strategy and expected workload. In PostgreSQL, a database cluster is a collection of databases managed by one server instance and stored in a data directory.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'heading', 'Installation methods',
                'body', 'PostgreSQL can be installed using operating-system packages, official PostgreSQL repositories, source compilation or container images. Production installations should use an approved package source and a supported version. Installation steps differ between Linux distributions, Windows and managed database services.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'heading', 'What is initdb?',
                'body', 'initdb creates a new PostgreSQL database cluster. It initializes the data directory, creates system catalogs and establishes the initial database environment. It should only be run against an appropriate empty data directory. Never run it against an existing production data directory.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Check PostgreSQL client version',
                'code', 'psql --version',
                'explanation', 'Displays the installed PostgreSQL command-line client version. The client version alone does not prove which server version is running.',
                'expected_observation', 'A version string such as psql (PostgreSQL) 16.x.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Check server version after connecting',
                'code', 'SELECT version();',
                'explanation', 'Returns the version of the connected PostgreSQL server.',
                'expected_observation', 'Server version, operating system platform and build details.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Check database cluster directory',
                'code', 'SHOW data_directory;',
                'explanation', 'Displays the data directory used by the connected PostgreSQL server.',
                'expected_observation', 'An absolute path to the PostgreSQL data directory. Access to the directory itself depends on operating-system permissions.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Check PostgreSQL service on systemd Linux',
                'code', 'sudo systemctl status postgresql',
                'explanation', 'Checks the PostgreSQL service status on Linux distributions that use systemd. Service names can vary by distribution and installed PostgreSQL version.',
                'expected_observation', 'Service status such as active or inactive, together with recent service logs.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Connect using psql',
                'code', 'psql -h localhost -p 5432 -U postgres -d postgres',
                'explanation', 'Connects to the PostgreSQL server on localhost using the specified port, user and database. Authentication must be configured to permit the connection.',
                'expected_observation', 'A psql prompt after successful authentication. Connection failures should be investigated through server status, listening address, port, firewall and authentication configuration.'
            ),

            jsonb_build_object(
                'type', 'responsibility',
                'heading', 'Post-installation DBA checklist',
                'tasks', jsonb_build_array(
                    'Confirm the installed server version.',
                    'Confirm the data directory and configuration file locations.',
                    'Verify the database service starts successfully.',
                    'Validate local and remote connectivity as appropriate.',
                    'Review authentication and network exposure.',
                    'Check storage capacity and ownership.',
                    'Configure backup and monitoring before production use.'
                )
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'heading', 'Problem: PostgreSQL service does not start',
                'symptoms', jsonb_build_array(
                    'PostgreSQL service reports failed.',
                    'Applications cannot connect.',
                    'The database server is not listening on its expected port.'
                ),
                'diagnostic_steps', jsonb_build_array(
                    'Check service status using systemctl status.',
                    'Review service logs using journalctl.',
                    'Check PostgreSQL server logs.',
                    'Verify the data directory exists and has correct ownership.',
                    'Check configuration syntax and port conflicts.',
                    'Check available disk space and filesystem permissions.'
                ),
                'root_cause', 'Possible causes include invalid configuration, incorrect directory ownership, insufficient disk space, port conflicts, missing files or an incomplete upgrade.',
                'resolution', 'Correct the identified cause using an approved change procedure. Do not delete or reinitialize the existing data directory to resolve a service startup failure.',
                'verification', 'Confirm the service is active, the server accepts connections and basic SQL queries execute successfully.',
                'prevention', 'Maintain configuration backups, monitor disk usage, test changes in non-production environments and document upgrade procedures.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'heading', 'Practical exercise',
                'tasks', jsonb_build_array(
                    'Identify the PostgreSQL server version.',
                    'Connect through psql.',
                    'Display the data directory.',
                    'Check service status on a systemd-based Linux server.',
                    'Write a post-installation DBA validation checklist.'
                )
            ),

            jsonb_build_object(
                'type', 'interview',
                'heading', 'Interview questions',
                'questions', jsonb_build_array(
                    'What is a PostgreSQL database cluster?',
                    'What does initdb do?',
                    'What is the PostgreSQL data directory?',
                    'How do you validate a new PostgreSQL installation?',
                    'How would you troubleshoot a failed PostgreSQL service?',
                    'Does installing the psql client mean the database server is installed?'
                )
            )
        ),
        35,
        'beginner',
        10
    ),

    (
        'Installation and Configuration',
        'PostgreSQL Configuration Parameters and Reload vs Restart',
        'postgresql-configuration-parameters-reload-restart',
        'Understand postgresql.conf, configuration sources, important parameters, configuration reloads, restarts and safe change management.',
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'heading', 'PostgreSQL configuration files',
                'body', 'PostgreSQL configuration is controlled through files and runtime settings. Important files include postgresql.conf for server parameters, pg_hba.conf for client authentication rules and pg_ident.conf for identity mapping. File locations can be customized.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'heading', 'Understanding configuration parameters',
                'body', 'Parameters control connections, memory, query planning, logging, WAL, checkpoints, authentication and replication. Examples include max_connections, shared_buffers, work_mem, maintenance_work_mem, effective_cache_size, wal_level and log_min_duration_statement.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'heading', 'Reload versus restart',
                'body', 'A reload asks PostgreSQL to reread configuration without terminating existing server processes. A restart stops and starts the server and interrupts client connections. Some parameters are reloadable while others require a server restart. Always inspect the context of a parameter before changing it.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Locate the active configuration files',
                'code', 'SHOW config_file; SHOW hba_file; SHOW ident_file;',
                'explanation', 'Displays the paths of the active PostgreSQL configuration files.',
                'expected_observation', 'File paths for postgresql.conf, pg_hba.conf and pg_ident.conf where configured.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Inspect a parameter and its source',
                'code', 'SELECT name, setting, unit, source, context, pending_restart FROM pg_settings WHERE name = ''max_connections'';',
                'explanation', 'Shows the current setting, configuration source, change context and whether a restart is pending.',
                'expected_observation', 'A row showing the current max_connections value and whether a restart is needed for a pending change.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Inspect configuration changes and errors',
                'code', 'SELECT name, setting, applied, error FROM pg_file_settings WHERE error IS NOT NULL OR applied = false;',
                'explanation', 'Identifies configuration entries that were not applied or have parsing errors.',
                'expected_observation', 'Rows for problematic settings, if any. An empty result means no matching entries were found.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Reload PostgreSQL configuration',
                'code', 'SELECT pg_reload_conf();',
                'explanation', 'Requests PostgreSQL to reload its configuration files. This does not restart the server. The function returning true indicates that the reload signal was successfully sent, not that every setting was applied.',
                'expected_observation', 'A boolean result indicating whether the reload signal was sent.'
            ),

            jsonb_build_object(
                'type', 'command',
                'heading', 'Check pending restart requirements',
                'code', 'SELECT name, setting, pending_restart FROM pg_settings WHERE pending_restart = true ORDER BY name;',
                'explanation', 'Lists settings with changes that require a server restart before becoming effective.',
                'expected_observation', 'Rows for parameters with pending restart changes, if any.'
            ),

            jsonb_build_object(
                'type', 'production_scenario',
                'heading', 'Production scenario: Configuration change is not effective',
                'body', 'A DBA changes a parameter in postgresql.conf but the observed value does not change. Possible reasons include an incorrect configuration file, a higher-priority setting source, an unsupported change context, a failed reload or a parameter requiring restart.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'heading', 'Problem: Configuration change is not applied',
                'symptoms', jsonb_build_array(
                    'SHOW parameter_name returns the old value.',
                    'The expected configuration behavior is not visible.',
                    'pending_restart is true for the parameter.',
                    'Configuration errors appear in server logs or pg_file_settings.'
                ),
                'diagnostic_steps', jsonb_build_array(
                    'Check the active configuration file using SHOW config_file.',
                    'Inspect the parameter using pg_settings.',
                    'Check the source and context of the parameter.',
                    'Review pg_file_settings for errors.',
                    'Review pending_restart.',
                    'Check server logs after a reload.'
                ),
                'root_cause', 'Common causes include editing the wrong configuration file, parameter precedence, syntax errors, unsupported reload context or a setting that requires restart.',
                'resolution', 'Correct the configuration entry, validate it and reload when appropriate. Schedule a controlled restart for parameters that require it, with application impact and failover implications assessed beforehand.',
                'verification', 'Confirm the effective setting using SHOW or pg_settings and verify the expected server behavior.',
                'prevention', 'Maintain configuration change records, review parameter context before changes and test changes in a lower environment.'
            ),

            jsonb_build_object(
                'type', 'best_practice',
                'heading', 'Safe configuration change procedure',
                'tasks', jsonb_build_array(
                    'Record the original parameter value.',
                    'Understand the parameter context and valid range.',
                    'Estimate the impact on memory, connections and workload.',
                    'Make a controlled change.',
                    'Reload or schedule a restart as appropriate.',
                    'Verify the effective setting and application behavior.',
                    'Maintain a rollback value and change record.'
                )
            ),

            jsonb_build_object(
                'type', 'exercise',
                'heading', 'Practical exercise',
                'tasks', jsonb_build_array(
                    'Find the active postgresql.conf path.',
                    'Inspect max_connections and shared_buffers.',
                    'Find the context of each parameter.',
                    'Check whether any configuration changes require restart.',
                    'Execute a configuration reload in a test environment.',
                    'Explain the difference between reload and restart.'
                )
            ),

            jsonb_build_object(
                'type', 'interview',
                'heading', 'Interview questions',
                'questions', jsonb_build_array(
                    'What are the main PostgreSQL configuration files?',
                    'What is the difference between reload and restart?',
                    'How do you identify whether a parameter requires restart?',
                    'What is pg_settings?',
                    'What is pg_file_settings?',
                    'How do you troubleshoot a parameter that is not taking effect?'
                )
            )
        ),
        40,
        'intermediate',
        20
    )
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
    lm.id,
    ld.lesson_title,
    ld.lesson_slug,
    ld.summary,
    ld.lesson_content,
    ld.estimated_minutes,
    ld.difficulty,
    ld.lesson_order,
    true
FROM lesson_data ld
JOIN public.learning_paths lp
    ON lp.code = 'postgresql-dba'
JOIN public.learning_modules lm
    ON lm.path_id = lp.id
   AND lm.title = ld.module_title
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.lesson_slug
);


-- =========================================================
-- Verification
-- Expected: 2 installation and configuration lessons.
-- =========================================================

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
WHERE l.slug IN (
    'postgresql-installation-cluster-initialization',
    'postgresql-configuration-parameters-reload-restart'
)
ORDER BY l.sort_order;

-- ============================================================
-- DBAverse Part 3C - Chunk 1
-- PostgreSQL Databases, Schemas, Tables and System Catalogs
-- ============================================================

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Databases, Schemas, Tables and System Catalogs'::text AS title,
        'postgresql-databases-schemas-tables-system-catalogs'::text AS slug,
        'Understand PostgreSQL database hierarchy, schemas, tables, system catalogs and object resolution.'::text AS summary,
        40 AS estimated_minutes,
        'beginner'::text AS difficulty,
        10 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. PostgreSQL Object Hierarchy",
    "body": "A PostgreSQL cluster contains multiple databases. Each database contains schemas, and schemas contain tables, views, indexes, sequences, functions and other objects.",
    "key_points": [
      "A cluster is the collection of databases managed by a PostgreSQL server.",
      "A database is a logical database inside the cluster.",
      "A schema is a namespace inside a database.",
      "Tables store rows and columns.",
      "Indexes support efficient data retrieval.",
      "Sequences generate numeric values.",
      "Functions implement reusable database logic."
    ]
  },
  {
    "type": "concept",
    "title": "2. Database and Schema Fundamentals",
    "body": "A database provides a logical boundary for application objects and connections. A schema organizes objects within a database and helps avoid naming conflicts.",
    "key_points": [
      "A database can contain multiple schemas.",
      "Two schemas can contain tables with the same name.",
      "A fully qualified name uses schema.object.",
      "Database and schema permissions are separate.",
      "Application-specific schemas help organize production environments."
    ],
    "example": "application.customers refers to the customers table inside the application schema."
  },
  {
    "type": "command",
    "title": "3. List Databases and Their Properties",
    "body": "Use pg_database to inspect databases in the current PostgreSQL cluster.",
    "command": "SELECT datname, pg_get_userbyid(datdba) AS owner, pg_encoding_to_char(encoding) AS encoding, datallowconn, datistemplate FROM pg_database ORDER BY datname;",
    "expected_output": "Database names, owners, encodings, connection allowances and template status.",
    "dba_notes": [
      "Check whether application databases have the expected owner.",
      "Template databases are used when creating new databases.",
      "datallowconn indicates whether ordinary connections are allowed."
    ]
  },
  {
    "type": "command",
    "title": "4. Inspect Schemas",
    "body": "Use pg_namespace to inspect schemas and their owners.",
    "command": "SELECT nspname AS schema_name, pg_get_userbyid(nspowner) AS owner FROM pg_namespace WHERE nspname NOT LIKE 'pg_toast%' ORDER BY nspname;",
    "expected_output": "A list of schemas and their owners.",
    "dba_notes": [
      "Review unexpected schemas.",
      "Check ownership after application deployments.",
      "Do not remove PostgreSQL system schemas."
    ]
  },
  {
    "type": "concept",
    "title": "5. PostgreSQL System Catalogs",
    "body": "PostgreSQL maintains metadata about databases, schemas, tables, indexes, columns, constraints and roles in system catalogs.",
    "key_points": [
      "pg_database: database metadata.",
      "pg_namespace: schema metadata.",
      "pg_class: tables, indexes and views.",
      "pg_attribute: relation column metadata.",
      "pg_constraint: constraint metadata.",
      "pg_roles: role information.",
      "pg_index: index metadata."
    ],
    "warning": "Never manually update or delete rows from PostgreSQL system catalogs. Use supported SQL commands."
  },
  {
    "type": "command",
    "title": "6. Inspect Tables and Relations",
    "body": "pg_class stores metadata about relation-like objects.",
    "command": "SELECT n.nspname AS schema_name, c.relname AS object_name, c.relkind, c.relpersistence FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE n.nspname NOT IN ('pg_catalog', 'information_schema') AND n.nspname NOT LIKE 'pg_toast%' ORDER BY n.nspname, c.relname LIMIT 100;",
    "expected_output": "Relation names, schemas, relation kinds and persistence types.",
    "key_points": [
      "relkind r: ordinary table.",
      "relkind i: index.",
      "relkind v: view.",
      "relkind m: materialized view.",
      "relkind S: sequence.",
      "relpersistence p: permanent, u: unlogged, t: temporary."
    ]
  },
  {
    "type": "command",
    "title": "7. Explore information_schema",
    "body": "information_schema provides standardized metadata views. It is useful for portable SQL and application metadata discovery.",
    "command": "SELECT table_schema, table_name, table_type FROM information_schema.tables WHERE table_schema NOT IN ('pg_catalog', 'information_schema') ORDER BY table_schema, table_name LIMIT 100;",
    "expected_output": "Visible tables and views with their schema and object type.",
    "dba_notes": [
      "Visibility depends on the current user's privileges.",
      "information_schema is standardized across SQL database systems.",
      "PostgreSQL system catalogs expose additional PostgreSQL-specific information."
    ]
  },
  {
    "type": "concept",
    "title": "8. Understand search_path",
    "body": "search_path determines the schemas PostgreSQL searches when an object is referenced without a schema qualifier. It also has security implications when users can create objects in schemas earlier in the search path.",
    "commands": [
      "SHOW search_path;",
      "SELECT current_schema();",
      "SELECT current_schemas(true);"
    ],
    "key_points": [
      "Qualify important objects with schema names where appropriate.",
      "Review search_path for application and administrative roles.",
      "Avoid trusting writable schemas in security-sensitive search paths."
    ]
  },
  {
    "type": "troubleshooting",
    "title": "9. Production Scenario: Table Not Found",
    "body": "An application reports that relation customers does not exist, even though the DBA can see the table.",
    "diagnostic_command": "SELECT table_schema, table_name FROM information_schema.tables WHERE table_name = 'customers';",
    "diagnostic_steps": [
      "Confirm the application is connected to the correct database.",
      "Check whether the table exists in another schema.",
      "Inspect the application's search_path.",
      "Check schema USAGE and table privileges.",
      "Try querying the fully qualified schema.table name."
    ],
    "possible_root_causes": [
      "Wrong database connection.",
      "Incorrect search_path.",
      "Object created in another schema.",
      "Missing permissions."
    ]
  },
  {
    "type": "exercise",
    "title": "10. Practical DBA Exercise",
    "body": "Investigate PostgreSQL metadata without changing database objects.",
    "tasks": [
      "List all databases and identify their owners.",
      "List non-system schemas.",
      "Find ordinary tables in the public schema.",
      "Inspect your session search_path.",
      "Find all visible tables named customers."
    ],
    "expected_learning": "Understand the database, schema and relation hierarchy and diagnose object-resolution problems."
  },
  {
    "type": "interview",
    "title": "11. DBA Interview Questions",
    "questions": [
      {
        "question": "What is the difference between a database and a schema?",
        "answer": "A database is a logical database within a cluster. A schema is a namespace inside a database that contains objects."
      },
      {
        "question": "What is pg_class used for?",
        "answer": "It stores metadata about relation-like objects including tables, indexes, views and sequences."
      },
      {
        "question": "What is search_path?",
        "answer": "It determines the schema search order for resolving unqualified object names."
      },
      {
        "question": "Can one ordinary PostgreSQL connection directly query two databases?",
        "answer": "No. A connection is associated with one database. Extensions or external mechanisms can provide alternatives."
      }
    ]
  }
]
$json$::jsonb AS content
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
    ld.sort_order,
    true
FROM lesson_data ld
CROSS JOIN target_module tm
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
WHERE l.slug = 'postgresql-databases-schemas-tables-system-catalogs';

-- ============================================================
-- DBAverse Part 3C - Chunk 2
-- PostgreSQL Storage Internals
-- Pages, Heap, TOAST and Tablespaces
-- ============================================================

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Storage Internals: Pages, Heap, TOAST and Tablespaces'::text AS title,
        'postgresql-storage-pages-heap-toast-tablespaces'::text AS slug,
        'Understand PostgreSQL physical storage, relation files, heap pages, TOAST storage, tablespaces and storage inspection.'::text AS summary,
        45 AS estimated_minutes,
        'intermediate'::text AS difficulty,
        20 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. How PostgreSQL Stores Data",
    "body": "PostgreSQL stores persistent database data in its cluster data directory. Tables and indexes are represented by physical storage files managed internally by PostgreSQL.",
    "key_points": [
      "The data directory contains cluster-level files and directories.",
      "Tables and indexes have physical storage representations.",
      "A relation can occupy multiple physical segments.",
      "Temporary and unlogged relations have different persistence behavior.",
      "Never manipulate relation files manually while PostgreSQL is running."
    ]
  },
  {
    "type": "concept",
    "title": "2. PostgreSQL Pages and Blocks",
    "body": "PostgreSQL organizes relation storage into fixed-size pages, also called blocks. The default block size is commonly 8 KB in standard builds, but it is determined at PostgreSQL build time.",
    "key_points": [
      "A page is a basic unit of relation storage.",
      "Pages contain a page header, item identifiers and tuple data.",
      "A standard table uses heap storage.",
      "Indexes use their own page structures.",
      "Use SHOW block_size to confirm the server block size."
    ],
    "command": "SHOW block_size;",
    "expected_output": "The server block size in bytes, commonly 8192."
  },
  {
    "type": "concept",
    "title": "3. Heap Tables and Tuple Storage",
    "body": "A standard PostgreSQL table uses a heap storage structure. Rows are stored as tuples within pages. PostgreSQL MVCC means updates and deletes can leave obsolete tuple versions until vacuum can reclaim or reuse their space.",
    "key_points": [
      "INSERT creates a new row version.",
      "UPDATE generally creates a new tuple version.",
      "DELETE marks a row version as deleted rather than immediately removing its physical bytes.",
      "VACUUM helps reclaim space for reuse.",
      "Reusable space does not necessarily reduce the operating-system file size."
    ]
  },
  {
    "type": "command",
    "title": "4. Inspect Database and Relation Sizes",
    "body": "PostgreSQL provides functions to inspect storage consumed by databases, tables and indexes.",
    "commands": [
      "SELECT current_database() AS database_name, pg_size_pretty(pg_database_size(current_database())) AS database_size;",
      "SELECT pg_size_pretty(pg_relation_size('pg_catalog.pg_class')) AS table_storage;",
      "SELECT pg_size_pretty(pg_total_relation_size('pg_catalog.pg_class')) AS total_storage;"
    ],
    "key_points": [
      "pg_relation_size reports the size of a relation fork.",
      "pg_table_size includes table and associated TOAST storage but excludes indexes.",
      "pg_indexes_size reports the total size of indexes attached to a table.",
      "pg_total_relation_size includes table storage and indexes.",
      "pg_size_pretty formats byte counts for easier reading."
    ]
  },
  {
    "type": "concept",
    "title": "5. TOAST Storage",
    "body": "TOAST stands for The Oversized-Attribute Storage Technique. PostgreSQL uses it for rows containing large variable-length values that cannot conveniently be stored inline in the main heap tuple. Values can be compressed or moved out of line into an associated TOAST table.",
    "key_points": [
      "TOAST is relevant for large text and bytea values.",
      "PostgreSQL manages TOAST tables automatically.",
      "A table may have an associated TOAST relation.",
      "TOAST storage contributes to overall table storage.",
      "Do not manually modify TOAST relations."
    ]
  },
  {
    "type": "command",
    "title": "6. Identify Tables with TOAST Relations",
    "body": "Inspect pg_class to identify tables with associated TOAST relations.",
    "command": "SELECT n.nspname AS schema_name, c.relname AS table_name, c.reltoastrelid::regclass AS toast_relation FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE c.relkind = 'r' AND c.reltoastrelid <> 0 AND n.nspname NOT IN ('pg_catalog', 'information_schema') ORDER BY n.nspname, c.relname LIMIT 100;",
    "expected_output": "Tables with an associated TOAST relation and the TOAST relation name.",
    "dba_notes": [
      "The presence of a TOAST relation does not automatically indicate a problem.",
      "Large values and update patterns influence TOAST activity.",
      "Inspect total relation size before investigating storage growth."
    ]
  },
  {
    "type": "concept",
    "title": "7. Tablespaces",
    "body": "Tablespaces allow database objects to be stored in different physical filesystem locations. PostgreSQL has pg_default and pg_global tablespaces by default.",
    "key_points": [
      "pg_default is the default tablespace for ordinary database objects.",
      "pg_global stores cluster-wide shared system catalogs.",
      "A database can have a default tablespace.",
      "Individual tables and indexes can be assigned to tablespaces.",
      "Tablespaces do not replace capacity monitoring or backup planning."
    ],
    "warning": "Creating or moving tablespaces requires filesystem planning, permissions and backup consideration. Never move PostgreSQL data files manually."
  },
  {
    "type": "command",
    "title": "8. Inspect Tablespaces",
    "body": "Use pg_tablespace to inspect tablespace metadata.",
    "command": "SELECT spcname AS tablespace_name, pg_get_userbyid(spcowner) AS owner, pg_tablespace_location(oid) AS location FROM pg_tablespace ORDER BY spcname;",
    "expected_output": "Tablespace names, owners and filesystem locations.",
    "dba_notes": [
      "Built-in tablespaces may have an empty location.",
      "Check custom tablespace filesystem paths at operating-system level.",
      "Tablespace metadata does not report available disk capacity."
    ]
  },
  {
    "type": "troubleshooting",
    "title": "9. Production Scenario: Unexpected Storage Growth",
    "body": "A PostgreSQL database grows rapidly even though the application team reports that the number of active records has remained stable.",
    "diagnostic_command": "SELECT schemaname, relname, pg_size_pretty(pg_total_relation_size(relid)) AS total_size, pg_size_pretty(pg_relation_size(relid)) AS heap_size, pg_size_pretty(pg_indexes_size(relid)) AS indexes_size FROM pg_stat_user_tables ORDER BY pg_total_relation_size(relid) DESC LIMIT 20;",
    "diagnostic_steps": [
      "Compare database size over time.",
      "Identify the largest tables using pg_total_relation_size.",
      "Compare heap, TOAST and index sizes.",
      "Review update and delete patterns.",
      "Inspect vacuum and autovacuum activity.",
      "Check whether long-running transactions are delaying cleanup."
    ],
    "possible_root_causes": [
      "Growing indexes.",
      "Large TOAST values.",
      "Dead tuples and delayed vacuum cleanup.",
      "Long-running transactions preventing cleanup.",
      "Normal application data growth."
    ]
  },
  {
    "type": "exercise",
    "title": "10. Practical DBA Exercise",
    "body": "Perform a read-only storage investigation.",
    "tasks": [
      "Check the PostgreSQL block size.",
      "Check the current database size.",
      "List the 10 largest user tables by total size.",
      "Compare heap size and index size.",
      "List tables with TOAST relations.",
      "Inspect configured tablespaces."
    ],
    "expected_learning": "Understand where PostgreSQL stores data and identify which database objects contribute most to storage consumption."
  },
  {
    "type": "interview",
    "title": "11. DBA Interview Questions",
    "questions": [
      {
        "question": "What is a PostgreSQL page?",
        "answer": "A fixed-size storage block used to organize relation data. The default is commonly 8 KB, subject to the server build."
      },
      {
        "question": "What is TOAST?",
        "answer": "A PostgreSQL mechanism for storing large variable-length attributes through compression or out-of-line storage."
      },
      {
        "question": "What is the difference between pg_table_size and pg_total_relation_size?",
        "answer": "pg_table_size includes table and associated TOAST storage but excludes indexes. pg_total_relation_size also includes indexes."
      },
      {
        "question": "Does ordinary VACUUM shrink a table file at operating-system level?",
        "answer": "Ordinary VACUUM generally makes space reusable inside the relation. It does not normally return all reclaimed space to the operating system."
      }
    ]
  }
]
$json$::jsonb AS content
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
    ld.sort_order,
    true
FROM lesson_data ld
CROSS JOIN target_module tm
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
WHERE l.slug = 'postgresql-storage-pages-heap-toast-tablespaces';

