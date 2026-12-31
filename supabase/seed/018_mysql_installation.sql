WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Server Installation Methods and Production Deployment'::text AS title,
        'mysql-server-installation-methods-production-deployment'::text AS slug,
        'Learn MySQL server installation, deployment options, repository management, package installation, container deployment and production readiness.'::text AS summary,
        'beginner'::text AS difficulty,
        50 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. MySQL installation overview','body','MySQL Server can be deployed using operating-system packages, vendor-provided repositories, generic binary distributions, container images and managed database services. The correct method depends on operating system, version requirements, security policy, support requirements and operational model. Production installations should use a documented and repeatable deployment process.'),
            jsonb_build_object('type','concept','title','2. Community Server and Enterprise Edition','body','MySQL Community Edition is the freely available open-source distribution. MySQL Enterprise Edition provides additional commercial features and support. Before installation, confirm the required edition, licensing, supported operating system, compatibility and feature requirements. Do not assume that every feature or management component is included in every distribution.'),
            jsonb_build_object('type','concept','title','3. Operating system preparation','body','Prepare the server by checking supported operating system versions, CPU architecture, available memory, storage capacity, filesystem configuration and network requirements. Apply approved operating-system updates, configure time synchronization and establish service accounts. Document firewall rules and required client connectivity before deploying the database.'),
            jsonb_build_object('type','command','title','4. Check Linux server resources','body','cat /etc/os-release; uname -a; free -h; df -h; lscpu','note','Run on Linux before installation. These commands inspect operating-system details, memory, disk capacity and CPU information.'),
            jsonb_build_object('type','concept','title','5. Package-based installation','body','Package installation uses the operating-system package manager to install MySQL components and dependencies. It simplifies upgrades and package tracking. However, distribution repositories may provide a different MySQL version from the vendor repository. Verify package origin and version before installing production systems.'),
            jsonb_build_object('type','command','title','6. Install MySQL on Ubuntu or Debian','body','sudo apt update\\nsudo apt install mysql-server','note','Illustrative package installation. Confirm the repository version and distribution support before using this in production.'),
            jsonb_build_object('type','command','title','7. Install MySQL on RHEL-compatible systems','body','sudo dnf install mysql-server','note','Package names and repositories vary. Oracle MySQL packages may require configuring the official MySQL Yum repository first.'),
            jsonb_build_object('type','concept','title','8. Vendor repository installation','body','The official MySQL repository allows administrators to select supported MySQL release series and receive vendor packages. Repository configuration should be controlled through approved change management. Avoid mixing packages from incompatible distributions or repositories.'),
            jsonb_build_object('type','concept','title','9. Generic binary distribution','body','A generic binary distribution provides MySQL software without relying entirely on operating-system packages. This approach can offer more control over installation locations and versions but requires additional administration of dependencies, ownership, service configuration and upgrade procedures.'),
            jsonb_build_object('type','concept','title','10. Container-based deployment','body','MySQL can run in containers using official images. Container deployment provides repeatable packaging and isolation, but production operation still requires persistent storage, secure secrets, resource limits, backups, monitoring and a tested recovery process. Container removal must never be allowed to destroy persistent database data unexpectedly.'),
            jsonb_build_object('type','command','title','11. Example Docker deployment','body','docker pull mysql:8.4\\ndocker run --name mysql-lab -e MYSQL_ROOT_PASSWORD=replace_with_secret -p 3306:3306 -d mysql:8.4','note','Educational lab example only. Do not use a real production password in command history. Production deployments should use managed secrets, persistent volumes, restricted network exposure and approved configuration.'),
            jsonb_build_object('type','concept','title','12. Managed MySQL services','body','Managed services such as Amazon RDS for MySQL, Azure Database for MySQL and Google Cloud SQL for MySQL reduce infrastructure administration. The cloud provider manages some infrastructure and maintenance responsibilities, while DBAs remain responsible for database configuration, security, performance, backup policies, availability and application compatibility.'),
            jsonb_build_object('type','concept','title','13. Initializing a MySQL data directory','body','A MySQL data directory stores system metadata, database files, InnoDB files and other required runtime information. Initialization creates the initial database system structures. The directory must have correct ownership and permissions. Never initialize an existing production data directory without confirming its contents and backup status.'),
            jsonb_build_object('type','command','title','14. Initialize a new data directory','body','mysqld --initialize --user=mysql --datadir=/var/lib/mysql','note','Illustrative Linux initialization command. Confirm that the target directory is empty and correctly prepared. The command may generate a temporary root password in the error log. Never run against an existing database directory.'),
            jsonb_build_object('type','command','title','15. Start and inspect the MySQL service','body','sudo systemctl start mysqld\\nsudo systemctl status mysqld\\nsudo systemctl enable mysqld','note','Service names vary by distribution. Debian-based installations commonly use mysql.service, while some Oracle MySQL package installations use mysqld.service.'),
            jsonb_build_object('type','troubleshooting','title','16. MySQL service fails to start','symptoms','The MySQL service exits during startup or repeatedly fails to become active.','diagnosis','Inspect systemd service status, MySQL error logs, data directory ownership, disk capacity, configuration syntax, port conflicts and filesystem permissions.','resolution','Correct the underlying issue and restart the service. Do not delete database files or reinitialize the data directory as a generic startup fix.'),
            jsonb_build_object('type','exercise','title','17. Exercise: prepare a MySQL deployment','body','Create a deployment checklist for a new MySQL 8.4 server. Include operating-system support, package source, CPU and memory sizing, storage, filesystem, network rules, service account, data directory, backup design and monitoring. Explain why version and repository verification are important.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What are the different methods of installing MySQL? 2. What is the difference between Community and Enterprise editions? 3. What is a MySQL data directory? 4. Why should repository versions be verified? 5. What additional responsibilities exist when deploying MySQL in containers? 6. Which DBA responsibilities remain in a managed MySQL service?')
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
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Server Configuration Files and Configuration Parameters'::text AS title,
        'mysql-server-configuration-files-parameters'::text AS slug,
        'Understand MySQL option files, configuration groups, parameter scopes, dynamic variables, persistence, configuration precedence and safe change management.'::text AS summary,
        'intermediate'::text AS difficulty,
        55 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. MySQL configuration architecture','body','MySQL server behavior is controlled by configuration options supplied through startup arguments, option files and supported runtime system variables. DBAs must distinguish startup-only settings from dynamically changeable settings. A configuration change should always be evaluated for memory impact, availability, compatibility and rollback requirements.'),
            jsonb_build_object('type','concept','title','2. MySQL option files','body','MySQL reads configuration from option files such as my.cnf on Unix-like systems and my.ini on Windows. The exact file locations and search order depend on the platform, installation and startup options. A configuration file may contain multiple groups for server, client and utility programs.'),
            jsonb_build_object('type','command','title','3. Locate option file locations','body','mysql --help','note','Inspect the beginning of the output for the default option-file locations and the order in which the client searches them. Server and client programs may use different option groups and search behavior.'),
            jsonb_build_object('type','concept','title','4. Common configuration groups','body','The [mysqld] group contains server configuration options. The [client] group contains options shared by client programs. Utility-specific groups can apply settings to individual programs. Place a setting in the correct group to avoid unintentionally applying server options to client tools or the reverse.'),
            jsonb_build_object('type','command','title','5. Inspect server startup options','body','mysqld --verbose --help','note','Use in a controlled environment to inspect server options and defaults. Review the output carefully; it can be extensive and may depend on the active configuration files.'),
            jsonb_build_object('type','concept','title','6. Configuration precedence','body','MySQL configuration values can be supplied from multiple sources. Startup command-line options generally override corresponding option-file values. Persisted settings and configuration sources have version-specific precedence rules. When investigating a value, inspect both the effective runtime variable and its configured source rather than assuming one file controls everything.'),
            jsonb_build_object('type','command','title','7. Inspect effective configuration variables','body','SHOW GLOBAL VARIABLES; SHOW GLOBAL VARIABLES LIKE ''max_connections''; SHOW GLOBAL VARIABLES LIKE ''innodb_buffer_pool_size'';','note','SHOW GLOBAL VARIABLES reports effective global system-variable values. The buffer pool size is expressed in bytes.'),
            jsonb_build_object('type','concept','title','8. Global and session variable scope','body','Global variables affect server-wide behavior or provide defaults for new sessions. Session variables affect the current connection where the variable supports session scope. Changing a global value does not necessarily change existing session values. Always check the variable scope and whether the application requires new connections for the change to take effect.'),
            jsonb_build_object('type','command','title','9. Inspect variable scope and metadata','body','SELECT VARIABLE_NAME, VARIABLE_SCOPE, VARIABLE_TYPE, READ_ONLY FROM performance_schema.variables_info;','note','Availability and exposed columns depend on MySQL version. Use the appropriate Performance Schema metadata tables for the installed release.'),
            jsonb_build_object('type','concept','title','10. Dynamic versus startup-only parameters','body','Dynamic parameters can be changed while MySQL is running when the variable supports the required scope and privileges. Startup-only parameters require a server restart. Some dynamic changes affect only the current runtime and are lost after restart unless explicitly persisted through a supported mechanism.'),
            jsonb_build_object('type','command','title','11. Change a dynamic parameter','body','SET GLOBAL max_connections = 300;','note','Illustrative runtime change. Requires appropriate administrative privileges. Check available memory and connection workload before increasing the limit.'),
            jsonb_build_object('type','concept','title','12. Persist configuration changes','body','MySQL 8.0 supports SET PERSIST for supported system variables. SET PERSIST changes the runtime value and writes a persisted setting for subsequent restarts. SET PERSIST_ONLY stores a value for future startup without applying it immediately. Check variable support and operational policy before using either command.'),
            jsonb_build_object('type','command','title','13. Persist a supported variable','body','SET PERSIST max_connections = 300;\\n\\nSELECT * FROM performance_schema.persisted_variables;','note','Example only. Confirm the variable supports persistence and that the selected value is safe for the server workload.'),
            jsonb_build_object('type','concept','title','14. Configuration validation and rollback','body','Before changing configuration, capture the current effective value and configuration source. Validate syntax and compatibility in a test environment. Estimate resource impact, define success criteria and prepare a rollback. For persisted settings, know how to remove or reset the stored override using the supported MySQL command for that release.'),
            jsonb_build_object('type','troubleshooting','title','15. Configuration value does not take effect','symptoms','The DBA changes a configuration file but the running server continues to show the old value.','diagnosis','Inspect the effective system variable, option-file search path, configuration group, command-line startup arguments, persisted variables and variable scope. Determine whether the setting requires a restart or a new session.','resolution','Correct the authoritative configuration source, apply the supported runtime or restart procedure and verify the effective value. Avoid changing multiple configuration sources simultaneously without recording the precedence rules.'),
            jsonb_build_object('type','exercise','title','16. Exercise: configure a production instance','body','Prepare a configuration change plan for max_connections and innodb_buffer_pool_size. Capture existing values, workload requirements, available memory, restart requirements and rollback steps. Explain why a larger connection limit can increase memory pressure and why the buffer pool must be sized against the server memory budget.'),
            jsonb_build_object('type','exercise','title','17. Exercise: investigate configuration precedence','body','Assume max_connections has different values in an option file, persisted configuration and runtime. Document the commands and evidence needed to identify the effective value and its source. Explain how you would make the desired value survive a restart without introducing conflicting configuration entries.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What is my.cnf? 2. What is the purpose of the [mysqld] group? 3. What is the difference between global and session variables? 4. What is the difference between SET GLOBAL and SET PERSIST? 5. How do you identify a startup-only variable? 6. How do you troubleshoot a configuration value that does not take effect?')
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
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Network Configuration, Ports, DNS and Secure Connectivity'::text AS title,
        'mysql-network-configuration-ports-dns-secure-connectivity'::text AS slug,
        'Master MySQL TCP networking, bind addresses, DNS resolution, firewall rules, TLS encryption and production connectivity troubleshooting.'::text AS summary,
        'intermediate'::text AS difficulty,
        60 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. MySQL network architecture','body','MySQL clients connect to the server through network endpoints or local sockets. Remote TCP connections depend on the server listening address, port, routing, firewall rules and authentication configuration. DBAs must understand the complete network path between applications and the database, including load balancers, proxies and cloud network controls.'),
            jsonb_build_object('type','concept','title','2. Default MySQL port','body','MySQL commonly listens on TCP port 3306. The configured port can differ between installations and environments. A port being open does not prove that MySQL is healthy or that a user is authorized to connect. Validate the listening process, network path, authentication and TLS requirements.'),
            jsonb_build_object('type','command','title','3. Inspect MySQL network variables','body','SHOW GLOBAL VARIABLES LIKE ''port''; SHOW GLOBAL VARIABLES LIKE ''bind_address''; SHOW GLOBAL VARIABLES LIKE ''skip_networking''; SHOW GLOBAL VARIABLES LIKE ''socket'';','note','Inspect the effective configuration on the database server. Variable names and supported values can vary by MySQL release.'),
            jsonb_build_object('type','concept','title','4. Bind address configuration','body','The bind_address setting controls which local network addresses MySQL listens on. Binding to a loopback address restricts TCP access to local connections. Binding to a specific private interface can reduce exposure. Avoid exposing a database listener on all interfaces unless the network security architecture explicitly requires it.'),
            jsonb_build_object('type','command','title','5. Inspect listening ports on Linux','body','sudo ss -lntp | grep 3306','note','Run on the database host. This helps identify whether a process is listening on the expected TCP port and address.'),
            jsonb_build_object('type','concept','title','6. DNS and hostname resolution','body','Applications commonly connect using DNS hostnames rather than fixed IP addresses. Incorrect DNS records, stale caches, reverse DNS delays and inconsistent resolver configuration can cause intermittent connection failures. DBAs should coordinate hostname changes and TTL behavior with network and application teams.'),
            jsonb_build_object('type','command','title','7. Test DNS resolution','body','getent hosts mysql-db.example.internal\\nnslookup mysql-db.example.internal','note','Run from an application or administration host that should be able to resolve the database hostname.'),
            jsonb_build_object('type','concept','title','8. Firewall and network access','body','Host firewalls, cloud security groups, network ACLs and corporate firewalls may restrict MySQL connectivity. Apply least-privilege network rules that permit only approved application and administration sources. Avoid unrestricted public access to database ports.'),
            jsonb_build_object('type','command','title','9. Test TCP connectivity','body','nc -vz mysql-db.example.internal 3306','note','Run from the client host. A successful TCP connection confirms basic network reachability, not successful MySQL authentication or query execution.'),
            jsonb_build_object('type','concept','title','10. MySQL account host restrictions','body','MySQL accounts include both a username and a host component. For example, app_user@10.20.30.15 and app_user@localhost are distinct account identities. A valid password may still fail if the connecting client does not match an allowed account host. Use specific host restrictions rather than broad wildcard access where practical.'),
            jsonb_build_object('type','command','title','11. Inspect account host definitions','body','SELECT User, Host, plugin FROM mysql.user ORDER BY User, Host;','note','Requires appropriate privileges. The mysql system schema is internal administrative data; use supported account-management statements rather than manually editing system tables.'),
            jsonb_build_object('type','concept','title','12. TLS encryption for MySQL connections','body','TLS protects data in transit between MySQL clients and servers. Production deployments should define trusted certificate authorities, server certificate identity validation and appropriate client verification requirements. Encryption without correct certificate validation may not provide the intended protection against impersonation.'),
            jsonb_build_object('type','command','title','13. Inspect TLS configuration','body','SHOW GLOBAL VARIABLES LIKE ''require_secure_transport''; SHOW GLOBAL VARIABLES LIKE ''ssl_ca''; SHOW GLOBAL VARIABLES LIKE ''ssl_cert''; SHOW GLOBAL VARIABLES LIKE ''ssl_key'';','note','Avoid exposing private key material. Review file permissions and certificate lifecycle management on the database host.'),
            jsonb_build_object('type','command','title','14. Test a TLS-enabled client connection','body','mysql --host=mysql-db.example.internal --port=3306 --user=app_user --password --ssl-mode=VERIFY_IDENTITY --ssl-ca=/path/to/ca.pem','note','Illustrative MySQL client command. Provide the password interactively. VERIFY_IDENTITY validates the server certificate identity and requires correctly configured trusted certificates and hostname matching.'),
            jsonb_build_object('type','troubleshooting','title','15. Application cannot connect to MySQL','symptoms','The application reports connection timeouts, connection refused errors or name-resolution failures.','diagnosis','Check DNS resolution, route reachability, firewall rules, server listening address, TCP port, MySQL service status and client connection settings. Distinguish a timeout from a refused connection and an authentication failure.','resolution','Correct the failing network or service layer. Validate connectivity from the actual application host and then test MySQL authentication using the intended application account.'),
            jsonb_build_object('type','troubleshooting','title','16. TLS handshake or certificate errors','symptoms','The client reports certificate verification failure, TLS handshake failure or secure transport errors.','diagnosis','Inspect client SSL mode, certificate authority chain, certificate expiry, server hostname, certificate subject alternative names and MySQL TLS configuration. Confirm that the client trusts the intended certificate authority.','resolution','Install the correct certificate chain, renew expired certificates, correct hostname mismatches and configure compatible TLS settings. Do not permanently disable certificate verification as a routine workaround.'),
            jsonb_build_object('type','exercise','title','17. Exercise: troubleshoot connectivity end to end','body','An application cannot connect to MySQL on port 3306. Build a diagnostic sequence covering DNS, TCP connectivity, firewall, server listener, MySQL service, account host restrictions, password authentication and TLS verification. For each step, document what a successful and failed result indicates.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What is the default MySQL TCP port? 2. What does bind_address control? 3. How does MySQL account host matching work? 4. What is the difference between connection refused and connection timeout? 5. Why is VERIFY_IDENTITY important? 6. How would you troubleshoot an application connectivity incident?')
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
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Server Startup, Shutdown and Lifecycle Management'::text AS title,
        'mysql-server-startup-shutdown-lifecycle-management'::text AS slug,
        'Learn MySQL startup phases, shutdown methods, service management, systemd integration, startup failures and safe production lifecycle operations.'::text AS summary,
        'intermediate'::text AS difficulty,
        60 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. MySQL server lifecycle','body','MySQL server lifecycle management includes initialization, startup, normal operation, controlled shutdown, restart and recovery after unexpected termination. DBAs must understand service dependencies, data directory availability, configuration validation and application impact before performing lifecycle operations.'),
            jsonb_build_object('type','concept','title','2. MySQL startup sequence','body','During startup, MySQL reads applicable configuration, initializes internal subsystems, establishes storage engine components, performs InnoDB recovery when needed and opens network or socket endpoints. Startup behavior depends on server version, configuration, storage engine state and previous shutdown conditions.'),
            jsonb_build_object('type','concept','title','3. Operating system service management','body','On Linux systems, MySQL commonly runs as a systemd-managed service. The service definition controls startup, shutdown, restart behavior, execution identity and dependencies. Service names differ across distributions and installation methods, so identify the actual service unit before operating it.'),
            jsonb_build_object('type','command','title','4. Check MySQL service status','body','sudo systemctl status mysqld','note','Some installations use mysql.service instead of mysqld.service. Use the correct service name for the installed package.'),
            jsonb_build_object('type','command','title','5. Start and enable MySQL','body','sudo systemctl start mysqld\\nsudo systemctl enable mysqld','note','Start activates the service immediately. Enable configures automatic startup during applicable system boot sequences. These are separate operations.'),
            jsonb_build_object('type','concept','title','6. Graceful shutdown','body','A graceful shutdown allows MySQL to complete or terminate ongoing work according to its shutdown behavior, flush required state and close storage engine components. Shutdown duration depends on workload, dirty pages, active transactions and server configuration. Avoid force-killing the process as a routine shutdown method.'),
            jsonb_build_object('type','command','title','7. Stop MySQL through systemd','body','sudo systemctl stop mysqld','note','Use during an approved maintenance window after assessing active connections, application impact and service dependencies.'),
            jsonb_build_object('type','command','title','8. Restart MySQL safely','body','sudo systemctl restart mysqld','note','Restart performs a stop followed by a start. It causes database unavailability and should be coordinated with application owners and the maintenance process.'),
            jsonb_build_object('type','concept','title','9. MySQL administrative shutdown','body','MySQL can also be shut down through supported administrative interfaces such as the mysqladmin utility. The executing account must have the required privileges. The administrative method should be consistent with operational procedures and service management expectations.'),
            jsonb_build_object('type','command','title','10. Shutdown using mysqladmin','body','mysqladmin --user=root --password shutdown','note','The client prompts for the password. Use approved administrative authentication and avoid embedding passwords in shell history or scripts.'),
            jsonb_build_object('type','concept','title','11. Inspect MySQL uptime','body','The Uptime status variable indicates how long the server has been running since its last startup. It is useful for confirming restarts and understanding whether an incident coincided with a server lifecycle event. Uptime alone does not prove service health.'),
            jsonb_build_object('type','command','title','12. Verify server uptime and version','body','SHOW GLOBAL STATUS LIKE ''Uptime''; SELECT VERSION();','note','Run after startup to confirm that the server is responding and to identify the running version.'),
            jsonb_build_object('type','concept','title','13. Startup logs and error diagnosis','body','MySQL writes startup and shutdown messages to its configured error log. Depending on platform and configuration, diagnostic messages may also be available through systemd journal logs. Review timestamps, severity, InnoDB messages, configuration errors and filesystem failures together.'),
            jsonb_build_object('type','command','title','14. Inspect service journal logs','body','sudo journalctl -u mysqld -n 100 --no-pager','note','Adjust the unit name to match the installed service. The MySQL error log remains an important diagnostic source even when systemd logs are available.'),
            jsonb_build_object('type','troubleshooting','title','15. MySQL fails during startup','symptoms','The MySQL service exits unexpectedly or remains in a failed state after a restart.','diagnosis','Check systemd status, error logs, configuration syntax, disk space, data directory permissions, port conflicts and InnoDB recovery messages. Identify the first meaningful startup error rather than focusing only on the final service failure message.','resolution','Correct the root cause and restart through the approved service manager. Preserve the data directory and diagnostic logs. Do not delete InnoDB files or reinitialize the database to bypass an unexplained startup failure.'),
            jsonb_build_object('type','troubleshooting','title','16. Shutdown takes longer than expected','symptoms','The database remains active for an extended period after a shutdown request.','diagnosis','Inspect active transactions, connection activity, server logs and storage engine shutdown messages. Large workloads or substantial dirty-page flushing can increase shutdown duration.','resolution','Allow a controlled shutdown to complete when safe. Investigate long-running transactions and storage pressure. Avoid terminating the process forcefully unless an approved emergency procedure requires it.'),
            jsonb_build_object('type','exercise','title','17. Exercise: prepare a restart runbook','body','Write a production restart runbook containing change approval, application notification, backup or recovery readiness, active workload review, service stop, service start, error log inspection, uptime verification, application connectivity testing and rollback or escalation steps.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What happens during MySQL startup? 2. Why is graceful shutdown important? 3. What is the difference between systemctl stop and restart? 4. How do you identify the correct service unit? 5. Where do you inspect startup failures? 6. Why should a DBA avoid force-killing MySQL during normal operations?')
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
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Data Directory, Filesystem and Storage Configuration'::text AS title,
        'mysql-data-directory-filesystem-storage-configuration'::text AS slug,
        'Understand MySQL data directory layout, InnoDB files, filesystem planning, permissions, storage capacity, temporary files and production storage configuration.'::text AS summary,
        'intermediate'::text AS difficulty,
        60 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. MySQL data directory overview','body','The MySQL data directory contains database objects, system metadata, InnoDB storage files, binary logs when configured locally, relay logs and other runtime files. Its exact contents depend on MySQL version, storage engine configuration and filesystem layout. Protect this directory through access controls, backup procedures and storage monitoring.'),
            jsonb_build_object('type','concept','title','2. Locate the active data directory','body','The datadir system variable identifies the active MySQL data directory. Never assume that the installation uses the default path. Package installations, custom deployments and managed services can use different locations.'),
            jsonb_build_object('type','command','title','3. Inspect data directory and storage settings','body','SHOW GLOBAL VARIABLES LIKE ''datadir''; SHOW GLOBAL VARIABLES LIKE ''innodb_data_home_dir''; SHOW GLOBAL VARIABLES LIKE ''innodb_file_per_table'';','note','Run on the MySQL server. Some variables may have different availability or defaults across versions.'),
            jsonb_build_object('type','concept','title','4. InnoDB tablespace files','body','InnoDB stores table and index data in tablespaces. Depending on configuration, data can be stored in file-per-table tablespaces, the system tablespace, general tablespaces and temporary tablespaces. A DBA must understand which files belong to which storage structures before planning capacity or relocation.'),
            jsonb_build_object('type','concept','title','5. File-per-table tablespaces','body','With innodb_file_per_table enabled, InnoDB normally creates a separate tablespace file for each table. This can simplify some storage-management and reclamation scenarios. Dropping or rebuilding objects can affect their individual tablespace files, but filesystem space behavior still depends on the operation and storage environment.'),
            jsonb_build_object('type','concept','title','6. System tablespace','body','The InnoDB system tablespace stores internal structures and may contain user data depending on historical configuration and storage design. It is commonly represented by ibdata files. Its growth and allocation behavior should be monitored because reducing its size is not a routine online operation.'),
            jsonb_build_object('type','concept','title','7. Redo logs and undo storage','body','InnoDB redo logs support crash recovery and durable change processing. Undo information supports transaction rollback and consistent reads. Their files and configuration are managed by InnoDB. Avoid manually deleting or modifying these files while MySQL is running.'),
            jsonb_build_object('type','concept','title','8. Filesystem selection and capacity planning','body','Select filesystems based on operating-system support, reliability, performance, capacity, monitoring and recovery requirements. Plan for database growth, temporary operations, binary logs, relay logs, backups and maintenance headroom. A database can fail even when table data appears to fit if logs or temporary operations exhaust the filesystem.'),
            jsonb_build_object('type','command','title','9. Inspect filesystem capacity','body','df -hT; df -i; lsblk','note','Run on Linux. Check both free bytes and available inodes.'),
            jsonb_build_object('type','concept','title','10. Ownership and permissions','body','MySQL normally runs under a dedicated operating-system account. Database files and directories must have appropriate ownership and restrictive permissions. Broad permissions such as world-writable database directories create serious security and integrity risks.'),
            jsonb_build_object('type','command','title','11. Inspect data directory ownership','body','sudo ls -ld /var/lib/mysql; sudo ls -l /var/lib/mysql | head','note','Adjust the path to the actual datadir. Do not change ownership or permissions without confirming the configured service account and deployment requirements.'),
            jsonb_build_object('type','concept','title','12. Temporary storage configuration','body','MySQL uses temporary storage for operations such as internal temporary tables, sorting and other execution work. Temporary storage can grow rapidly during large queries and maintenance operations. Ensure that the relevant filesystem has sufficient capacity and monitor temporary tablespace and temporary file behavior.'),
            jsonb_build_object('type','command','title','13. Inspect temporary storage settings','body','SHOW GLOBAL VARIABLES LIKE ''tmpdir''; SHOW GLOBAL VARIABLES LIKE ''innodb_temp_data_file_path''; SHOW GLOBAL STATUS LIKE ''Created_tmp%'';','note','The status counters provide workload indicators. They do not by themselves identify every filesystem temporary file or prove a disk-space issue.'),
            jsonb_build_object('type','concept','title','14. Storage separation strategy','body','Production systems may separate data, redo logs, binary logs and temporary storage across different volumes. Separation can improve manageability and isolate capacity risks, but it does not automatically improve performance. Evaluate actual I/O patterns, filesystem behavior and failure domains before designing separate volumes.'),
            jsonb_build_object('type','troubleshooting','title','15. MySQL data filesystem is full','symptoms','MySQL reports disk-space errors, writes fail or database operations become unstable.','diagnosis','Check filesystem capacity and inode usage, data directory growth, binary logs, relay logs, temporary files, backups and operating-system logs. Identify the specific filesystem that is exhausted.','resolution','Follow the approved capacity recovery process. Expand storage or safely reclaim verified disposable files using MySQL-supported procedures. Never manually delete active InnoDB data, redo or required binary log files.'),
            jsonb_build_object('type','troubleshooting','title','16. MySQL cannot access its data directory','symptoms','The server fails to start or reports permission and filesystem access errors.','diagnosis','Inspect datadir configuration, operating-system ownership, directory traversal permissions, filesystem mount status, security controls and available capacity.','resolution','Restore the correct service-account ownership and approved permissions, correct mount or security configuration and validate the directory before restarting. Preserve existing database files.'),
            jsonb_build_object('type','exercise','title','17. Exercise: design a production storage layout','body','Design storage for a MySQL production instance. Document data, redo, binary log, temporary and backup storage requirements. Include filesystem capacity, growth estimates, ownership, monitoring thresholds, recovery requirements and disk-full response procedures.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What is the MySQL datadir? 2. What is the difference between file-per-table and system tablespaces? 3. Why should redo log files never be manually deleted? 4. What is the purpose of undo storage? 5. Why monitor filesystem inodes? 6. How do you troubleshoot a full MySQL data filesystem?')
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
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Initialization, System Database and Instance Provisioning'::text AS title,
        'mysql-initialization-system-database-instance-provisioning'::text AS slug,
        'Learn MySQL instance initialization, system schema creation, initial security setup, server identity, provisioning validation and production readiness.'::text AS summary,
        'intermediate'::text AS difficulty,
        60 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. What instance initialization means','body','MySQL initialization prepares a data directory for a new server instance. It creates the internal structures and system metadata required for the server to operate. Initialization is a provisioning activity, not a routine maintenance command. Always confirm the target directory before executing initialization.'),
            jsonb_build_object('type','concept','title','2. MySQL initialization utilities','body','MySQL distributions provide mysqld --initialize and mysqld --initialize-insecure for initializing a data directory. The secure initialization method creates an initial temporary root password in supported deployments. The insecure method does not establish that initial password and requires immediate, controlled security configuration.'),
            jsonb_build_object('type','command','title','3. Initialize a new data directory','body','mysqld --initialize --user=mysql --datadir=/var/lib/mysql','note','Example for a new, empty data directory on a suitable Linux installation. Follow the package and operating-system instructions for your MySQL version. Never run against an existing production datadir.'),
            jsonb_build_object('type','concept','title','4. Empty directory and initialization safety','body','Initialization must target a new, empty directory prepared for the intended instance. Reinitializing an existing data directory can destroy or make existing database contents inaccessible. Before provisioning, verify the path, mount, ownership, backups and whether any MySQL instance already uses the directory.'),
            jsonb_build_object('type','concept','title','5. The mysql system schema','body','The mysql system schema contains server-managed grant tables and other internal metadata. It supports authentication, account privileges, roles and operational features. Administrators should manage security metadata through supported SQL statements rather than editing system tables directly.'),
            jsonb_build_object('type','concept','title','6. The information_schema database','body','INFORMATION_SCHEMA exposes metadata about databases, tables, columns, indexes, constraints and other database objects. It is useful for inventory, automation and diagnostics. Its contents are generated from server metadata rather than maintained as ordinary application tables.'),
            jsonb_build_object('type','concept','title','7. The performance_schema database','body','Performance Schema provides instrumentation for server execution, waits, statements, stages, memory and other runtime activity. It is a key source for performance diagnostics. Available instruments and consumers depend on MySQL version and configuration.'),
            jsonb_build_object('type','concept','title','8. The sys schema','body','The sys schema provides views and helper objects that make Performance Schema and related diagnostic information easier to interpret. DBAs commonly use it for identifying expensive statements, waits, table activity and InnoDB metrics. Validate view availability against the installed version.'),
            jsonb_build_object('type','command','title','9. Verify system schemas','body','SHOW DATABASES; SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA ORDER BY SCHEMA_NAME;','note','Run after the server has initialized and started successfully.'),
            jsonb_build_object('type','concept','title','10. Initial root account security','body','The initial administrative account must be secured immediately after provisioning. Use a strong unique credential, restrict administrative access and avoid using the root account for application workloads. Authentication behavior and password setup vary by installation method and version.'),
            jsonb_build_object('type','command','title','11. Inspect account and authentication metadata','body','SELECT user, host, plugin, account_locked FROM mysql.user ORDER BY user, host;','note','Requires appropriate administrative privileges. Treat account metadata as sensitive operational information.'),
            jsonb_build_object('type','concept','title','12. Instance identity and server metadata','body','Each MySQL instance should have a documented identity, environment, hostname, port, server version and ownership. In replicated environments, server identity and unique server_id configuration are important to avoid identity conflicts. Maintain an inventory of primary, replica, development and disaster recovery instances.'),
            jsonb_build_object('type','command','title','13. Validate instance identity','body','SELECT @@hostname, @@port, @@server_id, @@version, @@version_comment, @@datadir;','note','Compare the results with the intended deployment inventory and configuration.'),
            jsonb_build_object('type','concept','title','14. Time zone and character set baseline','body','Provisioning should include deliberate time zone, character set and collation choices. These settings influence application behavior, data comparison and migration compatibility. Prefer explicit application and database standards rather than relying on undocumented operating-system defaults.'),
            jsonb_build_object('type','command','title','15. Inspect character set and time zone settings','body','SHOW GLOBAL VARIABLES LIKE ''character_set_server''; SHOW GLOBAL VARIABLES LIKE ''collation_server''; SHOW GLOBAL VARIABLES LIKE ''time_zone''; SHOW GLOBAL VARIABLES LIKE ''system_time_zone'';','note','Review both global defaults and application session behavior where relevant.'),
            jsonb_build_object('type','troubleshooting','title','16. Initialization fails','symptoms','The initialization command exits with an error, cannot create system files or cannot access the target directory.','diagnosis','Check whether the directory is empty, whether the MySQL service account has access, whether the filesystem is mounted and writable, and whether the configuration points to the expected datadir. Review the error log.','resolution','Correct the verified path, permissions or filesystem issue. Use a fresh approved data directory when required. Do not delete existing database files to force initialization.'),
            jsonb_build_object('type','exercise','title','17. Exercise: provision a new MySQL instance','body','Create a provisioning checklist for a new MySQL server. Include version selection, package validation, empty datadir confirmation, initialization method, initial account security, system schema checks, server identity, time zone, character set, storage layout, logging and backup readiness.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What does mysqld --initialize do? 2. What is the difference between secure and insecure initialization? 3. What is stored in the mysql system schema? 4. How do INFORMATION_SCHEMA and Performance Schema differ? 5. What is the sys schema used for? 6. Why must initialization never be run casually against an existing datadir?')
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
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Environment Validation and Post-Installation Configuration'::text AS title,
        'mysql-environment-validation-post-installation-configuration'::text AS slug,
        'Learn how to validate a newly installed MySQL environment, establish configuration baselines, test connectivity, verify security and prepare the instance for production workloads.'::text AS summary,
        'intermediate'::text AS difficulty,
        60 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. Purpose of post-installation validation','body','A successful MySQL installation does not automatically mean the instance is production-ready. Post-installation validation confirms that the intended server is running, configuration is loaded, storage is accessible, security is established and monitoring can observe the instance.'),
            jsonb_build_object('type','concept','title','2. Validate the running server version','body','Confirm the installed MySQL version and distribution before applying configuration standards or operational procedures. Version differences can affect available variables, syntax, defaults, authentication plugins and replication behavior. Record the exact version in the environment inventory.'),
            jsonb_build_object('type','command','title','3. Capture server version and identity','body','SELECT VERSION(), @@version_comment, @@hostname, @@port, @@server_id;','note','Compare the output with the approved installation specification.'),
            jsonb_build_object('type','concept','title','4. Validate server availability','body','Confirm that the service is active and accepting connections. A running operating-system service does not prove that applications can connect or that the database is healthy. Test both local and approved remote connectivity.'),
            jsonb_build_object('type','command','title','5. Check service and connection status','body','systemctl status mysqld; mysqladmin -u admin -p ping','note','Service names differ by distribution. Some installations use mysql instead of mysqld. Use an approved administrative account.'),
            jsonb_build_object('type','concept','title','6. Validate network listening configuration','body','Confirm that MySQL listens on the intended address and port. Check bind_address, port, firewall rules, routing and DNS. Avoid exposing database ports publicly unless explicitly required and protected by approved network controls.'),
            jsonb_build_object('type','command','title','7. Inspect MySQL network settings','body','SHOW GLOBAL VARIABLES LIKE ''port''; SHOW GLOBAL VARIABLES LIKE ''bind_address''; SHOW GLOBAL STATUS LIKE ''Threads_connected'';','note','Use operating-system network tools separately to verify the actual listening socket.'),
            jsonb_build_object('type','concept','title','8. Validate authentication and account security','body','Review administrative accounts, authentication plugins, password policies and host restrictions. Confirm that applications use dedicated least-privilege accounts. Remove or disable insecure temporary access according to the approved installation procedure.'),
            jsonb_build_object('type','command','title','9. Review account host restrictions','body','SELECT user, host, account_locked FROM mysql.user ORDER BY user, host;','note','Requires suitable privileges. Do not expose account metadata in public reports.'),
            jsonb_build_object('type','concept','title','10. Validate storage and filesystem health','body','Confirm that the configured datadir and relevant log and temporary filesystems are mounted, writable by the MySQL service account and have sufficient capacity. Establish monitoring for both free space and inode consumption.'),
            jsonb_build_object('type','command','title','11. Validate storage configuration','body','SHOW GLOBAL VARIABLES LIKE ''datadir''; SHOW GLOBAL VARIABLES LIKE ''tmpdir''; SHOW GLOBAL VARIABLES LIKE ''log_error'';','note','Check the actual paths and their associated filesystem capacity on the operating system.'),
            jsonb_build_object('type','concept','title','12. Establish a configuration baseline','body','Capture important global variables covering connections, memory, storage, logging, character sets, time zones and durability. Store the baseline securely with the instance inventory. Review deviations from organizational standards before production use.'),
            jsonb_build_object('type','command','title','13. Capture selected configuration values','body','SHOW GLOBAL VARIABLES WHERE Variable_name IN (''max_connections'',''innodb_buffer_pool_size'',''innodb_flush_log_at_trx_commit'',''sync_binlog'',''character_set_server'',''collation_server'',''time_zone'');','note','These are examples of baseline variables, not universal recommended values. Size settings according to workload and available resources.'),
            jsonb_build_object('type','concept','title','14. Validate logging and monitoring','body','Confirm that the error log is configured and accessible. Verify that monitoring can collect availability, connection utilization, resource consumption, storage growth and replication health where applicable. Establish alert ownership and escalation procedures.'),
            jsonb_build_object('type','concept','title','15. Production readiness checklist','body','A production-ready instance should have approved version and configuration, secure administrative access, least-privilege application accounts, validated storage, network restrictions, logging, monitoring, backup coverage, recovery procedures, ownership documentation and an operational support plan.'),
            jsonb_build_object('type','troubleshooting','title','16. Instance is running but applications cannot connect','symptoms','The MySQL service is active, but application connection attempts fail or time out.','diagnosis','Check listening address and port, DNS resolution, firewall rules, routing, TLS requirements, account host matching, authentication plugin compatibility and connection limits.','resolution','Correct the verified network or account configuration. Test using the application connection path and approved credentials. Avoid broad host permissions as a shortcut.'),
            jsonb_build_object('type','exercise','title','17. Exercise: create a post-installation validation report','body','Prepare a validation report for a new MySQL instance. Include server identity, version, service status, network configuration, account security, storage paths, configuration baseline, error logging, monitoring, backup validation and unresolved risks. Mark each item passed, failed or requiring review.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. Why is installation success different from production readiness? 2. How do you validate MySQL server identity? 3. How do you verify network connectivity? 4. Which security checks should follow installation? 5. What belongs in a configuration baseline? 6. Why should backup and recovery validation be part of post-installation checks?')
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
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Configuration Validation, Option Files and Persisted Settings'::text AS title,
        'mysql-configuration-validation-option-files-persisted-settings'::text AS slug,
        'Master MySQL option-file validation, configuration precedence, persisted variables, configuration drift detection and safe change management.'::text AS summary,
        'intermediate'::text AS difficulty,
        65 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. Why configuration validation matters','body','MySQL configuration determines server behavior across memory, connections, storage, security and durability. A configuration file containing the intended values does not prove that the running server has loaded them. DBAs must compare configuration sources with effective runtime values.'),
            jsonb_build_object('type','concept','title','2. MySQL option files','body','MySQL reads option files such as my.cnf on Unix-like systems and my.ini on Windows. The exact search locations depend on the platform, build and invocation options. Configuration can also be supplied through command-line arguments and other supported mechanisms.'),
            jsonb_build_object('type','command','title','3. Discover option-file search paths','body','mysql --help --verbose','note','Review the output for the option-file search order and groups read by the client. For server-specific behavior, use the appropriate mysqld help output and documentation for the installed version.'),
            jsonb_build_object('type','concept','title','4. Configuration groups','body','Option files use groups to specify which programs should read particular settings. Common groups include [mysqld] for the server and [client] for client programs. A setting in the wrong group may be ignored by the intended process.'),
            jsonb_build_object('type','command','title','5. Inspect server option-file values','body','my_print_defaults mysqld','note','Run on the MySQL host. This displays options found for the specified group in option files read by the utility. Protect output because configuration may contain sensitive values.'),
            jsonb_build_object('type','concept','title','6. Configuration precedence','body','The effective value can be influenced by option-file ordering, included files, command-line options, startup defaults and runtime SQL changes. Understand the precedence rules for the installed version before diagnosing a configuration mismatch.'),
            jsonb_build_object('type','concept','title','7. Runtime values versus file values','body','SHOW VARIABLES displays effective server variables. Configuration files show intended startup configuration, while persisted settings can store values across restarts. Compare these sources to identify drift or unexpected overrides.'),
            jsonb_build_object('type','command','title','8. Inspect effective variable values','body','SHOW GLOBAL VARIABLES LIKE ''max_connections''; SHOW GLOBAL VARIABLES LIKE ''innodb_buffer_pool_size''; SHOW GLOBAL VARIABLES LIKE ''log_bin'';','note','Use the global scope when comparing server-wide configuration. Session variables can differ for individual connections.'),
            jsonb_build_object('type','concept','title','9. Dynamic and startup-only variables','body','Some MySQL variables can be changed dynamically, while others require a server restart. Certain variables have additional restrictions or version-specific behavior. Verify the variable scope and dynamic status before planning a change.'),
            jsonb_build_object('type','command','title','10. Inspect variable metadata','body','SELECT VARIABLE_NAME, VARIABLE_VALUE, VARIABLE_SOURCE, VARIABLE_PATH, SET_TIME, SET_USER FROM performance_schema.variables_info WHERE VARIABLE_NAME IN (''max_connections'',''innodb_buffer_pool_size'');','note','Availability and populated metadata depend on MySQL version and privileges. If a column or table is unavailable, consult the installed version documentation.'),
            jsonb_build_object('type','concept','title','11. Persisted system variables','body','MySQL supports SET PERSIST for eligible system variables. It changes the runtime value and writes a persisted setting so that the value can be restored after restart. SET PERSIST_ONLY stores a setting for subsequent startup without applying it immediately.'),
            jsonb_build_object('type','command','title','12. Example of a controlled persisted change','body','SET PERSIST max_connections = 300;','note','Illustrative only. Calculate a safe value from workload, memory and connection architecture before changing production. Confirm variable support and privileges for the installed version.'),
            jsonb_build_object('type','concept','title','13. Persisted configuration management','body','Persisted settings are maintained separately from ordinary option-file configuration and can affect startup behavior. Review persisted values during troubleshooting and configuration audits. Avoid mixing undocumented manual edits with automated configuration management.'),
            jsonb_build_object('type','command','title','14. Inspect persisted variables','body','SELECT * FROM performance_schema.persisted_variables;','note','The table is available in supported MySQL versions. Review its columns and contents before planning changes.'),
            jsonb_build_object('type','concept','title','15. Configuration drift and change control','body','Configuration drift occurs when runtime values differ from the approved baseline. Track every change with its reason, owner, previous value, new value, risk, validation method and rollback plan. Reconcile configuration-management tools with persisted and runtime settings.'),
            jsonb_build_object('type','troubleshooting','title','16. Configuration value does not take effect','symptoms','A DBA edits an option file, but SHOW VARIABLES continues to display the old value.','diagnosis','Check whether the correct file and group were edited, whether the file is included, whether another source overrides the setting, whether the variable is dynamic and whether a restart is required. Review persisted settings and variable metadata.','resolution','Apply the change through the supported method for that variable. Reload or restart only when required and approved. Verify the effective value after the change.'),
            jsonb_build_object('type','exercise','title','17. Exercise: investigate configuration drift','body','Choose three MySQL variables. Compare their approved baseline, option-file values, persisted values and runtime values. Document the source of each effective value, whether restart is required, and a safe correction and rollback plan.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What are MySQL option files? 2. How do you discover option-file search paths? 3. Why can a configuration file differ from the runtime value? 4. What is the difference between SET PERSIST and SET PERSIST_ONLY? 5. How do you investigate configuration drift? 6. Why must variable scope and dynamic status be checked before changing a setting?')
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
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL TLS SSL Certificates and Encrypted Connections'::text AS title,
        'mysql-tls-ssl-certificates-encrypted-connections'::text AS slug,
        'Learn MySQL TLS configuration, certificate management, encrypted client connections, certificate validation, rotation and production connectivity troubleshooting.'::text AS summary,
        'intermediate'::text AS difficulty,
        65 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. Why encrypt MySQL connections','body','Database traffic can contain credentials, application data and administrative commands. TLS protects data in transit by encrypting communication between clients and the MySQL server. Production database connections should follow organizational encryption and certificate-validation standards.'),
            jsonb_build_object('type','concept','title','2. TLS and SSL terminology','body','MySQL documentation and variable names historically use SSL terminology, while modern deployments use TLS. TLS provides encryption and can authenticate the server using certificates. Client certificates can also be used for mutual authentication when configured and required.'),
            jsonb_build_object('type','concept','title','3. Certificate components','body','A typical TLS deployment includes a certificate authority certificate, a server certificate and a private key. The certificate identifies the server, while the private key must remain confidential. Clients use trusted CA information to validate the server certificate.'),
            jsonb_build_object('type','concept','title','4. Certificate hostname validation','body','Certificate validation should confirm that the server identity matches the hostname used by the client. A certificate can be trusted but still be invalid for a hostname that is not included in its subject alternative names. Use the correct DNS name in connection configurations.'),
            jsonb_build_object('type','command','title','5. Inspect MySQL TLS variables','body','SHOW GLOBAL VARIABLES LIKE ''have_ssl''; SHOW GLOBAL VARIABLES LIKE ''ssl_ca''; SHOW GLOBAL VARIABLES LIKE ''ssl_cert''; SHOW GLOBAL VARIABLES LIKE ''ssl_key''; SHOW GLOBAL VARIABLES LIKE ''tls_version'';','note','Variable availability and naming can differ by MySQL version. Inspect the installed server documentation.'),
            jsonb_build_object('type','concept','title','6. Server-side TLS configuration','body','The MySQL server can be configured with CA, certificate and private-key files through supported server options. File paths must be valid and accessible to the MySQL service account. Protect private keys with restrictive filesystem permissions.'),
            jsonb_build_object('type','command','title','7. Example server TLS options','body','[mysqld] ssl_ca=/etc/mysql/certs/ca.pem ssl_cert=/etc/mysql/certs/server-cert.pem ssl_key=/etc/mysql/certs/server-key.pem','note','Illustrative option-file entries. Use certificates issued and managed by your organization. Confirm the correct configuration syntax and restart requirements for your version.'),
            jsonb_build_object('type','concept','title','8. Client-side TLS configuration','body','Clients can be configured with CA information and TLS requirements. MySQL clients support options such as --ssl-mode, --ssl-ca, --ssl-cert and --ssl-key. The exact options available depend on the client version.'),
            jsonb_build_object('type','command','title','9. Require encrypted client connectivity','body','mysql --host=db.example.com --user=app_user --password --ssl-mode=VERIFY_IDENTITY --ssl-ca=/etc/mysql/certs/ca.pem','note','Example only. Use the real approved hostname and CA file. VERIFY_IDENTITY validates both the certificate chain and server hostname.'),
            jsonb_build_object('type','concept','title','10. Understanding SSL modes','body','DISABLED prevents TLS use. PREFERRED attempts TLS but may permit an unencrypted fallback. REQUIRED requires encrypted transport but does not provide the same hostname validation as VERIFY_IDENTITY. VERIFY_CA validates the certificate chain, while VERIFY_IDENTITY also validates the server identity.'),
            jsonb_build_object('type','command','title','11. Verify the current connection encryption','body','SHOW SESSION STATUS LIKE ''Ssl_cipher''; SHOW SESSION STATUS LIKE ''Ssl_version'';','note','Run in the client session being tested. A non-empty cipher indicates that TLS is in use.'),
            jsonb_build_object('type','concept','title','12. Account-level TLS requirements','body','MySQL accounts can have transport requirements such as REQUIRE SSL or certificate-based requirements. These controls can enforce encrypted connections for selected users. Review account definitions and client certificate requirements before changing account security policies.'),
            jsonb_build_object('type','command','title','13. Inspect account TLS requirements','body','SHOW CREATE USER ''app_user''@''%'';','note','Replace the account with the intended user and host. Requires appropriate privileges. Avoid publishing sensitive account metadata.'),
            jsonb_build_object('type','concept','title','14. Certificate expiry and rotation','body','Certificates have validity periods and must be renewed before expiration. Maintain an inventory of certificate owners, expiry dates, issuing authorities and deployment locations. Plan rotation with application owners and validate both new and existing connections during the change window.'),
            jsonb_build_object('type','concept','title','15. TLS monitoring and operational controls','body','Monitor certificate expiration, failed TLS handshakes, protocol compatibility and connection encryption. Restrict private-key access, use approved protocol versions and document emergency certificate replacement procedures. Avoid disabling certificate validation to bypass connectivity problems.'),
            jsonb_build_object('type','troubleshooting','title','16. TLS connection failure','symptoms','Clients report certificate verification errors, handshake failures or inability to establish encrypted connections.','diagnosis','Check certificate expiry, CA trust chain, hostname matching, server TLS variables, file permissions, client TLS mode and supported protocol versions. Inspect server and client error logs.','resolution','Correct the certificate, trust or hostname configuration. Deploy valid certificates and retest using VERIFY_IDENTITY where supported. Do not permanently weaken certificate validation as a workaround.'),
            jsonb_build_object('type','exercise','title','17. Exercise: implement an encrypted connection standard','body','Design a secure MySQL connection standard for production. Define certificate issuance, CA distribution, server configuration, client verification mode, account requirements, expiry monitoring, rotation ownership and failure troubleshooting steps.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. Why should MySQL traffic use TLS? 2. What is the difference between VERIFY_CA and VERIFY_IDENTITY? 3. What is the purpose of a CA certificate? 4. How can an account require encrypted connections? 5. How do you verify that a session uses TLS? 6. What is your certificate-expiry and rotation strategy?')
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
      AND lm.title = 'Installation and Configuration'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Installation Troubleshooting and Error Log Analysis'::text AS title,
        'mysql-installation-troubleshooting-error-log-analysis'::text AS slug,
        'Learn how to troubleshoot failed MySQL installations, startup errors, configuration problems, permission failures, port conflicts and error log messages using a structured DBA methodology.'::text AS summary,
        'intermediate'::text AS difficulty,
        70 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. Structured installation troubleshooting','body','Troubleshoot MySQL installation issues systematically. Identify the failed stage, collect exact error messages, establish recent changes, inspect service status and review logs. Avoid repeatedly reinstalling MySQL before understanding the underlying failure.'),
            jsonb_build_object('type','concept','title','2. Understand the MySQL error log','body','The MySQL error log records important server events such as startup, shutdown, configuration warnings, storage engine initialization and fatal errors. It is often the first source to inspect when the service fails to start. Log destination and format depend on configuration and version.'),
            jsonb_build_object('type','command','title','3. Inspect the configured error log','body','SHOW GLOBAL VARIABLES LIKE ''log_error'';','note','Run when the server is accessible. If it cannot start, inspect the configured log path and service journal from the operating system.'),
            jsonb_build_object('type','command','title','4. Review service logs on Linux','body','sudo journalctl -u mysqld -n 100 --no-pager; sudo systemctl status mysqld','note','The service may be named mysql instead of mysqld depending on the distribution.'),
            jsonb_build_object('type','concept','title','5. Configuration syntax and invalid options','body','An invalid option, unsupported variable or malformed configuration entry can prevent startup. Compare recent file changes with the installed MySQL version. Check option groups, spelling, value formats and included files.'),
            jsonb_build_object('type','command','title','6. Validate server option parsing','body','mysqld --verbose --help','note','Use the installed server binary and review output carefully. This helps inspect recognized options and defaults; it does not replace testing a controlled configuration change.'),
            jsonb_build_object('type','concept','title','7. Permission and ownership errors','body','MySQL must access its data directory, log files, temporary directories and configured certificates. Incorrect ownership, restrictive permissions, missing parent-directory access or security controls can prevent startup. Validate the service account and actual configured paths.'),
            jsonb_build_object('type','command','title','8. Inspect directory ownership and permissions','body','sudo namei -l /var/lib/mysql; sudo ls -ld /var/lib/mysql','note','Replace the example path with the configured datadir. Inspect parent directories as well as the final directory.'),
            jsonb_build_object('type','concept','title','9. Port conflicts and network binding','body','A different process may already occupy the configured MySQL port. MySQL may also fail to bind when the configured IP address is unavailable on the host. Check the listener, port and bind address before changing network configuration.'),
            jsonb_build_object('type','command','title','10. Identify port conflicts','body','sudo ss -ltnp | grep 3306','note','Run on Linux. Replace 3306 if the instance uses another port. Confirm the process identity before taking action.'),
            jsonb_build_object('type','concept','title','11. Disk capacity and filesystem problems','body','Insufficient filesystem capacity, inode exhaustion, read-only mounts and underlying storage errors can prevent initialization or startup. Check the datadir, log destinations and temporary filesystem independently.'),
            jsonb_build_object('type','command','title','12. Inspect filesystem health indicators','body','df -hT; df -i; mount | grep -E ''mysql|/var/lib''','note','Use the actual paths for the instance. Investigate operating-system and storage errors when filesystem health is uncertain.'),
            jsonb_build_object('type','concept','title','13. InnoDB initialization failures','body','InnoDB startup can fail because of incompatible files, inaccessible storage, configuration mismatches or corruption. Review the first relevant InnoDB error in the error log and preserve all existing database files while investigating.'),
            jsonb_build_object('type','concept','title','14. Version and package compatibility','body','Installation failures can result from mixing incompatible packages, libraries, repository sources or server versions. Record package versions and repository configuration. Use supported upgrade and downgrade procedures rather than replacing server binaries over an existing datadir.'),
            jsonb_build_object('type','troubleshooting','title','15. MySQL service repeatedly fails to start','symptoms','The service exits during startup or enters a repeated restart cycle.','diagnosis','Collect the first fatal error from the error log and service journal. Check configuration syntax, datadir access, filesystem capacity, port availability, package compatibility and InnoDB initialization messages.','resolution','Correct the identified cause through an approved change. Preserve the datadir, validate configuration and start the service during a controlled recovery procedure. Verify successful startup and application connectivity.'),
            jsonb_build_object('type','troubleshooting','title','16. MySQL starts but produces repeated warnings','symptoms','The server is available but the error log contains recurring warnings or configuration notices.','diagnosis','Classify each message by severity, frequency, version relevance and operational impact. Check whether warnings relate to deprecated options, TLS, storage, replication or resource limits.','resolution','Prioritize messages with operational or security impact. Apply version-supported configuration corrections and monitor the error log after the change.'),
            jsonb_build_object('type','exercise','title','17. Exercise: investigate a failed installation','body','Simulate an installation incident using a sample error log. Identify the earliest failure, distinguish primary causes from secondary messages, create a diagnostic evidence list, propose a safe correction and define post-recovery validation checks.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. Which log should you inspect when MySQL fails to start? 2. How do you investigate an invalid configuration option? 3. How do you diagnose a port conflict? 4. Why should you preserve the datadir during troubleshooting? 5. How do filesystem permissions affect startup? 6. How do you distinguish the primary error from follow-on errors?')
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
      AND lm.title = 'Installation and Configuration'
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Instance Cloning, Provisioning and Environment Standardization'::text AS title,
        'mysql-instance-cloning-provisioning-environment-standardization'::text AS slug,
        'Understand repeatable MySQL provisioning, instance cloning, configuration templates, environment separation, identity management and standardized deployment controls.'::text AS summary,
        'advanced'::text AS difficulty,
        70 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. Repeatable MySQL provisioning','body','Repeatable provisioning creates MySQL instances using documented and controlled procedures. Standardization reduces configuration drift, improves reliability and makes deployments easier to audit. Define a baseline for software version, storage, security, networking, logging and monitoring.'),
            jsonb_build_object('type','concept','title','2. Provisioning versus cloning','body','Provisioning creates a new database instance from approved installation and configuration procedures. Cloning creates a new environment using an existing source or prepared backup. Both approaches require validation of identity, credentials, network access and environment-specific settings.'),
            jsonb_build_object('type','concept','title','3. Common cloning methods','body','MySQL environments can be reproduced using logical exports, physical backups, supported cloning workflows or infrastructure images. Choose the method based on dataset size, downtime, compatibility, recovery objectives and security requirements.'),
            jsonb_build_object('type','concept','title','4. Logical cloning','body','Logical cloning exports database objects and data into SQL or another supported logical representation. It offers flexibility across compatible environments but can require significant time and temporary storage for large datasets. Validate routines, triggers, events, users and grants as part of the process.'),
            jsonb_build_object('type','command','title','5. Example logical export','body','mysqldump --single-transaction --routines --triggers --events --databases appdb > appdb.sql','note','Example for a transactional InnoDB workload. Review privileges, consistency requirements, MySQL version compatibility and output security before use.'),
            jsonb_build_object('type','concept','title','6. Physical cloning considerations','body','Physical backups copy database files or use supported physical backup tooling. They can be efficient for large databases but require compatible backup and restore procedures. Never copy active InnoDB files as an ordinary filesystem copy without a supported consistency method.'),
            jsonb_build_object('type','concept','title','7. Instance identity after cloning','body','A cloned instance must receive the correct environment identity. Review server_id, hostname, port, replication configuration, binary log settings, monitoring labels and application endpoints. Prevent a clone from accidentally joining production replication or receiving production traffic.'),
            jsonb_build_object('type','command','title','8. Validate cloned instance identity','body','SELECT @@hostname, @@port, @@server_id, @@server_uuid, @@datadir, @@read_only, @@super_read_only;','note','Review values against the intended environment. Variable availability and read-only behavior depend on version and configuration.'),
            jsonb_build_object('type','concept','title','9. Environment separation','body','Development, testing, staging and production environments should have distinct identities, access controls and network boundaries. Avoid reusing production credentials in lower environments. Ensure cloned data is protected and masked when required by privacy or compliance policies.'),
            jsonb_build_object('type','concept','title','10. Configuration templates','body','Use version-controlled configuration templates with environment-specific parameters. Keep secrets outside source control and inject them through approved secret-management mechanisms. Document template ownership, review processes and supported MySQL versions.'),
            jsonb_build_object('type','concept','title','11. Secrets and credential handling','body','Passwords, private keys and connection credentials must not be embedded in public configuration repositories or deployment logs. Use a managed secret store or approved secure deployment mechanism. Rotate credentials when an environment is cloned or ownership changes.'),
            jsonb_build_object('type','concept','title','12. Standardized database accounts','body','Define consistent account naming, authentication, host restrictions and least-privilege grants. Application accounts should be separate from administrative accounts. Validate that cloned environments do not retain unnecessary production access.'),
            jsonb_build_object('type','concept','title','13. Post-cloning cleanup','body','Review scheduled events, replication channels, monitoring agents, backup destinations, application integrations and external endpoints. Disable or redirect tasks that must not execute in the cloned environment. Verify that no production notification or data export is triggered unintentionally.'),
            jsonb_build_object('type','command','title','14. Inspect replication and scheduled events','body','SHOW REPLICA STATUS; SHOW EVENTS FROM appdb;','note','SHOW REPLICA STATUS behavior and output depend on version and replication topology. Use the appropriate version-supported syntax. Inspect scheduled events before enabling the cloned environment.'),
            jsonb_build_object('type','concept','title','15. Deployment validation and audit trail','body','Every deployment should record source version, destination identity, configuration version, backup or clone reference, operator, execution time, validation results and rollback plan. This provides traceability and supports incident investigation.'),
            jsonb_build_object('type','troubleshooting','title','16. Cloned instance behaves like production','symptoms','A test or staging clone sends production alerts, connects to production systems or participates in production replication.','diagnosis','Inspect server identity, replication configuration, scheduled events, monitoring labels, application endpoints and credentials. Review deployment logs and inherited configuration.','resolution','Isolate the clone, correct environment-specific identity and endpoints, remove unauthorized production connectivity and validate all background tasks before opening access.'),
            jsonb_build_object('type','exercise','title','17. Exercise: design a standardized cloning process','body','Design a controlled workflow to create a staging MySQL instance from production data. Include backup consistency, data protection, environment identity, credentials, replication isolation, scheduled events, monitoring, application endpoints, validation and rollback.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What is the difference between provisioning and cloning? 2. When would you choose logical versus physical cloning? 3. Which identity settings must be reviewed after cloning? 4. Why should production credentials not be reused in staging? 5. What risks arise from scheduled events and replication after cloning? 6. How do you make provisioning repeatable and auditable?')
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
      AND lm.title = 'Installation and Configuration'
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Production Installation Readiness and Deployment Runbooks'::text AS title,
        'mysql-production-installation-readiness-deployment-runbooks'::text AS slug,
        'Learn to prepare MySQL production deployments using readiness gates, change plans, operational runbooks, rollback procedures, validation and handover documentation.'::text AS summary,
        'advanced'::text AS difficulty,
        75 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. Production deployment readiness','body','Production deployment readiness is the final assessment that a MySQL instance meets technical, security, operational and business requirements. A successful installation alone is insufficient. The DBA must establish evidence that the service is supportable and recoverable.'),
            jsonb_build_object('type','concept','title','2. Deployment scope and ownership','body','Document the purpose of the instance, application owners, database owners, support teams, environment classification, business criticality and deployment scope. Identify who approves changes and who is responsible for operational support after handover.'),
            jsonb_build_object('type','concept','title','3. Pre-deployment technical checks','body','Verify the approved MySQL version, package source, operating system compatibility, configuration baseline, storage layout, network access, account security, TLS, logging and monitoring. Resolve critical deviations before production deployment.'),
            jsonb_build_object('type','concept','title','4. Capacity and resource readiness','body','Validate CPU, memory, storage capacity, IOPS expectations, connection limits and growth assumptions. Consider workload peaks, maintenance operations, temporary storage, binary logs and backup requirements. Ensure adequate headroom rather than sizing only for initial data volume.'),
            jsonb_build_object('type','concept','title','5. Security readiness gate','body','Confirm least-privilege accounts, protected administrative access, TLS policy, certificate validity, firewall restrictions, secret handling, audit requirements and operating-system permissions. Verify that default or temporary credentials have been replaced through approved procedures.'),
            jsonb_build_object('type','concept','title','6. Backup and recovery readiness','body','A production deployment requires a defined backup strategy, retention policy, backup destination, encryption, monitoring and recovery ownership. Validate that a restore procedure is documented and tested. A successful backup job alone does not prove recoverability.'),
            jsonb_build_object('type','concept','title','7. Monitoring and alert readiness','body','Confirm monitoring of availability, connections, CPU, memory, storage, error logs, replication where applicable, backup completion and certificate expiration. Assign alert ownership, escalation paths and severity definitions before the service accepts production traffic.'),
            jsonb_build_object('type','command','title','8. Capture deployment validation evidence','body','SELECT VERSION(), @@hostname, @@port, @@server_id, @@datadir; SHOW GLOBAL STATUS LIKE ''Uptime''; SHOW GLOBAL STATUS LIKE ''Threads_connected'';','note','Record the output as part of the deployment evidence. Do not publish sensitive infrastructure details outside approved channels.'),
            jsonb_build_object('type','concept','title','9. Change management and approvals','body','The deployment change record should include scope, implementation steps, expected impact, maintenance window, dependencies, approvals, validation criteria, communication plan and rollback conditions. Changes should be traceable to an authorized request.'),
            jsonb_build_object('type','concept','title','10. Deployment execution runbook','body','A runbook provides ordered implementation steps, responsible roles, required access, expected results and decision points. It should include prechecks, deployment actions, configuration validation, service startup, connectivity testing and final approval.'),
            jsonb_build_object('type','concept','title','11. Rollback planning','body','Define rollback triggers and a tested recovery approach before deployment. Depending on the change, rollback may involve restoring prior configuration, reverting application connectivity or rebuilding an instance from a verified backup. Never assume that reversing a configuration change reverses data changes.'),
            jsonb_build_object('type','concept','title','12. Post-deployment validation','body','Validate service availability, application connectivity, authentication, expected configuration values, TLS encryption, logging, monitoring, storage health and backup coverage. Observe the workload after deployment and compare behavior with expected baselines.'),
            jsonb_build_object('type','concept','title','13. Documentation and operational handover','body','Provide the support team with instance inventory, architecture, connection endpoints, account ownership, backup and restore procedures, monitoring dashboards, alert escalation, maintenance windows and known limitations. Keep secrets in approved secret-management systems rather than runbooks.'),
            jsonb_build_object('type','concept','title','14. Service acceptance criteria','body','Define measurable acceptance criteria such as successful connection tests, approved security checks, healthy monitoring, validated backups, acceptable resource utilization and documented operational ownership. Record any accepted risks with an owner and review date.'),
            jsonb_build_object('type','troubleshooting','title','15. Deployment fails readiness review','symptoms','The installation is technically available but one or more production readiness checks fail.','diagnosis','Classify the failed gate: security, capacity, connectivity, backup, monitoring, configuration, documentation or ownership. Identify whether the issue blocks production traffic or can be accepted through formal risk approval.','resolution','Correct blocking issues, repeat the affected validation and record evidence. Do not bypass mandatory security or recovery controls to meet a deployment deadline.'),
            jsonb_build_object('type','troubleshooting','title','16. Post-deployment application connection failure','symptoms','The MySQL service starts successfully, but the application cannot establish a stable connection after deployment.','diagnosis','Check DNS, endpoints, firewall rules, TLS certificate identity, account host restrictions, authentication compatibility, connection limits and application connection settings. Compare with the approved deployment record.','resolution','Correct the confirmed connectivity issue, validate using the application connection path and monitor connection stability. Invoke the approved rollback plan if acceptance criteria cannot be met.'),
            jsonb_build_object('type','exercise','title','17. Exercise: create a production deployment runbook','body','Prepare a complete MySQL production deployment runbook. Include approvals, prechecks, installation, configuration, identity, security, TLS, capacity, backup validation, monitoring, execution steps, rollback triggers, acceptance criteria and operational handover.'),
            jsonb_build_object('type','interview','title','18. Senior DBA interview questions','body','1. What are your production readiness gates for a new MySQL instance? 2. How do you prove backup recoverability? 3. What should a deployment rollback plan contain? 4. How do you define measurable service acceptance criteria? 5. What evidence belongs in a change record? 6. How do you hand over a new database service to operations?')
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
