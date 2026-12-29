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

-- ============================================================
-- DBAverse Part 3D - Chunk 1
-- PostgreSQL Roles, Users and Privilege Management
-- ============================================================

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Roles, Users and Privilege Management'::text AS title,
        'postgresql-roles-users-privilege-management'::text AS slug,
        'Learn PostgreSQL role architecture, login roles, group roles, ownership, memberships, GRANT, REVOKE and privilege auditing.'::text AS summary,
        45 AS estimated_minutes,
        'beginner'::text AS difficulty,
        10 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. PostgreSQL Users and Roles",
    "body": "PostgreSQL uses a unified role system. A role can represent a login identity, a group of privileges, or an object owner. The LOGIN attribute allows a role to authenticate and establish a session. A role without LOGIN can be used as a group role.",
    "key_points": [
      "A user is effectively a role with LOGIN.",
      "A role can own database objects.",
      "Roles can receive privileges directly.",
      "Roles can inherit privileges from other roles.",
      "Role definitions are cluster-wide, not limited to one database."
    ]
  },
  {
    "type": "concept",
    "title": "2. LOGIN and NOLOGIN Roles",
    "body": "LOGIN determines whether a role can authenticate. NOLOGIN roles are commonly used to organize privileges and provide reusable permission groups.",
    "example": "A reporting_group role can have NOLOGIN. A reporting_user role can receive membership in reporting_group.",
    "key_points": [
      "LOGIN roles are used for connections.",
      "NOLOGIN roles can represent application permission groups.",
      "Separate identity from permission management.",
      "Avoid giving every application user independent direct grants."
    ]
  },
  {
    "type": "command",
    "title": "3. List PostgreSQL Roles",
    "body": "Use pg_roles to inspect role attributes.",
    "command": "SELECT rolname, rolsuper, rolinherit, rolcreaterole, rolcreatedb, rolcanlogin, rolreplication, rolconnlimit, rolvaliduntil FROM pg_roles ORDER BY rolname;",
    "expected_output": "Role names and attributes showing administrative capabilities, login permission, replication permission, connection limits and password validity.",
    "dba_notes": [
      "Identify roles with SUPERUSER privileges.",
      "Review unexpected CREATEROLE and CREATEDB permissions.",
      "Check login-enabled roles.",
      "Review connection limits and expiration settings."
    ]
  },
  {
    "type": "concept",
    "title": "4. Create a Role Hierarchy",
    "body": "A role hierarchy separates application identities from the privileges they need. A DBA can create group roles and assign application login roles as members.",
    "example": "Create a NOLOGIN role named application_reader and grant it SELECT privileges. Assign application_user as a member of application_reader.",
    "warning": "The following commands are examples for a controlled test environment. Do not create production roles without an approved access design."
  },
  {
    "type": "command",
    "title": "5. Create Roles Safely",
    "body": "These examples demonstrate how to create group and login roles. Run only in a test database with an authorized administrator account.",
    "commands": [
      "CREATE ROLE application_reader NOLOGIN;",
      "CREATE ROLE application_user LOGIN;",
      "GRANT application_reader TO application_user;"
    ],
    "expected_output": "The group role and login role are created, and application_user becomes a member of application_reader.",
    "dba_notes": [
      "Use a secure password provisioning process for login roles.",
      "Avoid putting passwords in scripts committed to GitHub.",
      "Use managed secrets or an approved credential management process."
    ]
  },
  {
    "type": "concept",
    "title": "6. Understand GRANT and REVOKE",
    "body": "GRANT assigns privileges to roles. REVOKE removes privileges. Privileges can apply to databases, schemas, tables, sequences, functions and other objects.",
    "key_points": [
      "CONNECT permits a role to connect to a database, subject to other connection controls.",
      "USAGE on a schema permits object-name access within that schema.",
      "SELECT permits reading table data.",
      "INSERT, UPDATE and DELETE control common data modification operations.",
      "EXECUTE controls function execution.",
      "Ownership is different from an ordinary granted privilege."
    ]
  },
  {
    "type": "command",
    "title": "7. Grant Read-Only Access",
    "body": "The following example grants a role read-only access to existing tables in an application schema.",
    "commands": [
      "GRANT CONNECT ON DATABASE appdb TO application_reader;",
      "GRANT USAGE ON SCHEMA application TO application_reader;",
      "GRANT SELECT ON ALL TABLES IN SCHEMA application TO application_reader;"
    ],
    "expected_output": "The role receives connection, schema usage and SELECT privileges, assuming the database, schema and role exist.",
    "dba_notes": [
      "Replace appdb and application with real object names in a controlled environment.",
      "The ALL TABLES grant applies to existing objects.",
      "Default privileges are required to cover future objects created by a particular owner."
    ]
  },
  {
    "type": "command",
    "title": "8. Configure Default Privileges",
    "body": "ALTER DEFAULT PRIVILEGES controls privileges on future objects created by a specified role. It does not retroactively change existing objects.",
    "command": "ALTER DEFAULT PRIVILEGES FOR ROLE application_owner IN SCHEMA application GRANT SELECT ON TABLES TO application_reader;",
    "expected_output": "Future tables created by application_owner in the application schema receive SELECT privileges for application_reader.",
    "warning": "Default privileges are creator-specific. Repeat the configuration for each object-creating role that needs the same policy."
  },
  {
    "type": "command",
    "title": "9. Inspect Effective Table Privileges",
    "body": "Use information_schema.table_privileges to review table-level grants visible to the current session.",
    "command": "SELECT grantee, table_schema, table_name, privilege_type, is_grantable FROM information_schema.table_privileges WHERE table_schema NOT IN ('pg_catalog', 'information_schema') ORDER BY table_schema, table_name, grantee, privilege_type LIMIT 200;",
    "expected_output": "Visible table privileges, grantees and whether each privilege can be granted to other roles.",
    "dba_notes": [
      "Review unexpected PUBLIC grants.",
      "Consider inherited membership privileges.",
      "Object ownership and superuser capabilities are not fully represented by this view."
    ]
  },
  {
    "type": "troubleshooting",
    "title": "10. Production Scenario: Application Permission Denied",
    "body": "An application connects successfully but receives permission denied when reading a table.",
    "diagnostic_steps": [
      "Confirm the database and login role.",
      "Check whether the role can connect to the database.",
      "Check USAGE on the required schema.",
      "Check SELECT on the target table.",
      "Inspect role memberships and inherited privileges.",
      "Check whether the application is connecting with the expected role."
    ],
    "diagnostic_command": "SELECT current_database(), current_user, session_user, has_database_privilege(current_user, current_database(), 'CONNECT') AS can_connect;",
    "possible_root_causes": [
      "Missing database CONNECT privilege.",
      "Missing schema USAGE privilege.",
      "Missing table privilege.",
      "Incorrect role membership.",
      "Unexpected application connection identity."
    ]
  },
  {
    "type": "interview",
    "title": "11. DBA Interview Questions",
    "questions": [
      {
        "question": "What is the difference between a PostgreSQL user and a role?",
        "answer": "A user is a role with LOGIN. PostgreSQL uses roles for both login identities and permission grouping."
      },
      {
        "question": "Why use NOLOGIN roles?",
        "answer": "They allow DBAs to centralize permissions in reusable group roles and assign memberships to login roles."
      },
      {
        "question": "What is the difference between GRANT and ownership?",
        "answer": "GRANT assigns specific privileges. Ownership provides broader control over an object, including the ability to alter or drop it."
      },
      {
        "question": "Do ALTER DEFAULT PRIVILEGES affect existing tables?",
        "answer": "No. They affect future objects created by the specified role."
      },
      {
        "question": "What is the difference between CONNECT and USAGE?",
        "answer": "CONNECT permits a database connection. USAGE on a schema permits access to objects through that schema, subject to object privileges."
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
WHERE l.slug = 'postgresql-roles-users-privilege-management';

-- DBAverse
-- Part 3D - Chunk 2 (Corrected)
-- PostgreSQL Authentication, pg_hba.conf and Connection Security

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Authentication, pg_hba.conf and Connection Security' AS title,
        'postgresql-authentication-pg-hba-connection-security' AS slug,
        'Understand PostgreSQL client authentication, pg_hba.conf rules, password methods, SSL connections and production connection-security troubleshooting.' AS summary,
        50 AS estimated_minutes,
        'intermediate' AS difficulty,
        20 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. Authentication vs Authorization",
    "body": "Authentication answers who are you? Authorization answers what are you allowed to do? PostgreSQL authenticates a connecting client and then evaluates database, schema, table, sequence and other privileges. A successful password check does not automatically grant permission to read application tables. A role may authenticate successfully but still receive permission denied errors."
  },
  {
    "type": "concept",
    "title": "2. Understand the Connection Lifecycle",
    "body": "A client supplies a server address, port, database name, role name and authentication credentials or another supported identity mechanism. PostgreSQL accepts or rejects the network connection, evaluates host-based authentication rules where applicable, authenticates the role, and then checks database CONNECT and object privileges. The default PostgreSQL port is commonly 5432, but deployments can change it. Firewalls, DNS, routing and TLS negotiation can fail before SQL authentication is reached."
  },
  {
    "type": "concept",
    "title": "3. What is pg_hba.conf?",
    "body": "pg_hba.conf is PostgreSQL's host-based authentication configuration file. It defines which connection types, databases, roles and client addresses may connect, and which authentication method is required. Rules are evaluated in order. PostgreSQL uses the first matching record; it does not continue searching for a later rule if authentication under the first matching rule fails. A broad earlier rule can therefore shadow a more restrictive later rule."
  },
  {
    "type": "concept",
    "title": "4. Understand pg_hba.conf Record Types",
    "body": "Common record types include local for Unix-domain socket connections, host for TCP connections with or without SSL, hostssl for TCP connections requiring SSL, and hostnossl for TCP connections without SSL. Records can specify database names, role names, client address ranges and authentication methods. CIDR notation such as 192.0.2.0/24 represents an IPv4 network. IPv6 networks can also be specified. The correct configuration depends on the actual client network and deployment."
  },
  {
    "type": "concept",
    "title": "5. PostgreSQL Authentication Methods",
    "body": "scram-sha-256 is the recommended password authentication method for modern PostgreSQL deployments when clients support it. md5 is a legacy method and is deprecated in current PostgreSQL releases. trust permits matching clients without password authentication and is dangerous outside tightly controlled environments. peer checks the operating-system identity for local connections on supported systems. Other methods include certificate, LDAP, PAM and GSSAPI, subject to platform, build and deployment support. Choose methods based on security requirements and client compatibility."
  },
  {
    "type": "command",
    "title": "6. Find the Active Authentication Configuration",
    "body": "Use these read-only SQL commands to identify the configured host-based authentication file and related server settings. Access to the file itself depends on operating-system permissions and the database hosting provider.",
    "code": "SHOW hba_file;\nSHOW config_file;\nSHOW port;\nSHOW ssl;"
  },
  {
    "type": "command",
    "title": "7. Inspect Authentication Rule Parsing",
    "body": "The pg_hba_file_rules system view helps DBAs inspect parsed authentication records, their order and parsing errors. Review the error column after a configuration change. Column availability and details can vary by PostgreSQL version. The view does not mean a managed database customer can edit the underlying file.",
    "code": "SELECT line_number, type, database, user_name, address, auth_method, error\nFROM pg_hba_file_rules\nORDER BY line_number;"
  },
  {
    "type": "command",
    "title": "8. Verify SSL Connections",
    "body": "SHOW ssl reports whether server-side SSL is enabled in the PostgreSQL configuration. pg_stat_ssl provides SSL information for active sessions. Join it with pg_stat_activity to inspect connection identities and database names. Client-side certificate and hostname verification must also be configured correctly; an encrypted connection alone does not guarantee that the client verified the intended server.",
    "code": "SHOW ssl;\n\nSELECT a.pid, a.usename, a.datname, a.client_addr,\n       s.ssl, s.version, s.cipher\nFROM pg_stat_activity a\nLEFT JOIN pg_stat_ssl s ON s.pid = a.pid\nWHERE a.pid = pg_backend_pid();"
  },
  {
    "type": "command",
    "title": "9. Reload Authentication Configuration",
    "body": "On self-managed PostgreSQL, a configuration reload can apply supported pg_hba.conf changes without restarting the server. First validate the file and review PostgreSQL logs. After reloading, verify that the intended client can connect. A successful reload call does not prove every authentication rule is correct. Some configuration changes require a restart rather than a reload.",
    "code": "SELECT pg_reload_conf();\n\nSELECT line_number, type, database, user_name, address, auth_method, error\nFROM pg_hba_file_rules\nORDER BY line_number;"
  },
  {
    "type": "troubleshooting",
    "title": "10. Production Scenario: Connection Authentication Failure",
    "body": "Scenario: An application deployment suddenly reports connection failures. Start by separating network failures from PostgreSQL authentication failures. Check DNS resolution, server reachability, port, firewall and connection pool configuration. For a no pg_hba.conf entry message, verify the database, role, client address, SSL mode and first matching authentication rule. For password authentication failed, verify the intended role, credential source, password rotation and supported authentication method. For SSL errors, compare client SSL settings with server requirements and certificate validation. Never solve a production access problem by adding a broad trust rule. Use least-privilege rules and test from the actual application network.",
    "checklist": [
      "Confirm hostname, port and database name.",
      "Check network reachability and firewall rules.",
      "Confirm the application is using the expected role.",
      "Inspect the first matching authentication rule.",
      "Check password rotation and authentication compatibility.",
      "Verify SSL mode and certificate validation.",
      "Review server logs and retry after an approved correction."
    ]
  },
  {
    "type": "concept",
    "title": "11. Managed PostgreSQL and Supabase",
    "body": "Managed database platforms often control authentication configuration and do not expose the underlying pg_hba.conf file for customer editing. Supabase hosted PostgreSQL users should use supported dashboard settings, network restrictions, database credentials and SSL configuration rather than attempting to modify server files. Never expose a Supabase service_role key in browser code. Keep privileged credentials on trusted server-side systems."
  },
  {
    "type": "exercise",
    "title": "12. Practical DBA Exercise",
    "body": "Using a PostgreSQL environment where you have read access, identify the active port, SSL status and HBA file path. Query pg_hba_file_rules and identify any parsing errors. Inspect your current connection in pg_stat_activity and pg_stat_ssl. Explain the difference between an authentication failure and a permission denied error. Do not modify production authentication rules for this exercise."
  },
  {
    "type": "interview",
    "title": "13. DBA Interview Questions",
    "questions": [
      "What is the difference between authentication and authorization?",
      "How does PostgreSQL select a pg_hba.conf rule?",
      "What is the difference between host, hostssl and hostnossl?",
      "Why is trust authentication dangerous?",
      "Why is scram-sha-256 preferred over legacy MD5 authentication?",
      "How can you identify pg_hba.conf parsing errors?",
      "Does pg_reload_conf() require a server restart?",
      "How would you troubleshoot a no pg_hba.conf entry error?",
      "How would you verify SSL for an active PostgreSQL session?",
      "Why can managed PostgreSQL platforms restrict direct HBA file changes?"
    ]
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
WHERE l.slug = 'postgresql-authentication-pg-hba-connection-security';

-- DBAverse
-- Part 3D - Chunk 3
-- PostgreSQL Row-Level Security and Secure Access Design

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Row-Level Security and Secure Access Design' AS title,
        'postgresql-row-level-security-secure-access-design' AS slug,
        'Learn PostgreSQL row-level security, policy design, USING and WITH CHECK expressions, policy auditing and secure multi-tenant access patterns.' AS summary,
        55 AS estimated_minutes,
        'intermediate' AS difficulty,
        30 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. What is Row-Level Security?",
    "body": "Row-Level Security (RLS) controls which individual rows a database role can read or modify. Traditional GRANT and REVOKE permissions generally control access at the database-object level. RLS adds row-level restrictions after the role has the required object privileges. It is useful for multi-tenant applications, department-based access, customer-owned records and restricted operational data. RLS does not replace authentication, role management or ordinary SQL privileges."
  },
  {
    "type": "concept",
    "title": "2. Enable and Force Row-Level Security",
    "body": "RLS is enabled separately for each table. When RLS is enabled and no applicable policy permits access, normal roles are denied access to rows by default. Table owners typically bypass RLS unless FORCE ROW LEVEL SECURITY is enabled. Superusers and roles with the BYPASSRLS attribute can bypass RLS. These exceptions must be included in the security design and testing strategy."
  },
  {
    "type": "command",
    "title": "3. Enable RLS on a Table",
    "body": "The following is an educational example for a dedicated test table. Do not execute it against a production table without reviewing application behavior and access requirements. Enabling RLS without appropriate policies can immediately block application queries.",
    "code": "ALTER TABLE app.customer_records ENABLE ROW LEVEL SECURITY;\n\n-- Optional: apply RLS to the table owner as well.\nALTER TABLE app.customer_records FORCE ROW LEVEL SECURITY;"
  },
  {
    "type": "concept",
    "title": "4. Understand USING and WITH CHECK",
    "body": "USING determines which existing rows a policy makes visible or eligible for operations such as UPDATE and DELETE. WITH CHECK determines whether a new or modified row is allowed to be stored. For INSERT, WITH CHECK validates the proposed row. For UPDATE, USING can restrict which existing rows may be changed, while WITH CHECK validates the resulting row. Incorrect expressions can permit cross-tenant access or prevent legitimate application updates."
  },
  {
    "type": "command",
    "title": "5. Create a Tenant Isolation Policy",
    "body": "This example assumes the table contains a tenant_id column and the database session exposes a trusted current tenant identity through an application-specific mechanism. The placeholder expression must be replaced with a correctly secured identity source. Never trust a client-controlled tenant identifier without validating its authenticity.",
    "code": "CREATE POLICY customer_records_tenant_policy\nON app.customer_records\nFOR ALL\nTO application_user\nUSING (tenant_id = current_setting('app.tenant_id', true)::uuid)\nWITH CHECK (tenant_id = current_setting('app.tenant_id', true)::uuid);",
    "warning": "This is a teaching example, not a complete production identity system. A client able to freely set app.tenant_id could impersonate another tenant. The tenant context must be established and protected by a trusted application layer or an appropriate database identity design."
  },
  {
    "type": "concept",
    "title": "6. Policy Types and Policy Combination",
    "body": "Policies can apply to SELECT, INSERT, UPDATE, DELETE or ALL operations. They can target PUBLIC or specific database roles. PostgreSQL supports permissive and restrictive policies. Permissive policies are combined using OR, while restrictive policies are combined using AND. At least one permissive policy must allow access, and restrictive policies further constrain that access. Review every policy together; adding a new permissive policy can unintentionally broaden access."
  },
  {
    "type": "command",
    "title": "7. Audit Existing RLS Policies",
    "body": "Use the pg_policies system view to inspect configured policies, including their command, target roles and expressions. This is a read-only inspection query. Combine this review with table ownership, role attributes and ordinary GRANT privileges to understand the complete access model.",
    "code": "SELECT schemaname,\n       tablename,\n       policyname,\n       permissive,\n       roles,\n       cmd,\n       qual,\n       with_check\nFROM pg_policies\nWHERE schemaname NOT IN ('pg_catalog', 'information_schema')\nORDER BY schemaname, tablename, policyname;"
  },
  {
    "type": "concept",
    "title": "8. RLS, Table Ownership and Privileged Roles",
    "body": "Table owners normally bypass RLS unless FORCE ROW LEVEL SECURITY is enabled. Superusers and roles with BYPASSRLS can bypass row-level policies. SECURITY DEFINER functions also require careful review because they execute with the function owner's privileges. Restrict ownership and privileged attributes, avoid unnecessary BYPASSRLS grants, and review function search_path settings. Test policies using the same roles and connection context used by the application."
  },
  {
    "type": "concept",
    "title": "9. RLS and Supabase Security",
    "body": "Supabase commonly uses PostgreSQL RLS to isolate application data. Policies can use auth.uid() to identify the authenticated user when the request is made through the supported Supabase authentication context. A policy should verify that the requested row belongs to the authenticated user or an authorized tenant. Tables exposed through the API must have carefully reviewed privileges and RLS policies. The service_role key bypasses RLS and must never be placed in browser or mobile frontend code. Keep privileged credentials on trusted server-side systems."
  },
  {
    "type": "troubleshooting",
    "title": "10. Production Scenario: Users Can See Other Tenants' Data",
    "body": "Scenario: A multi-tenant application reports that one customer can view another customer's records. Treat this as a security incident. Review table RLS status, every policy, permissive versus restrictive behavior, tenant identity derivation, role membership, table ownership, BYPASSRLS attributes and SECURITY DEFINER functions. Verify whether application connections use the expected authenticated identity. Preserve evidence, restrict affected access using an approved incident process, and test corrections with separate tenant accounts. Do not assume that enabling RLS alone guarantees isolation.",
    "checklist": [
      "Confirm RLS is enabled on every exposed sensitive table.",
      "Review all policies and their USING and WITH CHECK expressions.",
      "Check for overly broad PUBLIC or permissive policies.",
      "Inspect table owners and privileged role attributes.",
      "Review SECURITY DEFINER functions and their search_path.",
      "Verify tenant identity comes from a trusted source.",
      "Test access with multiple independent tenant accounts.",
      "Document the incident and validate the remediation."
    ]
  },
  {
    "type": "exercise",
    "title": "11. Practical DBA Exercise",
    "body": "In a non-production PostgreSQL environment, inspect pg_policies and identify tables with RLS enabled. Review the policies for one table and explain which rows a SELECT policy permits. Compare USING and WITH CHECK for an UPDATE policy. Identify whether the table owner or any privileged role can bypass RLS. If using Supabase, inspect an existing application policy that uses auth.uid() and explain how it binds records to the authenticated user. Do not weaken production policies for testing."
  },
  {
    "type": "interview",
    "title": "12. DBA Interview Questions",
    "questions": [
      "What is PostgreSQL Row-Level Security?",
      "What happens when RLS is enabled but no policy exists?",
      "What is the difference between USING and WITH CHECK?",
      "How are permissive and restrictive policies combined?",
      "Can a table owner bypass RLS?",
      "What is the purpose of FORCE ROW LEVEL SECURITY?",
      "Which PostgreSQL roles can bypass RLS?",
      "Why does RLS not replace GRANT and REVOKE?",
      "How would you troubleshoot unexpected cross-tenant data visibility?",
      "How does Supabase use auth.uid() in RLS policies?",
      "Why must a service_role key never be exposed in frontend code?"
    ]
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
WHERE l.slug = 'postgresql-row-level-security-secure-access-design';

-- DBAverse
-- Part 3E - Chunk 1
-- PostgreSQL Logical Backups: pg_dump, pg_dumpall and pg_restore

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Logical Backups: pg_dump, pg_dumpall and pg_restore' AS title,
        'postgresql-logical-backups-pg-dump-pg-restore' AS slug,
        'Master PostgreSQL logical backup strategies using pg_dump, pg_dumpall and pg_restore, including backup formats, selective backups, restore workflows and production troubleshooting.' AS summary,
        55 AS estimated_minutes,
        'beginner' AS difficulty,
        10 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. Understanding PostgreSQL Backup Types",
    "body": "PostgreSQL backup strategies are commonly divided into logical and physical backups. Logical backups export database objects and data into a portable representation using tools such as pg_dump. Physical backups copy the database cluster files and are used with WAL for recovery and replication workflows. Logical backups are useful for selective restoration, migrations and object-level recovery. Physical backups are useful for full-cluster recovery and point-in-time recovery when configured appropriately. A production DBA should understand both approaches and select them according to recovery requirements."
  },
  {
    "type": "concept",
    "title": "2. Understand pg_dump",
    "body": "pg_dump creates a consistent logical backup of a single PostgreSQL database. It can export the entire database or selected schemas, tables and other supported objects. It does not normally back up cluster-wide global objects such as roles and tablespaces. pg_dump uses a consistent snapshot, allowing the backup to represent a database state while concurrent transactions continue. The tool connects to the database and reads its contents; it does not create a physical copy of the entire database cluster."
  },
  {
    "type": "command",
    "title": "3. Create a Custom-Format Database Backup",
    "body": "The custom format is commonly preferred for flexible restoration with pg_restore. The following is an operating-system shell command, not SQL for the Supabase SQL Editor. Use a secure destination directory, an approved backup account and a supported pg_dump version.",
    "code": "pg_dump -h DB_HOST -p 5432 -U backup_user -d appdb -F c -f appdb_backup.dump",
    "notes": [
      "Replace DB_HOST and appdb with your actual connection details.",
      "-F c selects custom archive format.",
      "-f specifies the output file.",
      "Use a password prompt or a secure credential mechanism rather than putting passwords directly in command history.",
      "Use a pg_dump client version compatible with the target PostgreSQL server; pg_dump cannot dump a server newer than its own major version."
    ]
  },
  {
    "type": "concept",
    "title": "4. Understand pg_dump Backup Formats",
    "body": "pg_dump supports several output formats. Plain text (-F p) produces SQL statements that can be restored with psql. Custom (-F c) produces a compressed archive that can be inspected and restored selectively with pg_restore. Directory (-F d) creates a directory archive and supports parallel dumping and restoration. Tar (-F t) creates a tar archive with more limited flexibility than custom format. Choose a format based on restore requirements, storage, parallelism and operational tooling."
  },
  {
    "type": "command",
    "title": "5. Backup Selected Schemas and Tables",
    "body": "A DBA can create a targeted logical backup for a schema or selected tables. Selective backups are useful for migrations and object-level recovery, but they are not substitutes for a complete disaster recovery backup. Dependencies such as referenced tables, types, extensions and functions must be considered during restoration.",
    "code": "# Backup one schema\npg_dump -h DB_HOST -U backup_user -d appdb -F c -n sales -f sales_schema.dump\n\n# Backup selected tables\npg_dump -h DB_HOST -U backup_user -d appdb -F c -t public.customers -t public.orders -f selected_tables.dump\n\n# Exclude a large table\npg_dump -h DB_HOST -U backup_user -d appdb -F c -T public.audit_history -f appdb_without_audit.dump",
    "notes": [
      "The -n option selects a schema.",
      "The -t option selects a table and can be repeated.",
      "The -T option excludes a table.",
      "Review object dependencies and excluded data before relying on a selective backup."
    ]
  },
  {
    "type": "concept",
    "title": "6. pg_dumpall and Global Objects",
    "body": "pg_dumpall creates a logical dump of all databases in a PostgreSQL cluster and can include global objects such as roles and tablespaces. It produces a plain SQL script rather than a custom-format archive. The --globals-only option exports global objects without dumping database contents. Global-object backups are important because restoring a database alone may not recreate its original role ownership and permissions. Review the script carefully and protect it because it can contain sensitive role-related information."
  },
  {
    "type": "command",
    "title": "7. Backup Global Objects and All Databases",
    "body": "These examples run from a trusted operating-system shell. Protect the output files with appropriate access controls. A complete pg_dumpall operation may require elevated database privileges to read all required objects.",
    "code": "# Backup roles and tablespaces\npg_dumpall -h DB_HOST -U postgres --globals-only -f globals.sql\n\n# Backup all databases\npg_dumpall -h DB_HOST -U postgres -f cluster_logical_backup.sql",
    "notes": [
      "The globals-only dump should be considered separately during recovery planning.",
      "A full pg_dumpall script can be large and may take longer to restore than parallel custom-format backups.",
      "Managed PostgreSQL providers may restrict access to some global objects."
    ]
  },
  {
    "type": "command",
    "title": "8. Inspect and Restore a Custom Archive",
    "body": "pg_restore can inspect an archive before restoration. A DBA should review the archive contents and target database before running a restore. For a new empty database, create the target database separately and restore into it. Avoid using destructive cleanup options against an existing production database unless a reviewed recovery plan explicitly requires it.",
    "code": "pg_restore --list appdb_backup.dump\n\n# Restore into an existing, empty target database\npg_restore -h TARGET_HOST -U restore_user -d appdb_recovery appdb_backup.dump\n\n# Parallel restore example\npg_restore -h TARGET_HOST -U restore_user -d appdb_recovery -j 4 appdb_backup.dump",
    "notes": [
      "The target database must already exist.",
      "Parallel restore with -j is supported for suitable archive formats, including custom and directory.",
      "Choose worker count according to available CPU, memory and storage performance.",
      "Check restore logs and command exit status."
    ]
  },
  {
    "type": "command",
    "title": "9. Restore a Plain SQL Backup",
    "body": "A plain SQL dump is restored with psql rather than pg_restore. The target database should be prepared according to the recovery plan. The ON_ERROR_STOP setting causes psql to stop when a SQL error occurs instead of continuing through the remaining script.",
    "code": "createdb -h TARGET_HOST -U restore_user appdb_recovery\n\npsql -h TARGET_HOST -U restore_user -d appdb_recovery -v ON_ERROR_STOP=1 -f appdb_backup.sql",
    "notes": [
      "createdb is a command-line utility.",
      "Use an isolated recovery database for testing.",
      "Do not redirect a production application to the restored database until validation is complete."
    ]
  },
  {
    "type": "concept",
    "title": "10. Backup Validation and Retention",
    "body": "A successful backup command does not prove that the backup is recoverable. Validate command exit status, archive integrity, file size, backup completion time and expected database objects. Periodically restore backups into an isolated environment and validate tables, row counts, application queries, ownership and permissions. Store copies outside the primary database failure domain. Define retention policies based on compliance, business requirements, storage cost and recovery objectives. Protect backups with encryption and restricted access."
  },
  {
    "type": "troubleshooting",
    "title": "11. Production Scenario: Backup Completed but Restore Failed",
    "body": "Scenario: A nightly pg_dump completed, but the team discovers that the archive cannot be restored during a recovery exercise. Investigate the backup process exit status, archive integrity, available storage, PostgreSQL client version, missing extensions, role dependencies and target database compatibility. Check whether the backup process was interrupted or whether the destination file was incomplete. Review restore logs for missing objects, permission errors and dependency failures. Establish automated restore testing and alerting rather than relying only on backup job success.",
    "checklist": [
      "Check the backup command exit status.",
      "Verify archive readability with pg_restore --list.",
      "Confirm the backup file size and timestamp.",
      "Check client and server version compatibility.",
      "Identify required extensions and global objects.",
      "Review restore errors and object dependencies.",
      "Restore into an isolated test database.",
      "Validate application data and permissions."
    ]
  },
  {
    "type": "exercise",
    "title": "12. Practical DBA Exercise",
    "body": "In a non-production PostgreSQL environment, create a custom-format backup of a sample database. Inspect its archive contents with pg_restore --list. Restore it into a separate empty database. Compare schema objects, row counts, indexes, sequences and role ownership. Then create a globals-only dump and explain why it is separate from an ordinary pg_dump backup. Record backup duration, archive size and restore duration. Never experiment with destructive restore commands on production data."
  },
  {
    "type": "interview",
    "title": "13. PostgreSQL Backup Interview Questions",
    "questions": [
      "What is the difference between logical and physical backups?",
      "What is the purpose of pg_dump?",
      "What is the difference between custom and plain SQL dump formats?",
      "Can pg_dump back up multiple databases in one command?",
      "What is the purpose of pg_dumpall?",
      "Why are global objects backed up separately?",
      "What is the difference between pg_restore and psql?",
      "How do you restore selected tables from a custom archive?",
      "What is the purpose of parallel restore?",
      "How do you validate a PostgreSQL backup?",
      "Why should backups be restored periodically in a test environment?",
      "What risks should be considered before using --clean during restoration?"
    ]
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
WHERE l.slug = 'postgresql-logical-backups-pg-dump-pg-restore';

-- DBAverse
-- Part 3E - Chunk 2
-- PostgreSQL Physical Backups: pg_basebackup and WAL Management

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Physical Backups: pg_basebackup and WAL Management' AS title,
        'postgresql-physical-backups-pg-basebackup-wal-management' AS slug,
        'Understand PostgreSQL physical backup architecture, pg_basebackup, WAL generation, archiving, replication slots and production backup troubleshooting.' AS summary,
        60 AS estimated_minutes,
        'intermediate' AS difficulty,
        20 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. Physical Backup Architecture",
    "body": "A physical backup copies PostgreSQL cluster files rather than exporting SQL definitions and rows. It includes the physical database storage required to reconstruct a cluster, subject to the backup method and consistency requirements. Physical backups are commonly used for complete cluster recovery, standby creation and point-in-time recovery when combined with the required WAL files. Unlike logical backups, physical backups are generally tied to compatible PostgreSQL major versions, architecture and storage assumptions."
  },
  {
    "type": "concept",
    "title": "2. Understand the PostgreSQL Data Directory",
    "body": "The PostgreSQL data directory contains the cluster's physical database files and configuration-related files, depending on deployment. SHOW data_directory identifies the configured directory when the connected role has permission to view it. Important internal areas include base for database relation files, global for cluster-wide system catalogs, pg_wal for write-ahead log files and pg_tblspc for tablespace links. Never copy a live data directory using ordinary file-copy tools unless following a supported backup procedure that guarantees consistency."
  },
  {
    "type": "command",
    "title": "3. Inspect Physical Storage and WAL Configuration",
    "body": "These are read-only SQL inspection commands. The exact settings and permissions available depend on PostgreSQL version and hosting provider.",
    "code": "SHOW data_directory;\nSHOW wal_level;\nSHOW archive_mode;\nSHOW archive_command;\nSHOW max_wal_size;\nSHOW min_wal_size;\nSHOW wal_keep_size;"
  },
  {
    "type": "concept",
    "title": "4. What is pg_basebackup?",
    "body": "pg_basebackup creates a physical base backup of a running PostgreSQL cluster. It connects through the replication protocol and copies the required database files. It can produce plain directory output or tar archives. Depending on the selected options and PostgreSQL version, it can also collect WAL needed to make the backup consistent. The destination must have sufficient storage, and the process needs appropriate replication permissions and server configuration."
  },
  {
    "type": "command",
    "title": "5. Create a Physical Base Backup",
    "body": "The following examples run on a trusted operating-system shell against a self-managed PostgreSQL server. They are not SQL commands for Supabase SQL Editor. Use an approved replication account, secure credentials and a destination with sufficient disk capacity.",
    "code": "# Directory-format base backup\npg_basebackup -h DB_HOST -p 5432 -U replication_user \\\n  -D /backups/pg_basebackup -Fp -Xs -P\n\n# Tar-format backup\npg_basebackup -h DB_HOST -p 5432 -U replication_user \\\n  -D /backups/pg_basebackup_tar -Ft -Xs -P",
    "notes": [
      "-D specifies the backup destination.",
      "-Fp selects plain directory format.",
      "-Ft selects tar format.",
      "-Xs streams required WAL during backup.",
      "-P displays progress.",
      "Check supported options with pg_basebackup --help because options vary by PostgreSQL version."
    ]
  },
  {
    "type": "concept",
    "title": "6. Replication Permissions and Connection Requirements",
    "body": "pg_basebackup uses a replication connection. The account generally needs the REPLICATION attribute or an appropriate privileged role, along with authentication and network access. The server must permit replication connections through its authentication configuration. max_wal_senders must be sufficient for the backup and other replication clients. Managed providers may expose backup functionality through their own platform rather than allowing direct pg_basebackup access."
  },
  {
    "type": "concept",
    "title": "7. Write-Ahead Logging Fundamentals",
    "body": "PostgreSQL uses Write-Ahead Logging (WAL) to record changes before the corresponding data pages are written to their final data files. WAL supports crash recovery, replication and point-in-time recovery. Transactions generate WAL records. Checkpoints coordinate the process of flushing dirty data pages and establishing a recovery point. WAL generation rate depends on workload, bulk operations, transaction patterns and database configuration."
  },
  {
    "type": "command",
    "title": "8. Inspect WAL Activity",
    "body": "Use the following queries to inspect WAL activity and available statistics. Some statistics and functions vary by PostgreSQL version. pg_stat_wal is available in modern PostgreSQL versions. pg_current_wal_lsn and related functions require appropriate privileges and a supported server environment.",
    "code": "-- Inspect WAL statistics\nSELECT *\nFROM pg_stat_wal;\n\n-- Inspect current WAL position\nSELECT pg_current_wal_lsn();\n\n-- Inspect WAL directory size where permitted\nSELECT pg_size_pretty(pg_wal_lsn_diff(\n    pg_current_wal_lsn(),\n    '0/0'::pg_lsn\n)::bigint) AS wal_position_bytes;"
  },
  {
    "type": "concept",
    "title": "9. WAL Archiving and Replication Slots",
    "body": "WAL archiving copies completed WAL segments to a separate archive location so they can be used for recovery. On self-managed PostgreSQL, archive_mode and archive_command control this behavior. Archive destinations must be durable, monitored and protected. Replication slots retain WAL required by connected or temporarily disconnected consumers. A stalled replication slot can retain large amounts of WAL and exhaust disk space. Monitor slot activity and retained WAL, and remove obsolete slots only after confirming that no required consumer depends on them."
  },
  {
    "type": "command",
    "title": "10. Inspect Replication Slots and WAL Retention",
    "body": "The following read-only queries help inspect replication slots and their retained WAL. Column availability varies by PostgreSQL version. Do not drop slots merely because they appear inactive; first identify their consumers and recovery requirements.",
    "code": "SELECT slot_name,\n       slot_type,\n       active,\n       restart_lsn,\n       confirmed_flush_lsn\nFROM pg_replication_slots\nORDER BY slot_name;\n\n-- Estimate retained WAL for each slot where supported\nSELECT slot_name,\n       active,\n       pg_size_pretty(\n         pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)::bigint\n       ) AS retained_wal\nFROM pg_replication_slots\nWHERE restart_lsn IS NOT NULL;"
  },
  {
    "type": "troubleshooting",
    "title": "11. Production Scenario: WAL Storage Exhaustion",
    "body": "Scenario: PostgreSQL disk usage increases rapidly and the pg_wal directory grows. Investigate archive failures, inactive replication slots, disconnected standby servers, long-running transactions and workload-related WAL generation. Check PostgreSQL logs, archive status and replication slot consumers. A failed archive command can prevent WAL recycling. An inactive slot can retain WAL indefinitely. Do not manually delete files from pg_wal. Restore archiving or consumer health through an approved process, assess available disk capacity and verify that required recovery data remains protected.",
    "checklist": [
      "Check filesystem and PostgreSQL data-directory capacity.",
      "Inspect PostgreSQL logs for archive failures.",
      "Review pg_stat_archiver where available.",
      "Inspect pg_replication_slots and retained WAL.",
      "Identify disconnected or delayed replication consumers.",
      "Review workload and long-running transactions.",
      "Never manually delete files from pg_wal.",
      "Confirm WAL archiving and replication health after remediation."
    ]
  },
  {
    "type": "exercise",
    "title": "12. Practical DBA Exercise",
    "body": "In a non-production self-managed PostgreSQL environment, inspect the data directory, WAL configuration and replication slots. Create a pg_basebackup using a replication account and a separate backup destination. Record backup duration and size. Verify the resulting backup using the supported PostgreSQL tools and document the WAL collection method. Explain how an inactive replication slot can increase disk usage. Do not run filesystem-copy or WAL deletion experiments against production."
  },
  {
    "type": "interview",
    "title": "13. PostgreSQL Physical Backup Interview Questions",
    "questions": [
      "What is the difference between physical and logical backups?",
      "What does pg_basebackup do?",
      "Why does pg_basebackup require a replication connection?",
      "What is the purpose of WAL?",
      "What is the difference between a checkpoint and a WAL segment?",
      "What does archive_mode control?",
      "What is archive_command?",
      "How can replication slots cause disk exhaustion?",
      "How would you investigate rapidly growing pg_wal storage?",
      "Why should a live data directory not be copied with ordinary file-copy commands?",
      "What is the purpose of -Xs in pg_basebackup?",
      "Can a physical backup be restored across arbitrary PostgreSQL major versions?"
    ]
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
WHERE l.slug = 'postgresql-physical-backups-pg-basebackup-wal-management';

-- DBAverse
-- Part 3E - Chunk 3
-- PostgreSQL PITR, WAL Archiving and Recovery Testing

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Point-in-Time Recovery, WAL Archiving and Recovery Testing' AS title,
        'postgresql-pitr-wal-archiving-recovery-testing' AS slug,
        'Master PostgreSQL point-in-time recovery, continuous WAL archiving, recovery targets, restore workflows, RPO, RTO and production disaster recovery testing.' AS summary,
        65 AS estimated_minutes,
        'advanced' AS difficulty,
        30 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. What is Point-in-Time Recovery?",
    "body": "Point-in-Time Recovery (PITR) restores a PostgreSQL cluster to a chosen point in its transaction history. It combines a physical base backup with the sequence of WAL records generated after that backup. PostgreSQL restores the base backup and replays WAL until the configured recovery target is reached. PITR is useful after accidental data deletion, incorrect application deployments, unwanted bulk updates and database corruption scenarios when the necessary backup and WAL history is available."
  },
  {
    "type": "concept",
    "title": "2. Understand RPO and RTO",
    "body": "Recovery Point Objective (RPO) describes the maximum acceptable amount of data loss measured in time. Recovery Time Objective (RTO) describes the maximum acceptable time to restore service. For example, an RPO of five minutes means the business aims to lose no more than five minutes of data. An RTO of one hour means the service should be restored within one hour. Backup frequency, WAL archiving latency, restore speed, infrastructure capacity and testing all affect these objectives."
  },
  {
    "type": "concept",
    "title": "3. PITR Architecture and Prerequisites",
    "body": "PITR requires a valid physical base backup and every required WAL segment from the backup's consistency point through the intended recovery target. WAL archives must be stored reliably outside the primary failure domain. The backup and WAL must belong to the correct PostgreSQL cluster and timeline. Retention must cover the required recovery window. If even one required WAL segment is missing or corrupted, recovery may not reach the desired target."
  },
  {
    "type": "concept",
    "title": "4. Continuous WAL Archiving",
    "body": "On self-managed PostgreSQL, continuous archiving is configured using archive_mode and archive_command or a supported archive module. PostgreSQL invokes the archive mechanism for completed WAL segments. The destination should be durable, monitored and protected from accidental deletion. The archive process must safely handle retries and existing files. Monitor archive failures and storage growth. A successful archive configuration is not enough; test that archived WAL files can actually be retrieved."
  },
  {
    "type": "command",
    "title": "5. Inspect Archiving Health",
    "body": "The pg_stat_archiver statistics view reports archive activity on supported PostgreSQL versions. Use it to investigate successful archive operations and failures. The statistics are useful for monitoring but do not prove that every historical WAL segment needed for recovery is available.",
    "code": "SELECT archived_count,\n       last_archived_wal,\n       last_archived_time,\n       failed_count,\n       last_failed_wal,\n       last_failed_time,\n       stats_reset\nFROM pg_stat_archiver;"
  },
  {
    "type": "concept",
    "title": "6. Recovery Configuration and Timeline",
    "body": "PITR is performed on a restored physical backup in a recovery environment. The recovery configuration identifies where WAL can be retrieved and which target should stop recovery. Modern PostgreSQL uses recovery.signal to request recovery from an available backup and supports settings such as restore_command and recovery_target_time in its configuration. Timeline history is important when a cluster has undergone recovery or promotion. Follow the documentation for the exact PostgreSQL major version being restored."
  },
  {
    "type": "command",
    "title": "7. Configure a Time-Based Recovery Target",
    "body": "This is an educational configuration example for a self-managed PostgreSQL recovery server. It is not a command to execute in Supabase SQL Editor. Restore the base backup into an isolated recovery directory, configure a valid WAL retrieval command, create recovery.signal in the restored data directory, and start PostgreSQL using a reviewed configuration. The target timestamp must include the correct timezone and must be chosen carefully.",
    "code": "restore_command = 'cp /archive/%f %p'\nrecovery_target_time = '2026-12-29 10:30:00+05:30'\nrecovery_target_action = 'pause'",
    "notes": [
      "The archive path is an example; configure the actual secure archive location.",
      "The restore command must retrieve the requested WAL file reliably.",
      "The recovery target must be later than the base backup consistency point.",
      "recovery.signal is created in the restored data directory before starting recovery.",
      "Validate the syntax and behavior against the PostgreSQL major version in use."
    ]
  },
  {
    "type": "concept",
    "title": "8. Recovery Targets and Stop Behavior",
    "body": "PostgreSQL supports recovery targets based on time, transaction ID, named restore point and WAL location, subject to version support. recovery_target_inclusive controls whether the specified target is included. recovery_target_action controls whether the server pauses, promotes or shuts down after reaching the target. A paused recovery allows validation before the recovered cluster is opened for normal writes. Carefully distinguish the target time from the actual time at which an incident occurred."
  },
  {
    "type": "troubleshooting",
    "title": "9. Production Scenario: Accidental Data Deletion",
    "body": "Scenario: An application accidentally deletes important customer records. Immediately coordinate incident response and prevent additional damage through the approved process. Identify the approximate transaction time and the required recovery point. Preserve the current database state and relevant logs. Select a valid base backup and confirm the required WAL archive range exists. Restore to an isolated recovery environment and configure PITR to a point just before the damaging transaction. Validate the recovered records and application consistency. Recover the required data using a controlled export/import or follow an approved full recovery plan. Do not blindly replace the live production cluster without business and technical approval.",
    "checklist": [
      "Record the incident time and affected objects.",
      "Preserve logs and available database evidence.",
      "Identify the latest valid base backup.",
      "Verify continuous required WAL availability.",
      "Restore into an isolated recovery environment.",
      "Configure a recovery target before the damaging transaction.",
      "Validate records, constraints, sequences and application behavior.",
      "Agree on the safest data extraction or full recovery approach.",
      "Document the incident and improve recovery procedures."
    ]
  },
  {
    "type": "concept",
    "title": "10. Recovery Validation and Disaster Recovery Testing",
    "body": "A successful startup after recovery does not prove that the business application is fully recovered. Validate database consistency, required tables, indexes, sequences, extensions, ownership, permissions and application-level transactions. Confirm that the recovered cluster reached the intended target and that no unexpected writes occurred. Record actual recovery time and data-loss window. Test the entire process regularly, including backup retrieval, WAL retrieval, infrastructure provisioning, DNS or application cutover and stakeholder communication."
  },
  {
    "type": "exercise",
    "title": "11. Practical DBA Exercise",
    "body": "In a dedicated non-production PostgreSQL environment, create a physical base backup and configure WAL archiving to a separate location. Generate a small amount of test data, record a timestamp, then perform a controlled test change that should not be retained. Restore the base backup to an isolated recovery environment and replay WAL to a point before the test change. Verify that the expected earlier state is present. Measure backup duration, WAL retrieval time and total recovery duration. Never perform this exercise against production data."
  },
  {
    "type": "interview",
    "title": "12. Advanced PostgreSQL PITR Interview Questions",
    "questions": [
      "What is Point-in-Time Recovery?",
      "What are the prerequisites for PostgreSQL PITR?",
      "What is the difference between RPO and RTO?",
      "Why is continuous WAL archiving required for PITR?",
      "What happens if a required WAL segment is missing?",
      "What is the purpose of recovery.signal?",
      "What does restore_command do?",
      "What is recovery_target_time?",
      "What is the purpose of recovery_target_action?",
      "What is the difference between pause and promote after recovery?",
      "Why are PostgreSQL timelines important?",
      "How would you recover from an accidental DELETE?",
      "How do you prove that a backup and WAL archive are recoverable?",
      "Why should recovery be tested in an isolated environment?"
    ]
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
WHERE l.slug = 'postgresql-pitr-wal-archiving-recovery-testing';

