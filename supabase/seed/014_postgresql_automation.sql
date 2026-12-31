-- Part 3J - Chunk 1
-- PostgreSQL DBA Automation Fundamentals and Safe Scripting

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Automation and DBA Scripting'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL DBA Automation Fundamentals and Safe Scripting'::text AS title,
        'postgresql-dba-automation-fundamentals-safe-scripting'::text AS slug,
        'Learn PostgreSQL DBA automation principles, safe scripting, idempotency, error handling, scheduling, monitoring and repeatable operational workflows.'::text AS summary,
        55::integer AS estimated_minutes,
        'beginner'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Why Database Administrators Automate',
                'body', 'Database administrators perform repetitive activities such as health checks, backup verification, monitoring, maintenance, reporting and capacity analysis. Automation reduces manual effort, improves consistency, reduces human error and creates repeatable operational processes. Automation must include validation and safeguards rather than blindly executing commands.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Identifying Automation Opportunities',
                'body', 'Good automation candidates are repetitive, predictable and measurable tasks. Examples include checking database availability, collecting database sizes, detecting inactive sessions, monitoring replication, validating backup completion and generating daily reports. Activities involving irreversible changes or uncertain production conditions require additional controls and human approval.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '3. Automation Architecture',
                'body', 'A database automation workflow normally contains a scheduler, execution environment, authentication mechanism, script or orchestration logic, logging system, alerting mechanism and target database. Keep these responsibilities separate so that execution, monitoring and troubleshooting remain manageable.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '4. Understanding psql Automation',
                'body', 'psql is PostgreSQL command-line client software that supports interactive and non-interactive SQL execution. It can execute SQL files, pass variables, control error behavior and format output. It is commonly used in DBA scripts, scheduled jobs and deployment automation.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '5. Executing SQL Files with psql',
                'body', 'The following examples illustrate non-interactive execution. Replace connection details with approved environment variables or a secure connection configuration.',
                'commands', jsonb_build_array(
                    'psql -X -v ON_ERROR_STOP=1 -d application_db -f daily_health_check.sql',
                    'psql -X -v ON_ERROR_STOP=1 -h db.example.internal -U monitoring_user -d application_db -c "SELECT now(), version();" ',
                    'psql --version'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '6. Why Idempotency Matters',
                'body', 'An idempotent automation operation can be executed repeatedly without causing unintended additional changes. For example, creating a monitoring configuration only when it does not already exist is safer than blindly creating duplicates. Design scripts to check the current state before changing it.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '7. Building Repeatable SQL Checks',
                'body', 'Read-only SQL checks are useful starting points for automation. They can be executed repeatedly and their results can be compared over time.',
                'commands', jsonb_build_array(
                    'SELECT now() AS check_time, current_database() AS database_name;',
                    'SELECT datname, numbackends FROM pg_stat_database ORDER BY numbackends DESC;',
                    'SELECT schemaname, relname, n_live_tup FROM pg_stat_user_tables ORDER BY n_live_tup DESC LIMIT 20;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '8. Safe Automation and Least Privilege',
                'body', 'Automation accounts should have only the privileges required for their tasks. A monitoring account should not automatically receive superuser privileges. Separate read-only monitoring, maintenance and deployment identities. Store credentials outside source code and rotate them according to organizational security policy.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '9. Secure Credential Management',
                'body', 'Never hardcode database passwords in SQL scripts, shell scripts or Git repositories. Use approved secret managers, protected environment variables, restricted service accounts or secure PostgreSQL password file mechanisms. Ensure that logs do not expose credentials or connection strings containing secrets.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '10. Shell Script Error Handling',
                'body', 'A shell automation script should stop or handle errors deliberately. The following is a simplified Bash example for running a read-only database health check.',
                'commands', jsonb_build_array(
                    '#!/usr/bin/env bash',
                    'set -Eeuo pipefail',
                    'if ! command -v psql >/dev/null 2>&1; then echo "psql is not installed"; exit 1; fi',
                    'psql -X -v ON_ERROR_STOP=1 -d application_db -f daily_health_check.sql',
                    'echo "Health check completed successfully"'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '11. Logging and Execution Evidence',
                'body', 'Automation should record execution start time, finish time, task name, database identity, execution status and relevant output. Logs should be searchable and protected from unauthorized access. Avoid recording sensitive application data or credentials. Use centralized logging when available.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '12. Scheduling DBA Jobs',
                'body', 'Common scheduling options include cron, systemd timers, enterprise schedulers and cloud-native orchestration services. Choose a scheduler based on retry behavior, dependency handling, audit requirements and operational ownership. Avoid scheduling resource-intensive jobs at the same time as backups or peak application traffic.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '13. Example Cron Scheduling',
                'body', 'A cron entry can execute a health-check script every day. Confirm the correct executable paths, environment variables, operating system user and logging destination before deploying a scheduled job.',
                'commands', jsonb_build_array(
                    '15 6 * * * /opt/dbadmin/scripts/daily_health_check.sh',
                    'crontab -l',
                    'systemctl list-timers --all'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '14. Timeouts and Resource Protection',
                'body', 'Automation must avoid running indefinitely or consuming excessive database resources. Set appropriate statement_timeout and lock_timeout values for suitable SQL tasks. Apply execution limits, concurrency controls and scheduling policies. Do not assume that a script terminating automatically means its database operation was safely rolled back.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '15. SQL Execution Timeouts',
                'body', 'Use session-level settings for controlled automation sessions. Select timeout values based on the task and production workload.',
                'commands', jsonb_build_array(
                    'SET statement_timeout = ''60s'';',
                    'SET lock_timeout = ''5s'';',
                    'SHOW statement_timeout;',
                    'SHOW lock_timeout;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '16. Retry and Failure Handling',
                'body', 'Retries are useful for temporary failures such as network interruptions, but repeated retries can worsen an outage. Use bounded retry counts, delays, error classification and escalation. Do not automatically retry non-idempotent or partially completed operations without understanding their current state.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '17. Automation Monitoring and Alerting',
                'body', 'Monitor whether jobs started, completed, failed or exceeded their expected duration. Alert on repeated failures, missed schedules, abnormal execution time and unexpected output. A successful scheduler invocation is not sufficient proof that the database operation completed correctly.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Practical DBA Automation Exercise',
                'body', 'Create a read-only SQL health-check file containing database identity, server version, active connections and database sizes. Execute it using psql in a test environment. Capture its output, deliberately test an invalid SQL statement and observe how ON_ERROR_STOP changes the execution result.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '19. DBA Automation Interview Questions',
                'body', 'Explain the difference between interactive and non-interactive psql execution. Describe idempotency, secure credential management, least privilege, logging, retries, scheduling and execution timeouts. Explain how you would design an automation job that checks production database health without introducing unnecessary database load.'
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
        COALESCE(
            (
                SELECT MAX(existing.sort_order) + 1
                FROM public.lessons existing
                WHERE existing.module_id = tm.module_id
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
    )
    RETURNING id, slug
)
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
WHERE l.slug = 'postgresql-dba-automation-fundamentals-safe-scripting';

-- Part 3J - Chunk 2
-- PostgreSQL psql Scripting, Variables and Advanced Execution

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Automation and DBA Scripting'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL psql Scripting, Variables and Advanced Execution'::text AS title,
        'postgresql-psql-scripting-variables-advanced-execution'::text AS slug,
        'Master psql scripting, variables, conditional execution, reusable SQL files, output formatting, error handling and advanced PostgreSQL DBA automation patterns.'::text AS summary,
        60::integer AS estimated_minutes,
        'intermediate'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Understanding the psql Client',
                'body', 'psql is the interactive terminal client for PostgreSQL. It supports SQL statements and special backslash commands. It can connect to databases, execute scripts, format query output, manage variables and control script execution. psql commands are interpreted by the client and are not SQL statements executed by the database server.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. SQL Statements Versus psql Meta-Commands',
                'body', 'SQL statements such as SELECT, INSERT and ALTER are sent to PostgreSQL. psql meta-commands such as \\conninfo, \\dt, \\du and \\timing are handled by the client. Understanding the difference helps troubleshoot scripts that work interactively but fail when executed through another application or database driver.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '3. Essential psql Commands',
                'body', 'These commands are useful when investigating databases and executing operational scripts.',
                'commands', jsonb_build_array(
                    '\\conninfo',
                    '\\l',
                    '\\c application_db',
                    '\\dt',
                    '\\dn',
                    '\\du',
                    '\\timing',
                    '\\q'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '4. Executing SQL Files',
                'body', 'The psql -f option executes SQL statements from a file. The -X option prevents loading user-specific startup configuration. ON_ERROR_STOP makes psql stop script execution when an SQL error occurs. These options are useful for repeatable deployments and scheduled administrative jobs.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '5. Executing Scripts with Error Protection',
                'body', 'Use explicit error handling when running automated SQL files.',
                'commands', jsonb_build_array(
                    'psql -X -v ON_ERROR_STOP=1 -d application_db -f maintenance.sql',
                    'psql -X -v ON_ERROR_STOP=1 -h db.example.internal -U dba_user -d application_db -f health_check.sql',
                    'psql -X -v ON_ERROR_STOP=1 -d application_db -c "SELECT now();"'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '6. Defining psql Variables',
                'body', 'psql supports client-side variables that can be defined with the -v option or the \\set meta-command. Variables are useful for reusable scripts where database names, schema names or thresholds differ between environments. Use appropriate quoting and validation when incorporating variables into SQL.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '7. Passing Variables from the Command Line',
                'body', 'The following example passes a database-related label into a psql script. The variable is referenced using psql substitution syntax.',
                'commands', jsonb_build_array(
                    'psql -X -v ON_ERROR_STOP=1 -v environment=production -d application_db -f report.sql',
                    '\\set environment ''development''',
                    'SELECT :''environment'' AS environment_name;'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '8. Safe Variable Substitution',
                'body', 'Use :variable for SQL value substitution only when the value is appropriate as SQL syntax. Use :variable for identifiers only with strict validation and the appropriate quoting rules. Use :''variable'' for SQL string literals and :"variable" for SQL identifiers. Avoid directly inserting untrusted input into SQL commands.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '9. Conditional Execution with psql',
                'body', 'psql provides conditional commands such as \\if, \\elif, \\else and \\endif. They allow scripts to select different execution paths based on variable values.',
                'commands', jsonb_build_array(
                    '\\set environment ''production''',
                    '\\if :{?environment}',
                    'SELECT current_database(), current_user;',
                    '\\else',
                    '\\echo Environment variable not defined',
                    '\\endif'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '10. Reusable SQL Script Design',
                'body', 'Separate scripts by operational responsibility. Examples include connection checks, backup verification, capacity reports, role audits and maintenance validation. Keep common logic reusable, document required privileges and make environment-specific values configurable.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '11. Including Other SQL Files',
                'body', 'The psql \\i command executes a SQL file. The \\ir command resolves relative paths relative to the currently executing script. This can help organize larger automation workflows into smaller reusable files.',
                'commands', jsonb_build_array(
                    '\\i /opt/dbadmin/sql/connection_check.sql',
                    '\\ir ./capacity_report.sql',
                    '\\echo Included SQL scripts completed'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '12. Capturing Query Results',
                'body', 'psql can write query output to files and format results for reporting. Output files should be stored in protected locations and should not expose sensitive information. File permissions, retention and ownership must be considered.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '13. Output Formatting and Export',
                'body', 'These examples demonstrate CSV output and formatted query results.',
                'commands', jsonb_build_array(
                    '\\pset format aligned',
                    '\\pset border 2',
                    '\\timing on',
                    '\\copy (SELECT datname, numbackends FROM pg_stat_database ORDER BY datname) TO ''database_connections.csv'' WITH (FORMAT csv, HEADER true)',
                    '\\o database_report.txt',
                    'SELECT datname, pg_size_pretty(pg_database_size(datname)) FROM pg_database;',
                    '\\o'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '14. Handling Errors and Exit Codes',
                'body', 'Automated scripts should distinguish successful execution from failure. ON_ERROR_STOP causes psql to stop on SQL errors and return a nonzero exit status. Shell scripts and schedulers should inspect exit status and report failures. Do not rely only on printed messages.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '15. Capturing Execution Status in Bash',
                'body', 'A shell script can inspect the exit status of psql and take an appropriate action.',
                'commands', jsonb_build_array(
                    'psql -X -v ON_ERROR_STOP=1 -d application_db -f health_check.sql',
                    'status=$?',
                    'if [ "$status" -eq 0 ]; then echo "Database check succeeded"; else echo "Database check failed"; exit "$status"; fi'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '16. Transactions in Automated SQL Scripts',
                'body', 'Related database changes can be grouped in a transaction using BEGIN, COMMIT and ROLLBACK. A transaction helps ensure atomicity for supported operations. Some PostgreSQL commands cannot run inside a transaction block, so scripts must account for command-specific restrictions.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '17. Transaction-Safe Automation Example',
                'body', 'This example demonstrates a controlled transaction using a temporary table in a test session.',
                'commands', jsonb_build_array(
                    'BEGIN;',
                    'CREATE TEMP TABLE automation_test (id integer, description text);',
                    'INSERT INTO automation_test VALUES (1, ''Automation validation'');',
                    'SELECT * FROM automation_test;',
                    'COMMIT;'
                )
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '18. Troubleshooting psql Script Failures',
                'body', 'Common failures include missing files, incorrect connection details, permission errors, malformed SQL, undefined variables and incompatible psql versions. Reproduce failures using the same operating system account and environment as the scheduler. Review standard error output, exit status and PostgreSQL logs.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '19. Practical Reusable DBA Script',
                'body', 'Build a read-only SQL script that reports the database name, PostgreSQL version, connection count and database sizes. Pass an environment label through psql -v, export the report to CSV and verify the script exit status. Run it against a non-production environment first.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '20. Advanced psql Interview Questions',
                'body', 'Explain the difference between SQL and psql meta-commands, how psql variables work, the purpose of ON_ERROR_STOP, how to include other scripts, how to export results, how to capture exit status and how to design reusable scripts safely. Discuss why transaction restrictions matter when automating maintenance operations.'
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
        COALESCE(
            (
                SELECT MAX(existing.sort_order) + 1
                FROM public.lessons existing
                WHERE existing.module_id = tm.module_id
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
    )
    RETURNING id, slug
)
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
WHERE l.slug = 'postgresql-psql-scripting-variables-advanced-execution';

-- Part 3J - Chunk 3
-- PostgreSQL Shell Scripting and Linux DBA Automation

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Automation and DBA Scripting'
    LIMIT 1
),
lesson_data AS (
    SELECT
        'PostgreSQL Shell Scripting and Linux DBA Automation'::text AS title,
        'postgresql-shell-scripting-linux-dba-automation'::text AS slug,
        'Learn to build reliable PostgreSQL DBA shell scripts using Bash, psql, operating system commands, logging, process monitoring, scheduling and safe error handling.'::text AS summary,
        65::integer AS estimated_minutes,
        'intermediate'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. Introduction to Shell Scripting for PostgreSQL DBAs',
                'body', 'Shell scripting allows DBAs to combine PostgreSQL commands with operating system operations. Common uses include database health checks, backup verification, log collection, filesystem monitoring, scheduled reports and operational maintenance. Bash scripts should be predictable, documented and tested before production deployment.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Understanding the Linux Execution Environment',
                'body', 'A scheduled script runs under a particular operating system account with a specific environment, permissions, PATH and working directory. Interactive terminal behavior may differ from cron or systemd execution. Use explicit executable paths, controlled environment variables and appropriate file permissions.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '3. Essential Linux Commands for DBAs',
                'body', 'These commands help investigate database processes, storage, memory and system load.',
                'commands', jsonb_build_array(
                    'hostname',
                    'uptime',
                    'df -h',
                    'free -h',
                    'ps -ef | grep postgres',
                    'top',
                    'vmstat 1 5',
                    'iostat -xz 1 5'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '4. Creating a Structured Bash Script',
                'body', 'A reliable Bash script should have a shebang, strict error handling, clearly named variables, prerequisite checks, execution logic and an explicit exit status. Use functions to separate database connectivity, validation, reporting and cleanup responsibilities.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '5. Basic PostgreSQL Connection Script',
                'body', 'This example verifies that PostgreSQL accepts a connection and responds to a simple query.',
                'commands', jsonb_build_array(
                    '#!/usr/bin/env bash',
                    'set -Eeuo pipefail',
                    'DB_NAME="application_db"',
                    'if ! command -v psql >/dev/null 2>&1; then echo "psql not found"; exit 1; fi',
                    'psql -X -v ON_ERROR_STOP=1 -d "$DB_NAME" -c "SELECT now(), current_database(), version();"'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '6. Using Shell Variables and Functions',
                'body', 'Variables help avoid repeating database names, connection options and output locations. Functions make scripts easier to maintain and test. Validate externally supplied values before using them. Avoid passing untrusted values directly into SQL or shell commands.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '7. Reusable Database Health Check Function',
                'body', 'A Bash function can centralize connection checks and return a meaningful execution status.',
                'commands', jsonb_build_array(
                    'check_database() {',
                    '  local db_name="$1"',
                    '  psql -X -v ON_ERROR_STOP=1 -d "$db_name" -Atc "SELECT 1;"',
                    '}',
                    'check_database "application_db"'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '8. PostgreSQL Process Monitoring',
                'body', 'Linux process monitoring can show whether PostgreSQL processes are running and consuming expected resources. However, process presence alone does not prove that the database is accepting connections. Combine operating system checks with SQL connectivity tests and PostgreSQL logs.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '9. Monitoring PostgreSQL Processes',
                'body', 'These commands help inspect the PostgreSQL process hierarchy and service state. Service names vary by operating system and installation.',
                'commands', jsonb_build_array(
                    'ps -ef | grep "[p]ostgres"',
                    'systemctl status postgresql',
                    'pgrep -a postgres',
                    'pg_isready'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '10. Filesystem and Storage Monitoring',
                'body', 'Database storage monitoring must consider the PostgreSQL data directory, WAL location, tablespaces, backup destinations and temporary storage. Filesystem capacity can become critical even when database-level size reports appear normal. Monitor free space, inode availability and storage growth.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '11. Automating Filesystem Checks',
                'body', 'Use operating system commands to inspect storage capacity. Validate mount points and thresholds according to the environment.',
                'commands', jsonb_build_array(
                    'df -h',
                    'df -i',
                    'du -sh /var/lib/postgresql',
                    'findmnt',
                    'lsblk'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '12. Logging Shell Script Execution',
                'body', 'Every scheduled DBA script should produce useful execution logs. Include timestamps, task identifiers, execution status and meaningful errors. Restrict log access and retention because operational logs can contain database names, hostnames and infrastructure details.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '13. Timestamped Logging',
                'body', 'This example creates a timestamped message for operational logging.',
                'commands', jsonb_build_array(
                    'log_message() {',
                    '  printf "%s | %s\\n" "$(date -Is)" "$1"',
                    '}',
                    'log_message "Starting PostgreSQL health check"',
                    'log_message "Health check completed"'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '14. Shell Exit Codes and Failure Handling',
                'body', 'Shell scripts use exit codes to indicate success or failure. A zero exit code generally indicates success. Nonzero values indicate failure or a specific condition. Scheduled systems should capture exit codes and distinguish connectivity failures, SQL failures, missing dependencies and unexpected execution errors.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '15. Safe Error Handling',
                'body', 'Use conditional execution to capture failures and preserve useful diagnostic information.',
                'commands', jsonb_build_array(
                    'if psql -X -v ON_ERROR_STOP=1 -d application_db -c "SELECT 1;" >/dev/null; then',
                    '  echo "Database connection successful"',
                    'else',
                    '  echo "Database connection failed"',
                    '  exit 1',
                    'fi'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '16. Scheduling with Cron',
                'body', 'Cron is a common Linux scheduler for recurring database administration tasks. Scheduled scripts should use explicit paths, predictable environments, protected logs and appropriate timeouts. Avoid overlapping executions of jobs that are not designed to run concurrently.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '17. Preventing Overlapping Jobs',
                'body', 'The flock utility can help prevent simultaneous executions of a script on a supported Linux environment. Validate the lock-file path and operating system behavior.',
                'commands', jsonb_build_array(
                    'flock -n /tmp/postgresql_health_check.lock /opt/dbadmin/scripts/health_check.sh',
                    'crontab -l',
                    'systemctl list-timers --all'
                )
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '18. Secure Authentication for Shell Automation',
                'body', 'Do not embed database passwords in scripts or command-line arguments. Prefer approved secret management, restricted service accounts, protected environment configuration or a correctly secured PostgreSQL password file. Ensure script files and logs are readable only by authorized users.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '19. Troubleshooting Cron and Shell Script Failures',
                'body', 'Common failures include missing PATH entries, incorrect permissions, unavailable mounts, authentication failures, unexpected working directories and differences between interactive and scheduled environments. Reproduce the job under the same operating system account, inspect scheduler logs and verify the actual executable paths.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '20. Practical PostgreSQL Health Check Script',
                'body', 'Build a Bash script that verifies psql availability, tests a database connection, collects PostgreSQL version and active connection count, checks filesystem capacity and writes timestamped output. Execute it in a test environment. Test both successful execution and a controlled connection failure.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '21. Linux DBA Automation Interview Questions',
                'body', 'Explain how Bash scripts interact with PostgreSQL, why strict error handling matters, how to prevent overlapping jobs, how cron differs from interactive execution, how to monitor filesystem capacity and how to secure database credentials. Describe how you would investigate a scheduled job that succeeds manually but fails under cron.'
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
        COALESCE(
            (
                SELECT MAX(existing.sort_order) + 1
                FROM public.lessons existing
                WHERE existing.module_id = tm.module_id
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
    )
    RETURNING id, slug
)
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
WHERE l.slug = 'postgresql-shell-scripting-linux-dba-automation';


-- DBAverse
-- Part 3J: PostgreSQL Automation and DBA Scripting
-- Chunk 4: PostgreSQL Backup Automation, Scheduling and Verification

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Automation and DBA Scripting'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Backup automation objectives',
            'body', 'Backup automation makes database recovery predictable and repeatable. A production backup process should define backup scope, backup type, schedule, retention, storage destination, encryption, monitoring and restore validation. Automation must never be considered successful merely because a backup command returned exit code zero.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Logical and physical backup strategies',
            'body', 'Logical backups use pg_dump and pg_dumpall to export database objects and data. Physical backups use tools such as pg_basebackup to copy a PostgreSQL cluster. Logical backups support selective object recovery and portability. Physical backups are commonly used for full-cluster recovery and replication-based recovery designs.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Automated logical database backup',
            'body', 'Example command for a custom-format database backup:',
            'commands', jsonb_build_array(
                'pg_dump -h localhost -p 5432 -U backup_user -d application_db -F c -f application_db.dump',
                'pg_restore -l application_db.dump'
            ),
            'explanation', 'The custom format supports selective restoration and compression. The second command lists the archive contents and provides an initial archive readability check. It does not prove that a complete restore will succeed.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Automating all-database logical backups',
            'body', 'Use pg_dumpall when a logical export of the complete PostgreSQL cluster, including global objects, is required.',
            'commands', jsonb_build_array(
                'pg_dumpall -h localhost -p 5432 -U backup_user -f cluster_backup.sql',
                'pg_dumpall --globals-only -h localhost -p 5432 -U backup_user -f globals_backup.sql'
            ),
            'explanation', 'A full pg_dumpall export includes databases and global objects. A globals-only export captures roles and tablespaces. Protect these files because they may contain security-sensitive configuration and role information.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Physical backup automation with pg_basebackup',
            'body', 'pg_basebackup creates a physical backup of a running PostgreSQL cluster. It requires appropriate replication privileges and connectivity. The backup design must account for WAL collection, replication slot behavior, storage capacity and compatibility with the PostgreSQL version.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '6. Example pg_basebackup command',
            'body', 'Example physical backup command using a dedicated backup account:',
            'commands', jsonb_build_array(
                'pg_basebackup -h primary-host -p 5432 -U replication_user -D /backup/postgresql/base_$(date +%Y%m%d_%H%M%S) -Fp -Xs -P'
            ),
            'explanation', 'This Linux example uses a timestamped destination, plain format, streamed WAL and progress reporting. Confirm the destination path, permissions, available disk space and PostgreSQL version-specific options before using it.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. Secure backup authentication',
            'body', 'Avoid embedding database passwords in scripts, command-line arguments or source control. Use a protected .pgpass file, an approved secret manager or another supported credential mechanism. On Unix-like systems, .pgpass should be owned by the appropriate account and normally have permissions 0600.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Using a protected PostgreSQL password file',
            'body', 'Example .pgpass entry:',
            'commands', jsonb_build_array(
                'localhost:5432:application_db:backup_user:REPLACE_WITH_SECRET',
                'chmod 600 ~/.pgpass'
            ),
            'explanation', 'Replace the placeholder securely. The file format is hostname:port:database:username:password. Special characters such as colons and backslashes require escaping. Do not commit the file to GitHub.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Designing a backup directory structure',
            'body', 'Organize backups by environment, database, backup type and date. Separate production backups from development backups. Keep backup metadata such as start time, completion time, database name, PostgreSQL version, backup size, checksum and command exit status.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Creating a backup directory safely',
            'body', 'Example Linux directory preparation:',
            'commands', jsonb_build_array(
                'install -d -m 0700 -o postgres -g postgres /backup/postgresql',
                'df -h /backup/postgresql',
                'du -sh /backup/postgresql'
            ),
            'explanation', 'Use an appropriate dedicated backup account and group for your environment. Verify ownership and available capacity. Do not change ownership of existing production directories without understanding their current access requirements.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Backup scheduling with cron',
            'body', 'Cron can schedule recurring backup scripts on Linux systems. A typical design runs daily logical backups and periodic physical backups according to the recovery strategy. Schedule jobs with an explicit environment, absolute executable paths, controlled permissions and a predictable timezone.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Example cron schedule',
            'body', 'Example entry for a daily backup script at 1:30 AM:',
            'commands', jsonb_build_array(
                '30 1 * * * /usr/local/bin/postgresql_backup.sh >> /var/log/postgresql_backup.log 2>&1'
            ),
            'explanation', 'This example assumes the script exists and is executable. Configure the cron entry under the intended operating-system account. Cron environments are limited, so define PATH and required variables inside the script.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. Backup script execution flow',
            'body', 'A reliable backup script should validate prerequisites, create a unique destination, record a start timestamp, execute the backup, capture the exit status, verify the output, record metadata and notify the monitoring system. Failed steps must result in a clearly reported failure rather than a false success.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '14. Handling backup command failures',
            'body', 'Common failures include authentication errors, network interruptions, insufficient disk space, missing permissions, incompatible client versions and unavailable database connections. Capture standard error and the command exit status. Do not continue to retention cleanup after a backup failure.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Backup retention policy',
            'body', 'Retention determines how long backups remain available. A policy may keep daily, weekly and monthly recovery points. Retention must align with business requirements, compliance obligations, available storage and recovery objectives. Confirm that older backups are no longer required before deleting them.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '16. Reviewing backup age and storage',
            'body', 'Example Linux commands for backup inventory:',
            'commands', jsonb_build_array(
                'find /backup/postgresql -maxdepth 2 -type f -printf "%TY-%Tm-%Td %TH:%TM %s %p\\n"',
                'du -sh /backup/postgresql',
                'df -h /backup/postgresql'
            ),
            'explanation', 'These commands help inspect backup timestamps and storage consumption. Directory-based physical backups require an inventory approach appropriate to their directory structure. Review results before implementing any automated deletion.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '17. Safe automated cleanup',
            'body', 'Never use an unreviewed recursive deletion command as a backup retention strategy. Cleanup should operate only within a validated backup directory, identify eligible backups using trusted metadata, protect the latest known-good recovery points and log every deletion. Test cleanup in a non-production environment first.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '18. Backup integrity and restore verification',
            'body', 'A successful backup process must include validation. For logical archives, inspect the archive listing and periodically restore into an isolated test database. For physical backups, validate the backup structure and perform recovery testing using an appropriate PostgreSQL environment. A backup that has never been restored is not proven recoverable.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '19. Restore test for a logical backup',
            'body', 'Example isolated restore test:',
            'commands', jsonb_build_array(
                'createdb -h localhost -p 5432 -U postgres backup_restore_test',
                'pg_restore -h localhost -p 5432 -U postgres -d backup_restore_test application_db.dump',
                'psql -h localhost -p 5432 -U postgres -d backup_restore_test -c "SELECT current_database();"'
            ),
            'explanation', 'Run only in an isolated test environment with sufficient privileges. The target database must not contain production data that could be overwritten. Validate important tables, row counts, extensions, permissions and application behavior after restoration.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '20. Backup monitoring and alerting',
            'body', 'Track backup success or failure, duration, backup size, storage utilization, last successful backup time and restore-test results. Alert when a backup is overdue, unexpectedly small, unusually large, incomplete or unable to pass validation. Monitoring should distinguish a missing backup from a failed backup.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '21. Hands-on backup automation design',
            'body', 'Design a daily backup process for a PostgreSQL application database. Define the backup type, authentication method, schedule, destination, naming convention, logging, retention policy, validation steps and failure alert. Explain how you would test a restore without affecting production. Document the recovery point and recovery time objectives.'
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
    'PostgreSQL Backup Automation, Scheduling and Verification',
    'postgresql-backup-automation-scheduling-verification',
    'Learn to automate PostgreSQL logical and physical backups, schedule backup jobs, manage retention, secure credentials, monitor failures and validate recovery through restore testing.',
    lc.content,
    65,
    'advanced',
    40,
    true
FROM target_module tm
CROSS JOIN lesson_content lc
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-backup-automation-scheduling-verification'
);

-- End of Chunk 4


-- DBAverse
-- Part 3J: PostgreSQL Automation and DBA Scripting
-- Chunk 5: PostgreSQL Monitoring Automation and Alerting Scripts

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Automation and DBA Scripting'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Monitoring automation objectives',
            'body', 'Monitoring automation continuously collects database health information, evaluates operational thresholds and reports abnormal conditions. A useful monitoring script should identify actionable problems without generating unnecessary database load or excessive alerts. Separate metric collection, threshold evaluation, notification and incident recording.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Monitoring architecture',
            'body', 'A monitoring workflow typically contains a collector, a PostgreSQL query layer, a threshold evaluator, an alert destination and an operational dashboard. The collector gathers metrics, the evaluator compares them with defined thresholds and the notification layer communicates actionable events. Keep credentials and notification endpoints outside source code.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Check database connectivity',
            'body', 'Use pg_isready to check whether PostgreSQL is accepting connections:',
            'commands', jsonb_build_array(
                'pg_isready -h localhost -p 5432 -d application_db -U monitoring_user',
                'echo $?'
            ),
            'explanation', 'pg_isready checks server connection status. Its exit code can be used by a monitoring script. A successful readiness check does not guarantee that every application query or database operation is healthy.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Automate connection monitoring',
            'body', 'Use pg_stat_activity to inspect current database sessions:',
            'commands', jsonb_build_array(
                'psql -X -h localhost -p 5432 -U monitoring_user -d application_db -c "SELECT datname, state, count(*) AS sessions FROM pg_stat_activity GROUP BY datname, state ORDER BY datname, state;"'
            ),
            'explanation', 'This query groups active sessions by database and state. Monitoring accounts need appropriate access to the information being collected. Consider the PostgreSQL version and the visibility rules for session details.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Connection utilization thresholds',
            'body', 'Compare the number of current connections with max_connections. A high connection count can indicate application connection leaks, insufficient pooling or unexpected workload growth. Do not rely on a universal percentage threshold; establish warning and critical limits based on workload behavior and reserved connection capacity.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '6. Connection utilization query',
            'body', 'Calculate current connection usage:',
            'commands', jsonb_build_array(
                'SELECT current_setting(''max_connections'')::int AS max_connections, count(*) AS current_connections, round(100.0 * count(*) / NULLIF(current_setting(''max_connections'')::int, 0), 2) AS utilization_percent FROM pg_stat_activity;'
            ),
            'explanation', 'Use this query as a monitoring metric. Consider reserved connections and the application connection-pooling configuration when interpreting the result.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Monitor long-running queries',
            'body', 'Identify queries that have been running longer than an operational threshold:',
            'commands', jsonb_build_array(
                'SELECT pid, usename, datname, application_name, state, now() - query_start AS duration, left(query, 200) AS query_text FROM pg_stat_activity WHERE state = ''active'' AND query_start IS NOT NULL AND now() - query_start > interval ''5 minutes'' ORDER BY query_start;'
            ),
            'explanation', 'The five-minute threshold is an example, not a universal production standard. Use workload-specific thresholds. Query visibility can depend on permissions and PostgreSQL configuration.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Detect blocked sessions',
            'body', 'Blocked sessions can increase application latency and cause transaction queues. Use pg_blocking_pids() to identify blocking process IDs. Alert on sustained blocking rather than every short-lived lock wait, and capture enough context to identify the blocking transaction.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Blocking session monitoring query',
            'body', 'Identify sessions waiting on other PostgreSQL processes:',
            'commands', jsonb_build_array(
                'SELECT a.pid AS waiting_pid, a.usename AS waiting_user, a.wait_event_type, a.wait_event, pg_blocking_pids(a.pid) AS blocking_pids, now() - a.query_start AS waiting_duration, left(a.query, 200) AS waiting_query FROM pg_stat_activity a WHERE cardinality(pg_blocking_pids(a.pid)) > 0 ORDER BY a.query_start;'
            ),
            'explanation', 'This query identifies blocked sessions and their blocking process IDs. Investigate transaction age and application impact before taking action. Do not automatically terminate sessions based only on a monitoring threshold.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. Monitor database and tablespace capacity',
            'body', 'Capacity monitoring should track database size, tablespace usage, filesystem free space and growth trends. Database-level size checks alone do not reveal filesystem pressure caused by WAL, temporary files, backups or other operating-system activity.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '11. Database size monitoring',
            'body', 'Collect database sizes:',
            'commands', jsonb_build_array(
                'SELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size FROM pg_database WHERE datallowconn ORDER BY pg_database_size(datname) DESC;'
            ),
            'explanation', 'This provides a database-level size inventory. Schedule collection at a reasonable frequency and retain historical measurements outside the database if growth trending is required.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Tablespace capacity monitoring',
            'body', 'Inspect tablespace sizes:',
            'commands', jsonb_build_array(
                'SELECT spcname, pg_size_pretty(pg_tablespace_size(oid)) AS tablespace_size FROM pg_tablespace ORDER BY pg_tablespace_size(oid) DESC;'
            ),
            'explanation', 'Tablespace size is not a substitute for operating-system filesystem monitoring. Include filesystem capacity and inode availability in the wider monitoring design.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. WAL and replication monitoring',
            'body', 'Monitor WAL generation, replication status, replication lag and replication slot retention. A stalled replication slot can retain WAL and consume substantial storage. Alert thresholds should account for normal workload variation, network conditions and recovery requirements.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '14. Replication status monitoring',
            'body', 'On the primary server, inspect connected standbys:',
            'commands', jsonb_build_array(
                'SELECT application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication;'
            ),
            'explanation', 'This query is intended for a primary server. Lag fields may be NULL when no recent activity is available. Interpret LSN positions and time-based lag together.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Monitor deadlocks and transaction conflicts',
            'body', 'PostgreSQL exposes database statistics such as deadlocks and transaction conflicts through statistics views. Monitor changes over time instead of relying only on cumulative totals. Correlate increases with application deployments, query changes and workload patterns.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '16. Database statistics monitoring',
            'body', 'Inspect selected database-level statistics:',
            'commands', jsonb_build_array(
                'SELECT datname, deadlocks, conflicts, temp_files, pg_size_pretty(temp_bytes) AS temporary_bytes, stats_reset FROM pg_stat_database WHERE datname IS NOT NULL ORDER BY deadlocks DESC;'
            ),
            'explanation', 'These counters are cumulative since the statistics reset. Monitoring should calculate deltas between collection intervals. A counter reset must be handled so it is not interpreted as negative activity.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '17. Threshold design and alert severity',
            'body', 'Use warning and critical thresholds based on historical baselines and business impact. For example, connection saturation may have a warning threshold before the critical threshold. Define an alert owner, response expectation, escalation path and runbook for each critical metric.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '18. Avoid alert fatigue with deduplication',
            'body', 'Repeated alerts for the same unresolved condition can overwhelm DBAs. Use alert deduplication, cooldown periods, recovery notifications and maintenance windows. Keep the original incident visible while suppressing repetitive notifications. Do not suppress unrelated critical events.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '19. Monitoring script failures',
            'body', 'If a monitoring script stops reporting, check the scheduler, process exit status, PostgreSQL connectivity, credential expiration, query permissions, network availability and output destination. Distinguish database health failures from monitoring-system failures. A monitoring failure should itself generate an operational signal.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '20. Hands-on monitoring automation design',
            'body', 'Build a monitoring plan for a PostgreSQL production database. Include connectivity, connection utilization, long-running queries, blocked sessions, database size, tablespace size, replication status and deadlocks. Define warning and critical thresholds, collection intervals, alert deduplication and an operational response for each condition.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '21. DBA interview scenario: monitoring without overload',
            'body', 'A production PostgreSQL database is experiencing intermittent application latency. Your monitoring scripts run every few seconds and the monitoring queries are adding load. Explain how you would reduce monitoring overhead, choose collection intervals, use statistics views, establish meaningful thresholds, detect missing monitoring data and avoid alert fatigue.'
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
    'PostgreSQL Monitoring Automation and Alerting Scripts',
    'postgresql-monitoring-automation-alerting-scripts',
    'Learn to automate PostgreSQL health monitoring using SQL and Linux commands, track sessions and capacity, detect blocking and replication issues, build thresholds and design reliable alerts.',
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
    WHERE existing.slug = 'postgresql-monitoring-automation-alerting-scripts'
);

-- End of Chunk 5


-- DBAverse
-- Part 3J: PostgreSQL Automation and DBA Scripting
-- Chunk 6: PostgreSQL Maintenance Automation and Safe Execution

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Automation and DBA Scripting'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Maintenance automation objectives',
            'body', 'PostgreSQL maintenance automation keeps database statistics current, manages dead tuples, controls storage growth and supports predictable operations. A good maintenance framework uses workload-aware scheduling, monitoring, logging and safety checks. Avoid running every maintenance operation indiscriminately on a fixed schedule.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Understand VACUUM and ANALYZE',
            'body', 'VACUUM makes space occupied by dead tuples available for reuse and supports transaction ID maintenance. ANALYZE collects statistics used by the query planner. Routine VACUUM and ANALYZE are often combined through VACUUM ANALYZE. PostgreSQL autovacuum should normally remain enabled and properly tuned.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Automate routine VACUUM ANALYZE',
            'body', 'Example command for a selected database:',
            'commands', jsonb_build_array(
                'vacuumdb -h localhost -p 5432 -U maintenance_user -d application_db --analyze --verbose'
            ),
            'explanation', 'This command performs ANALYZE across the selected database. Add --analyze-only when statistics collection is required without vacuuming. Review the command options supported by the installed PostgreSQL client version.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Vacuum a selected table',
            'body', 'Example SQL for a targeted maintenance operation:',
            'commands', jsonb_build_array(
                'VACUUM (VERBOSE, ANALYZE) public.orders;',
                'VACUUM (ANALYZE) public.customers;'
            ),
            'explanation', 'Targeted maintenance is useful when monitoring identifies specific tables requiring attention. Standard VACUUM can run alongside normal reads and writes, but it still consumes I/O and CPU resources.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Monitor autovacuum effectiveness',
            'body', 'Monitor last_autovacuum, last_autoanalyze, n_dead_tup, n_live_tup and vacuum-related activity in pg_stat_user_tables. Compare dead tuple estimates with table size and workload. Investigate tables where autovacuum repeatedly falls behind instead of scheduling increasingly aggressive manual VACUUM jobs.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '6. Identify tables requiring vacuum attention',
            'body', 'Example monitoring query:',
            'commands', jsonb_build_array(
                'SELECT schemaname, relname, n_live_tup, n_dead_tup, last_vacuum, last_autovacuum, last_analyze, last_autoanalyze FROM pg_stat_user_tables ORDER BY n_dead_tup DESC LIMIT 20;'
            ),
            'explanation', 'These tuple counts are estimates. Use them with table size, write activity and autovacuum logs to decide whether further investigation is necessary.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. Configure autovacuum safely',
            'body', 'Autovacuum behavior depends on global settings and per-table storage parameters. Important settings include autovacuum_vacuum_threshold, autovacuum_vacuum_scale_factor, autovacuum_analyze_threshold, autovacuum_analyze_scale_factor and cost-based delay controls. Tune based on table size and write patterns rather than applying one aggressive configuration everywhere.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Review autovacuum configuration',
            'body', 'Inspect relevant settings:',
            'commands', jsonb_build_array(
                'SELECT name, setting, unit, context, pending_restart FROM pg_settings WHERE name LIKE ''autovacuum%'' ORDER BY name;'
            ),
            'explanation', 'The context column indicates when a setting can be changed. pending_restart identifies settings requiring a server restart for a changed value to take effect.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Freeze operations and transaction ID safety',
            'body', 'VACUUM FREEZE advances tuple freezing to help prevent transaction ID wraparound. PostgreSQL has protective autovacuum behavior for wraparound prevention. Monitor age(datfrozenxid), database freeze age and autovacuum activity. Never disable protective maintenance without a thoroughly reviewed recovery and risk plan.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Monitor transaction ID age',
            'body', 'Inspect database transaction ID age:',
            'commands', jsonb_build_array(
                'SELECT datname, age(datfrozenxid) AS transaction_id_age FROM pg_database ORDER BY age(datfrozenxid) DESC;'
            ),
            'explanation', 'Compare transaction ID age with the configured autovacuum_freeze_max_age and operational warning thresholds. Investigate rapidly increasing age and long-running transactions promptly.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. REINDEX automation considerations',
            'body', 'REINDEX rebuilds indexes and can be useful when index corruption or severe index bloat has been confirmed. It can consume substantial I/O and CPU. REINDEX CONCURRENTLY reduces blocking of normal writes but has additional resource and execution considerations. Do not schedule blanket REINDEX operations without evidence.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Reindex a selected index',
            'body', 'Example maintenance command:',
            'commands', jsonb_build_array(
                'REINDEX INDEX CONCURRENTLY public.orders_customer_id_idx;'
            ),
            'explanation', 'Execute as a standalone statement, not inside an explicit transaction block. Confirm the index name and PostgreSQL version support. Concurrent reindexing can take longer and requires additional temporary disk space.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. Maintenance lock awareness',
            'body', 'Maintenance commands acquire locks that may affect application activity. Monitor pg_stat_activity and pg_locks before and during maintenance. Identify long-running transactions and conflicting operations. Prefer maintenance windows for operations with significant resource or locking impact.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '14. Inspect active maintenance and lock waits',
            'body', 'Review active vacuum operations and waiting sessions:',
            'commands', jsonb_build_array(
                'SELECT pid, datname, relid::regclass AS table_name, phase, heap_blks_total, heap_blks_scanned, heap_blks_vacuumed FROM pg_stat_progress_vacuum;',
                'SELECT pid, usename, state, wait_event_type, wait_event, now() - query_start AS duration, left(query, 150) AS query_text FROM pg_stat_activity WHERE wait_event_type = ''Lock'';'
            ),
            'explanation', 'The first query reports progress for active vacuum operations. The second identifies sessions waiting on locks. Investigate blockers before changing or terminating sessions.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Automate maintenance with vacuumdb',
            'body', 'vacuumdb supports database-wide maintenance operations. Options include --all, --analyze, --analyze-only, --full, --jobs and --verbose. Parallel maintenance can improve throughput but also increase system resource usage. Choose concurrency according to database capacity and workload.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '16. Controlled parallel maintenance example',
            'body', 'Example command for ANALYZE across a database:',
            'commands', jsonb_build_array(
                'vacuumdb -h localhost -p 5432 -U maintenance_user -d application_db --analyze --jobs=2 --verbose'
            ),
            'explanation', 'The example uses two parallel jobs. Start conservatively and monitor CPU, I/O and application latency. Do not assume a higher job count is always faster or safer.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '17. Maintenance scheduling strategy',
            'body', 'Use different schedules for routine statistics refresh, table-level investigation, index maintenance and capacity review. Frequent lightweight monitoring can identify maintenance needs, while heavier tasks should be scheduled according to business activity and recovery requirements. Coordinate maintenance with backup and replication schedules.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '18. Troubleshooting maintenance failures',
            'body', 'Common causes include insufficient privileges, lock waits, disk exhaustion, long-running transactions, connection failures and incorrect object names. Capture command exit status and error output. Record which objects were processed and which failed. Retry only after understanding the cause.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '19. Maintenance logging and audit trail',
            'body', 'Record execution time, host, database, operation, target object, duration, exit code and error details. Retain logs according to operational requirements. Alert on repeated failures, unexpectedly long execution and maintenance jobs that do not run within their expected schedule.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '20. Hands-on maintenance automation plan',
            'body', 'Create a maintenance plan for a database with several high-write tables. Identify tables with dead tuple growth, inspect autovacuum configuration, review transaction ID age and design an ANALYZE schedule. Define when REINDEX CONCURRENTLY is justified, how lock waits will be monitored and how failures will be reported.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '21. DBA interview scenario: autovacuum is falling behind',
            'body', 'A large production table has a rapidly increasing dead tuple estimate, autovacuum is running for extended periods and application latency has increased. Explain how you would inspect table activity, long-running transactions, vacuum progress, storage pressure and configuration. Describe how you would improve maintenance safely without blindly running VACUUM FULL or terminating database sessions.'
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
    'PostgreSQL Maintenance Automation and Safe Execution',
    'postgresql-maintenance-automation-safe-execution',
    'Learn to automate PostgreSQL VACUUM, ANALYZE and REINDEX operations, monitor autovacuum and transaction ID age, manage locks, schedule maintenance and troubleshoot production failures.',
    lc.content,
    65,
    'advanced',
    60,
    true
FROM target_module tm
CROSS JOIN lesson_content lc
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-maintenance-automation-safe-execution'
);

-- End of Chunk 6


-- DBAverse
-- Part 3J: PostgreSQL Automation and DBA Scripting
-- Chunk 7: Replication, WAL and HA Monitoring Automation

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Automation and DBA Scripting'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Objectives of HA monitoring automation',
            'body', 'High availability monitoring automation identifies replication failures, standby disconnections, excessive lag, WAL retention problems and failover readiness risks. Monitoring must cover both primary and standby servers. A healthy primary alone does not prove that the complete HA architecture is ready for recovery.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. PostgreSQL replication architecture',
            'body', 'Physical streaming replication transfers WAL records from a primary to one or more standby servers. The primary generates WAL, while standbys receive, write, flush and replay it. Monitoring these stages helps identify network, storage and replay bottlenecks.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Monitor connected standbys on the primary',
            'body', 'Inspect replication connections:',
            'commands', jsonb_build_array(
                'SELECT application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication ORDER BY application_name;'
            ),
            'explanation', 'Run this on the primary. A missing standby row may indicate a disconnected standby or an unexpected replication configuration. Lag columns may be NULL during periods without recent activity.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '4. Automate replication connection checks',
            'body', 'A monitoring script should compare expected standby identities with actual connections. Check application_name, client address, connection state and synchronous configuration. Alert when an expected standby is missing for longer than the agreed detection interval.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Monitor standby receiver status',
            'body', 'Run this query on a standby server:',
            'commands', jsonb_build_array(
                'SELECT status, receive_start_lsn, written_lsn, flushed_lsn, latest_end_lsn, latest_end_time, slot_name, sender_host, sender_port FROM pg_stat_wal_receiver;'
            ),
            'explanation', 'This view describes the WAL receiver process. An empty result can indicate that no WAL receiver is currently active. Interpret it alongside the expected topology and server role.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Measure replication lag',
            'body', 'Replication lag can be evaluated using time-based measurements and WAL positions. Time-based lag fields are useful during active workloads, but may become NULL when the primary is idle. LSN differences provide another perspective but must be interpreted with the WAL generation rate.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Calculate replay delay on a standby',
            'body', 'Example standby-side query:',
            'commands', jsonb_build_array(
                'SELECT now() AS checked_at, pg_last_wal_receive_lsn() AS received_lsn, pg_last_wal_replay_lsn() AS replayed_lsn, now() - pg_last_xact_replay_timestamp() AS replay_delay;'
            ),
            'explanation', 'Replay delay can appear large on an idle system because the last replayed transaction may be old. Do not classify a standby as unhealthy using this value alone.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Detect WAL receiver inactivity',
            'body', 'A standby may lose its connection to the primary because of network failures, authentication problems, server restarts or replication configuration changes. Monitor receiver status, last received WAL information and connection logs. Alert when the receiver is unexpectedly absent.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Replication slot monitoring',
            'body', 'Replication slots prevent required WAL from being removed before a consumer has received it. An inactive or delayed slot can retain large amounts of WAL and fill primary storage. Monitor active status, restart_lsn and retained WAL volume.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Monitor replication slots',
            'body', 'Inspect physical and logical replication slots:',
            'commands', jsonb_build_array(
                'SELECT slot_name, slot_type, active, restart_lsn, confirmed_flush_lsn, wal_status, safe_wal_size FROM pg_replication_slots ORDER BY slot_name;'
            ),
            'explanation', 'Some columns depend on PostgreSQL version and slot type. Confirm compatibility before using this query across different PostgreSQL versions. Investigate inactive slots before considering removal.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Estimate WAL retained by replication slots',
            'body', 'The amount of WAL retained by a slot can be estimated by comparing its restart_lsn with the current WAL position. Large retained WAL volumes may indicate an inactive consumer, slow standby or replication backlog. Evaluate retention together with filesystem capacity and WAL generation rate.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Estimate retained WAL bytes',
            'body', 'Example query:',
            'commands', jsonb_build_array(
                'SELECT slot_name, active, restart_lsn, pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn) AS retained_wal_bytes FROM pg_replication_slots WHERE restart_lsn IS NOT NULL ORDER BY retained_wal_bytes DESC;'
            ),
            'explanation', 'Run on the primary. The result is an estimate based on WAL positions, not a direct measurement of filesystem usage. Compare with actual disk and WAL directory monitoring.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. WAL generation monitoring',
            'body', 'WAL generation rate affects backup storage, replication capacity and recovery performance. Collect WAL position measurements at consistent intervals and calculate the difference. Account for server restarts, statistics resets and measurement errors.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '14. Monitor WAL position',
            'body', 'Collect the current WAL location on a primary:',
            'commands', jsonb_build_array(
                'SELECT now() AS collected_at, pg_current_wal_lsn() AS current_wal_lsn;'
            ),
            'explanation', 'Store timestamped observations in an external monitoring system to calculate WAL generation over time. Avoid creating unnecessary high-frequency database writes for monitoring.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Monitor standby recovery state',
            'body', 'A standby should normally remain in recovery while operating as a physical replica. Monitor pg_is_in_recovery(), receiver state and replay progress. A server unexpectedly leaving recovery may indicate promotion or an unintended topology change requiring immediate investigation.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '16. Check PostgreSQL server role',
            'body', 'Identify whether the connected server is a primary or standby:',
            'commands', jsonb_build_array(
                'SELECT pg_is_in_recovery() AS is_standby, current_setting(''server_version'') AS postgres_version;'
            ),
            'explanation', 'A true value indicates recovery mode. Use this check as one signal in role monitoring, and compare it with the expected cluster topology.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '17. Synchronous replication monitoring',
            'body', 'Synchronous replication affects commit behavior and availability. Monitor synchronous_standby_names, synchronous_commit and sync_state. A change in synchronous standby membership can affect commit latency and durability guarantees. Escalate unexpected changes rather than automatically modifying replication settings.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '18. Review synchronous replication configuration',
            'body', 'Inspect key settings and connected standby states:',
            'commands', jsonb_build_array(
                'SHOW synchronous_standby_names;',
                'SHOW synchronous_commit;',
                'SELECT application_name, state, sync_state FROM pg_stat_replication ORDER BY application_name;'
            ),
            'explanation', 'Compare actual connected standbys with the intended synchronous replication policy. Configuration and runtime state should be reviewed together.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '19. Failover readiness monitoring',
            'body', 'Failover readiness requires more than checking whether a standby is reachable. Verify that the standby is sufficiently caught up, has required configuration, can accept connections after promotion and has adequate storage and resources. Monitor backup availability, fencing procedures and split-brain prevention controls.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '20. Troubleshoot replication monitoring alerts',
            'body', 'When replication alerts fire, check primary and standby logs, network connectivity, authentication, pg_stat_replication, pg_stat_wal_receiver, replication slots and WAL storage. Distinguish a disconnected standby from a slow replay process. Do not remove replication slots, delete WAL files or promote a standby automatically without following the approved recovery procedure.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '21. Hands-on HA monitoring automation design',
            'body', 'Design an automated monitoring solution for one primary and two standbys. Define expected standby identities, connection checks, replay delay thresholds, replication slot retention alerts, WAL growth monitoring and role verification. Include a failover readiness checklist and describe how monitoring should behave during an approved maintenance window.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '22. DBA interview scenario: WAL storage is increasing',
            'body', 'A PostgreSQL primary is running out of disk space while one standby is reporting replication lag. Explain how you would inspect replication slots, retained WAL, standby receiver status, replay progress and network connectivity. Describe how you would protect the primary, restore replication and verify that the standby is safe for future failover.'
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
    'PostgreSQL Replication, WAL and HA Monitoring Automation',
    'postgresql-replication-wal-ha-monitoring-automation',
    'Learn to automate PostgreSQL high availability monitoring, replication health checks, standby lag detection, WAL generation tracking, replication slot monitoring and failover readiness checks.',
    lc.content,
    70,
    'advanced',
    70,
    true
FROM target_module tm
CROSS JOIN lesson_content lc
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-replication-wal-ha-monitoring-automation'
);

-- End of Chunk 7


-- DBAverse
-- Part 3J: PostgreSQL Automation and DBA Scripting
-- Chunk 8: PostgreSQL Automation with systemd, cron and Scheduling

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Automation and DBA Scripting'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Why scheduling matters for DBAs',
            'body', 'Database administration includes recurring backups, health checks, maintenance, reporting and monitoring. Scheduling makes these operations repeatable and reduces manual intervention. Production scheduling must include execution ownership, time zones, concurrency controls, logging, failure detection and recovery procedures.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Choosing a scheduling mechanism',
            'body', 'Linux cron is suitable for straightforward recurring jobs. systemd timers provide integration with service management, execution dependencies and journal logging. Enterprise orchestration platforms can coordinate complex workflows across multiple hosts and applications. Choose the simplest mechanism that meets operational and audit requirements.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '3. Cron scheduling fundamentals',
            'body', 'A cron expression normally contains minute, hour, day of month, month and day of week fields. The scheduler evaluates the expression using the configured operating-system environment and timezone. Always document the expected execution time and daylight-saving behavior where relevant.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Inspect and edit cron jobs',
            'body', 'Common cron administration commands:',
            'commands', jsonb_build_array(
                'crontab -l',
                'crontab -e',
                'systemctl status cron',
                'systemctl status crond'
            ),
            'explanation', 'The service name depends on the Linux distribution. Use the appropriate command for the operating system. Cron jobs belong to the operating-system account whose crontab is being edited.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Cron environment and execution context',
            'body', 'Cron runs with a limited environment and may not inherit interactive shell variables. Define PATH, required environment variables and absolute executable paths inside scripts. Use a dedicated operating-system account with only the permissions required for the task.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '6. Define a controlled cron job',
            'body', 'Example daily health-check schedule:',
            'commands', jsonb_build_array(
                '15 6 * * * /usr/local/bin/postgresql_health_check.sh >> /var/log/postgresql_health_check.log 2>&1'
            ),
            'explanation', 'This example schedules the script daily at 06:15 according to the scheduler timezone. Confirm the script exists, is executable and uses secure credentials before enabling the entry.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. Prevent overlapping scheduled jobs',
            'body', 'A slow backup or maintenance task may still be running when the next schedule starts. Overlapping jobs can increase database load, create conflicting output files and cause resource contention. Use a lock mechanism, timeout policy and explicit handling for already-running executions.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Use flock to prevent overlapping jobs',
            'body', 'Example Linux command:',
            'commands', jsonb_build_array(
                'flock -n /run/lock/postgresql_backup.lock /usr/local/bin/postgresql_backup.sh'
            ),
            'explanation', 'flock provides an advisory file lock. The lock path must be writable by the execution account. A non-blocking lock prevents another instance from starting while the lock is held. Ensure the script and all related processes handle termination safely.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. systemd service architecture',
            'body', 'A systemd service unit defines how a task should execute, which account should run it and how systemd should track its state. A oneshot service is useful for tasks such as backup scripts and maintenance checks that start, complete and exit rather than running continuously.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. Designing a PostgreSQL DBA oneshot service',
            'body', 'A oneshot service can execute a backup or health-check script. Common unit properties include Description, Type, User, Group, ExecStart, WorkingDirectory, EnvironmentFile and timeout settings. Avoid putting database passwords directly in unit files.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '11. Example systemd service unit',
            'body', 'Example unit file at /etc/systemd/system/postgresql-health-check.service:',
            'commands', jsonb_build_array(
                '[Unit]',
                'Description=PostgreSQL DBA Health Check',
                'After=network-online.target',
                '',
                '[Service]',
                'Type=oneshot',
                'User=postgres',
                'ExecStart=/usr/local/bin/postgresql_health_check.sh',
                'TimeoutStartSec=300'
            ),
            'explanation', 'This is an illustrative Linux unit definition. Confirm the execution account and script permissions. The service is not enabled for continuous execution by itself.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. systemd timer architecture',
            'body', 'A systemd timer activates an associated service according to a schedule. OnCalendar supports calendar-based schedules, while OnBootSec and OnUnitActiveSec support relative timing. Persistent=true can allow a missed calendar activation to be triggered after the timer becomes active again.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '13. Example systemd timer unit',
            'body', 'Example unit file at /etc/systemd/system/postgresql-health-check.timer:',
            'commands', jsonb_build_array(
                '[Unit]',
                'Description=Daily PostgreSQL Health Check Timer',
                '',
                '[Timer]',
                'OnCalendar=*-*-* 06:15:00',
                'Persistent=true',
                'Unit=postgresql-health-check.service',
                '',
                '[Install]',
                'WantedBy=timers.target'
            ),
            'explanation', 'This timer requests daily execution at 06:15 using the host calendar timezone. Review timer behavior and missed-run requirements before production deployment.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '14. Activate and inspect a systemd timer',
            'body', 'Example management commands:',
            'commands', jsonb_build_array(
                'systemctl daemon-reload',
                'systemctl enable --now postgresql-health-check.timer',
                'systemctl list-timers --all',
                'systemctl status postgresql-health-check.timer',
                'systemctl status postgresql-health-check.service'
            ),
            'explanation', 'These commands assume the unit files have been created and reviewed. Enabling a timer changes the host configuration. Test in a controlled environment before enabling production schedules.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Logging scheduled execution',
            'body', 'Cron jobs commonly redirect standard output and error to log files. systemd services can write output to the system journal. Log execution start, completion, duration, exit code and useful error context. Apply log rotation and retention policies to prevent operational logs from consuming excessive storage.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '16. Inspect systemd execution logs',
            'body', 'Review service logs:',
            'commands', jsonb_build_array(
                'journalctl -u postgresql-health-check.service',
                'journalctl -u postgresql-health-check.service --since today',
                'journalctl -u postgresql-health-check.service -n 100 --no-pager'
            ),
            'explanation', 'These commands display logs for the named service. Access depends on operating-system permissions and journal configuration.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '17. Execution timeouts and failure recovery',
            'body', 'Scheduled jobs should have an expected runtime and timeout policy. A timeout should produce a visible failure and trigger investigation. Avoid automatically restarting database maintenance or backup jobs without understanding whether the previous execution completed partially or left an inconsistent output.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '18. Dependency management and execution order',
            'body', 'Some operational workflows require dependencies. For example, a backup verification task should run only after the backup has completed successfully. A maintenance report may depend on metrics collection. Define explicit dependencies and check previous task results rather than relying only on approximate start times.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '19. Timezones, maintenance windows and workload coordination',
            'body', 'Use a documented timezone for all schedules. Coordinate backup, maintenance, reporting and replication checks to avoid resource contention. Consider daylight-saving changes, database maintenance windows, application peak periods and cloud-provider maintenance events.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '20. Troubleshoot missed or failed scheduled jobs',
            'body', 'Check whether the scheduler is running, the correct user owns the job, executable paths are valid, permissions are sufficient and required credentials are accessible. Review cron logs or journalctl output, exit codes, lock files, timezones and timeout events. Verify whether a job was skipped because an earlier instance was still running.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '21. Hands-on production scheduling design',
            'body', 'Design a daily PostgreSQL DBA schedule containing a health check, backup, backup verification, replication check and maintenance report. Assign an execution account, define schedules and dependencies, prevent overlapping jobs, configure timeouts and logging, and explain how failed jobs will be detected and recovered.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '22. DBA interview scenario: backup jobs overlap',
            'body', 'A daily backup takes longer than expected and overlaps with the next scheduled backup. Both jobs compete for storage and I/O, causing application latency. Explain how you would investigate the schedule, introduce locking and timeout controls, coordinate backup windows, monitor runtime trends and safely handle incomplete backup files.'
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
    'PostgreSQL Automation with systemd, cron and Scheduling',
    'postgresql-automation-systemd-cron-scheduling',
    'Learn to schedule PostgreSQL DBA jobs with cron and systemd timers, configure services, prevent overlapping executions, manage logging and troubleshoot scheduled production automation.',
    lc.content,
    65,
    'advanced',
    80,
    true
FROM target_module tm
CROSS JOIN lesson_content lc
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-automation-systemd-cron-scheduling'
);

-- End of Chunk 8


-- DBAverse
-- Part 3J: PostgreSQL Automation and DBA Scripting
-- Chunk 9: Production DBA Automation Framework

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Automation and DBA Scripting'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Production DBA automation framework',
            'body', 'A production DBA automation framework standardizes recurring database administration tasks. It combines reusable scripts, configuration management, scheduling, monitoring, logging, security controls and documented operational procedures. The objective is predictable execution with measurable results, not simply replacing manual commands with scripts.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Design automation architecture',
            'body', 'Separate automation into functional layers: orchestration, execution, database connectivity, validation, reporting and monitoring. Each layer should have a clear responsibility. Reusable modules reduce duplicated code and make troubleshooting and testing easier.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '3. Establish automation standards',
            'body', 'Define consistent naming conventions, directory structures, script headers, logging formats, exit codes, configuration files and ownership. Every script should document its purpose, required privileges, expected runtime, inputs, outputs and failure behavior.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '4. Idempotent automation',
            'body', 'Idempotent automation can be executed repeatedly without producing unintended duplicate changes. Before modifying database objects or operational configuration, check the current state. Use safe existence checks, explicit conditions and validation. Not every operation is naturally idempotent, so execution behavior must be designed deliberately.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Example idempotent database check',
            'body', 'Check whether a role exists before creating it:',
            'commands', jsonb_build_array(
                'SELECT rolname FROM pg_roles WHERE rolname = ''reporting_user'';',
                'SELECT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = ''reporting_user'') AS role_exists;'
            ),
            'explanation', 'Use the result to determine whether the role creation step is required. Role creation should be performed through a controlled deployment or administration process with approved privileges.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Safe automation and change control',
            'body', 'Production automation must respect change management. Classify tasks by operational risk, obtain approval for sensitive changes, maintain rollback procedures and test scripts in a non-production environment. High-impact operations such as promotion, failover, configuration changes and object deletion should not run automatically without appropriate safeguards.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. Least privilege for automation accounts',
            'body', 'Use dedicated database and operating-system accounts for different automation responsibilities. A monitoring account should not automatically receive backup, superuser or object-modification privileges. Grant only the permissions required for each task and review privileges periodically.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Review automation account privileges',
            'body', 'Inspect role attributes and memberships:',
            'commands', jsonb_build_array(
                'SELECT rolname, rolsuper, rolcreatedb, rolcreaterole, rolreplication, rolcanlogin FROM pg_roles ORDER BY rolname;',
                'SELECT member_role.rolname AS member, granted_role.rolname AS granted_role FROM pg_auth_members m JOIN pg_roles member_role ON member_role.oid = m.member JOIN pg_roles granted_role ON granted_role.oid = m.roleid ORDER BY member, granted_role;'
            ),
            'explanation', 'Review the results against the intended access model. Avoid granting superuser or replication privileges unless the automation task genuinely requires them.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Secrets and credential management',
            'body', 'Database passwords, API tokens, certificates and notification credentials must be protected. Keep secrets out of Git repositories, application logs and command histories. Use an approved secret manager or protected credential files with restricted access. Establish a rotation and revocation process.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. Configuration-driven automation',
            'body', 'Separate environment-specific configuration from script logic. Store non-secret values such as host, port, database name, thresholds and backup destination in controlled configuration. Validate all configuration before execution and prevent production scripts from silently using development defaults.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Standard error handling',
            'body', 'Automation should detect failures, capture meaningful error information and return appropriate exit codes. A successful process launch does not mean the database operation succeeded. Check database command results, validate expected output and stop dependent tasks when a prerequisite fails.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Shell script error handling pattern',
            'body', 'Example Bash structure:',
            'commands', jsonb_build_array(
                '#!/usr/bin/env bash',
                'set -Eeuo pipefail',
                'LOG_FILE=/var/log/postgresql_dba_automation.log',
                'log() { printf ''%s %s\\n'' "$(date -Is)" "$*" >> "$LOG_FILE"; }',
                'log "Automation started"',
                'if ! pg_isready -h localhost -p 5432; then',
                '  log "ERROR: PostgreSQL is not accepting connections"',
                '  exit 1',
                'fi',
                'log "PostgreSQL readiness check passed"',
                'exit 0'
            ),
            'explanation', 'This is an illustrative Bash pattern. Verify log directory permissions and command availability. More complex scripts should use explicit error handling around each database operation and should not assume that a readiness check proves application health.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. Logging and execution audit',
            'body', 'A useful automation audit record includes execution ID, task name, environment, host, database, execution account, start time, end time, duration, outcome and error details. Avoid recording passwords, sensitive connection strings or confidential query output. Retain records according to operational and compliance requirements.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '14. Observability and automation health',
            'body', 'Monitor the automation framework itself. Track job success rate, missed schedules, execution duration, failure count, last successful run and repeated retries. A database can be healthy while its backup or monitoring automation is failing. Treat automation health as a separate operational responsibility.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Retry strategies and failure recovery',
            'body', 'Retries can help recover from temporary network or service interruptions. Use bounded retry counts, exponential backoff and clear timeout limits. Do not blindly retry non-idempotent operations such as object creation, data modification or recovery actions. Inspect the previous execution state before retrying.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. Testing DBA automation',
            'body', 'Test scripts with normal input, missing configuration, incorrect credentials, network failure, insufficient privileges, disk exhaustion and command interruption. Use controlled test databases and representative workloads. Validate both successful execution and expected failure behavior before production rollout.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '17. Version control and deployment workflow',
            'body', 'Store approved scripts and non-secret configuration templates in version control. Review changes before merging, maintain release history and document deployment steps. Separate development, testing and production environments. Never commit private keys, database passwords or privileged service credentials.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '18. Automation runbooks',
            'body', 'Every important automated task should have a runbook explaining purpose, prerequisites, execution schedule, expected results, alert conditions, recovery steps, rollback options and escalation contacts. Runbooks should be version controlled and updated whenever the automation behavior changes.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '19. Production automation incident investigation',
            'body', 'When an automated task fails, establish the affected environment and business impact first. Review execution logs, exit status, database connectivity, credentials, scheduler status, locks, storage and recent changes. Determine whether partial changes occurred before deciding to retry or roll back.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '20. Build an automation maturity model',
            'body', 'A practical maturity model progresses from manual execution to standardized scripts, scheduled execution, monitored workflows, controlled orchestration and continuously improved automation. Advancement should be based on reliability, security, auditability and recovery capability rather than the number of scripts deployed.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '21. Hands-on: design a production DBA automation framework',
            'body', 'Design an automation framework for a PostgreSQL production environment. Include daily health checks, backup and restore validation, monitoring, maintenance, replication checks, scheduling, secrets management, audit logs and incident notifications. Define execution accounts, permissions, retry rules, timeout policies, testing strategy and change approvals.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '22. DBA interview scenario: automation caused a production incident',
            'body', 'An automated maintenance script unexpectedly executes twice and creates significant production load. Explain how you would contain the incident, inspect execution logs, determine whether overlapping processes remain active, establish idempotency and locking controls, improve testing and introduce change approval and monitoring.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '23. Final practical assessment',
            'body', 'Create a checklist for deploying a new PostgreSQL DBA automation script. Cover source control review, secret handling, permissions, environment validation, idempotency, error handling, logging, timeout, concurrency, testing, scheduling, monitoring, rollback and runbook documentation. Explain how you would prove that the script is safe and reliable before production deployment.'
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
    'PostgreSQL Production DBA Automation Framework and Best Practices',
    'postgresql-production-dba-automation-framework-best-practices',
    'Learn to build a secure and reliable PostgreSQL DBA automation framework using reusable scripts, idempotency, least privilege, secrets management, error handling, audit logging, testing and production runbooks.',
    lc.content,
    75,
    'advanced',
    90,
    true
FROM target_module tm
CROSS JOIN lesson_content lc
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-production-dba-automation-framework-best-practices'
);

-- End of Chunk 9

