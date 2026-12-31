WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Backup and Recovery Architecture: Complete Fundamentals'::text AS title,
        'mysql-backup-recovery-architecture-complete-fundamentals'::text AS slug,
        'Understand MySQL backup architecture, recovery objectives, backup strategies, consistency, restore planning and production DBA responsibilities.'::text AS summary,
        'intermediate'::text AS difficulty,
        90::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'heading', '1. Introduction to MySQL backup and recovery',
                'body', 'Backup and recovery are essential DBA responsibilities. A backup provides a recoverable copy of database information, while recovery restores database availability and data to an acceptable point. A production backup strategy must address hardware failure, accidental deletion, corruption, security incidents and infrastructure disasters.'
            ),
            jsonb_build_object(
                'heading', '2. Why database backups are necessary',
                'body', 'Databases can lose data because of disk failure, operating-system problems, human error, software defects, malicious activity or incorrect application changes. Replication and high availability improve availability but do not replace independent backups because unwanted changes can propagate to replicas.'
            ),
            jsonb_build_object(
                'heading', '3. Understanding backup types',
                'body', 'Common backup approaches include physical backups, logical backups, full backups and incremental backups. Physical backups capture database files or storage structures. Logical backups export database objects and data as SQL or another logical representation. Each approach has different performance, portability and recovery characteristics.'
            ),
            jsonb_build_object(
                'heading', '4. Physical backup architecture',
                'body', 'Physical backups copy database files, tablespaces and other required storage structures. They are often suitable for large databases because they avoid converting every row into SQL statements. The backup method must preserve consistency and include the files and metadata required for recovery.'
            ),
            jsonb_build_object(
                'heading', '5. Logical backup architecture',
                'body', 'Logical backups export schemas, tables, routines and data into a logical format. The mysqldump utility is a common example. Logical backups can support selective restoration and migration between compatible environments, but large exports may take longer to create and restore.'
            ),
            jsonb_build_object(
                'heading', '6. Full, incremental and differential concepts',
                'body', 'A full backup captures the selected data set. An incremental backup captures changes since a previous backup, while a differential backup captures changes since a baseline full backup. Native MySQL backup tools and third-party products implement these concepts differently, so understand the specific tool behavior.'
            ),
            jsonb_build_object(
                'heading', '7. Hot, warm and cold backups',
                'body', 'A hot backup is performed while the database remains available for normal operations. A cold backup requires the database to be stopped. Warm backup methods may require restrictions or coordination while the database is running. The chosen method depends on workload, consistency requirements and available tools.'
            ),
            jsonb_build_object(
                'heading', '8. Backup consistency and transactions',
                'body', 'A consistent backup represents a database state that can be restored without transaction inconsistencies. For transactional InnoDB tables, logical backup tools can use transaction-consistent snapshots where supported. Nontransactional tables and concurrent schema changes may require additional coordination.'
            ),
            jsonb_build_object(
                'heading', '9. Understanding RPO',
                'body', 'Recovery Point Objective (RPO) defines the maximum acceptable amount of data loss measured in time. An RPO of 15 minutes means the organization aims to recover to a point no more than 15 minutes before the incident. Backup frequency and binary log retention influence achievable recovery points.'
            ),
            jsonb_build_object(
                'heading', '10. Understanding RTO',
                'body', 'Recovery Time Objective (RTO) defines the maximum acceptable time to restore service after an incident. It includes detection, decision-making, infrastructure provisioning, restoration, validation and application reconnection. A backup that takes too long to restore may not satisfy the required RTO.'
            ),
            jsonb_build_object(
                'heading', '11. MySQL binary logs and point-in-time recovery',
                'body', 'Binary logs record database changes and can support point-in-time recovery when combined with a suitable backup. A recovery process restores a backup and then replays relevant binary log events up to the desired recovery position or timestamp. Binary log availability and retention are therefore critical.'
            ),
            jsonb_build_object(
                'heading', '12. Backup storage architecture',
                'body', 'Store backups independently from the primary database failure domain. Options include separate storage systems, protected object storage and off-site locations. Apply encryption, access controls, retention policies and monitoring. A backup stored only on the database server is vulnerable to the same infrastructure failure.'
            ),
            jsonb_build_object(
                'heading', '13. Backup retention and lifecycle',
                'body', 'Define how frequently backups are created, how long they are retained and when older copies are archived or deleted. Retention must meet operational, regulatory and business requirements. Include binary logs and encryption keys in the recovery lifecycle design.'
            ),
            jsonb_build_object(
                'heading', '14. Backup verification and restore testing',
                'body', 'A successful backup job does not prove that recovery will work. Validate backup completion, file integrity and required metadata. Perform regular restoration tests in an isolated environment and verify database consistency, application access and expected recovery duration.'
            ),
            jsonb_build_object(
                'heading', '15. MySQL backup tools overview',
                'body', 'MySQL environments commonly use mysqldump for logical exports and MySQL Enterprise Backup or compatible third-party physical backup tools for physical protection. Tool capabilities, licensing and supported versions differ. Select a tool based on database size, consistency requirements, RPO, RTO and operational constraints.'
            ),
            jsonb_build_object(
                'heading', '16. Backup security considerations',
                'body', 'Backups often contain the same sensitive information as production databases. Protect them with encryption, restricted identities, secure transfer and controlled access. Avoid embedding passwords in command history or scripts. Protect encryption keys separately and ensure authorized recovery teams can access them when needed.'
            ),
            jsonb_build_object(
                'heading', '17. Common backup and recovery failures',
                'body', 'Common failures include incomplete backups, insufficient storage, missing binary logs, corrupted files, incompatible server versions, missing encryption keys and untested restoration procedures. Monitor backup jobs and investigate warnings rather than relying only on process exit status.'
            ),
            jsonb_build_object(
                'heading', '18. DBA backup and recovery planning checklist',
                'body', 'Document database scope, backup type, schedule, storage location, encryption, retention, RPO, RTO and responsible owners. Include binary log protection, restore procedures and escalation contacts. Test restoration regularly and record measured recovery time and recovered data position.'
            )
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Logical Backups with mysqldump and MySQL Shell'::text AS title,
        'mysql-logical-backups-mysqldump-mysql-shell'::text AS slug,
        'A production-focused guide to logical backup tools, consistency, options, validation and operational limitations.'::text AS summary,
        90::integer AS estimated_minutes,
        'intermediate'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Logical Backup Fundamentals','body','A logical backup exports database objects and data as SQL statements or structured dump files. It is portable across compatible MySQL environments and useful for selective recovery, migrations and auditing.'),
            jsonb_build_object('heading','2. mysqldump Architecture','body','mysqldump is the standard command-line logical backup utility distributed with MySQL. It connects to a running server, reads metadata and data, and writes SQL statements that can recreate the selected objects.'),
            jsonb_build_object('heading','3. Basic Database Backup','body','Example: mysqldump -u backup_user -p --databases appdb > appdb.sql. The --databases option includes CREATE DATABASE and USE statements. Protect the output because it may contain sensitive business data.'),
            jsonb_build_object('heading','4. Consistent InnoDB Backups','body','For transactional InnoDB tables, --single-transaction creates a consistent snapshot without locking every table for the entire dump. Avoid concurrent DDL operations during the dump because schema changes can affect consistency.'),
            jsonb_build_object('heading','5. Important Backup Options','body','Common options include --single-transaction, --quick, --routines, --events, --triggers and --hex-blob. Review the installed version documentation before selecting options for production.'),
            jsonb_build_object('heading','6. Large Database Export','body','Example: mysqldump -u backup_user -p --single-transaction --quick --routines --events --triggers appdb > appdb.sql. --quick streams rows instead of buffering the complete result in client memory.'),
            jsonb_build_object('heading','7. Schema-Only and Data-Only Backups','body','Use --no-data for schema-only exports and --no-create-info for data-only exports. These modes support selective migrations and controlled restoration workflows.'),
            jsonb_build_object('heading','8. Multiple Database Backups','body','Use --databases db1 db2 to export selected databases. Use --all-databases only when the operational requirement genuinely calls for a complete logical server export.'),
            jsonb_build_object('heading','9. MySQL Shell Dump Utilities','body','MySQL Shell provides modern parallel dump utilities such as util.dumpInstance(), util.dumpSchemas() and util.dumpTables(). These utilities support chunking and parallelism for suitable environments.'),
            jsonb_build_object('heading','10. MySQL Shell Example','body','Example: mysqlsh backup_user@dbhost:3306 -- util.dumpSchemas(["appdb"], "/backup/appdb", {threads: 4}). Review authentication, permissions, compatibility and output requirements before production use.'),
            jsonb_build_object('heading','11. mysqlpump Version Considerations','body','mysqlpump was deprecated in MySQL 8.0.34 and removed in MySQL 8.4. Prefer mysqldump or MySQL Shell dump utilities for current deployments, based on workload and compatibility requirements.'),
            jsonb_build_object('heading','12. Backup Privileges','body','Create a dedicated backup account with only the privileges required by the selected dump method and objects. Requirements vary by MySQL version and options, and may include SELECT, SHOW VIEW, TRIGGER, EVENT and metadata-related privileges.'),
            jsonb_build_object('heading','13. Backup Output and Compression','body','Logical dumps can be compressed using tools such as gzip. Example: mysqldump -u backup_user -p --single-transaction appdb | gzip > appdb.sql.gz. Monitor exit status and pipeline failures rather than assuming a file means success.'),
            jsonb_build_object('heading','14. Backup Validation','body','Check the command exit code, file existence, file size, compression integrity and expected database objects. The strongest validation is a test restore into an isolated MySQL environment followed by application-level checks.'),
            jsonb_build_object('heading','15. Logical Backup Limitations','body','Logical exports can be slower and larger in processing time than physical backups for very large databases. They consume source resources and restoration may take significant time. Plan according to database size and recovery objectives.'),
            jsonb_build_object('heading','16. Production Troubleshooting','body','Investigate access denied errors, lost connections, disk exhaustion, insufficient privileges, long-running exports and inconsistent snapshots. Capture logs and command exit codes for diagnosis.'),
            jsonb_build_object('heading','17. DBA Production Checklist','body','Document backup scope, tool version, command options, credentials handling, output destination, encryption, retention, monitoring, restore testing and ownership. Never store passwords directly in scripts or command history.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','Create a logical backup of a non-production InnoDB database using mysqldump with --single-transaction and --quick. Validate the output, restore it into an isolated test instance, compare object counts and record the elapsed backup and restore times.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Physical Backup Architecture and Enterprise Backup Alternatives'::text AS title,
        'mysql-physical-backup-architecture-enterprise-backup-alternatives'::text AS slug,
        'Understand physical MySQL backups, InnoDB files, hot backup technologies, backup consistency, preparation and restoration.'::text AS summary,
        100::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Physical Backup Fundamentals','body','A physical backup copies database files and storage structures rather than exporting SQL statements. It is generally suited to large databases where faster backup and restoration are important.'),
            jsonb_build_object('heading','2. MySQL Physical Storage Components','body','A physical backup may include InnoDB tablespace files, redo-related files, undo data, system tablespace information and other files required by the selected backup method. The exact file set depends on the MySQL version and configuration.'),
            jsonb_build_object('heading','3. InnoDB Consistency Requirements','body','Copying database files while MySQL is running requires a backup-aware mechanism. A simple operating-system file copy of active InnoDB files is not automatically a consistent backup.'),
            jsonb_build_object('heading','4. MySQL Enterprise Backup','body','MySQL Enterprise Backup is Oracle commercial backup software designed for MySQL physical backup and recovery. It supports capabilities such as hot backups and incremental backup workflows, subject to product version and licensing.'),
            jsonb_build_object('heading','5. Backup Alternatives','body','Alternatives include Percona XtraBackup for supported MySQL and Percona Server versions, managed database backup services, storage snapshots coordinated with database consistency procedures, and carefully designed filesystem-level methods.'),
            jsonb_build_object('heading','6. Percona XtraBackup Overview','body','Percona XtraBackup is an open-source physical backup solution. It supports hot backups for compatible InnoDB environments. Always check the exact compatibility matrix for server version, backup tool version and storage configuration.'),
            jsonb_build_object('heading','7. Full Physical Backup','body','A full physical backup captures the required database files for a complete recovery baseline. It should include metadata describing server version, backup timestamp, configuration and required recovery procedures.'),
            jsonb_build_object('heading','8. Incremental Physical Backup','body','Incremental physical backups capture changes since a previous backup baseline or incremental backup. They can reduce backup storage and transfer requirements but require a valid chain and correct preparation order.'),
            jsonb_build_object('heading','9. Backup Preparation','body','Some physical backup tools require a prepare phase. This applies logged changes to copied data files so that the backup reaches a consistent recovery state before restoration. Follow the tool-specific documented sequence.'),
            jsonb_build_object('heading','10. Redo Log Handling','body','InnoDB redo information is essential to crash recovery and backup consistency. Backup tools coordinate redo capture and application according to their implementation. Do not manually remove or modify required redo files.'),
            jsonb_build_object('heading','11. Physical Backup Restoration','body','A typical physical restore requires preparing the backup, stopping the target server, preserving existing files, restoring the backup files with correct ownership and permissions, and starting MySQL with compatible configuration.'),
            jsonb_build_object('heading','12. Version and Platform Compatibility','body','Physical backups are sensitive to server version, page size, encryption configuration, storage engine, operating system and backup utility compatibility. Cross-version restoration may require an upgrade or migration procedure rather than direct file copying.'),
            jsonb_build_object('heading','13. Encryption and Key Management','body','Encrypted InnoDB tablespaces require access to the relevant key management configuration and keys during recovery. A backup that lacks required encryption keys or keyring recovery procedures may be unusable.'),
            jsonb_build_object('heading','14. Physical Backup Performance','body','Backup throughput depends on storage bandwidth, database activity, compression, encryption, parallelism and network transfer. Monitor source latency and I/O pressure while backups run.'),
            jsonb_build_object('heading','15. Snapshot-Based Backups','body','Storage snapshots can provide fast backup creation, but database consistency must be addressed. Use documented database-aware snapshot coordination or quiescing procedures appropriate to the platform.'),
            jsonb_build_object('heading','16. Common Physical Backup Failures','body','Typical failures include insufficient disk space, incompatible utility versions, missing encryption keys, interrupted backup processes, incomplete incremental chains, incorrect file permissions and failed prepare operations.'),
            jsonb_build_object('heading','17. DBA Validation Checklist','body','Record backup tool and server versions, backup type, start and end times, backup size, exit status, encryption status, incremental dependencies and successful restore-test evidence.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','In a non-production MySQL environment, compare a logical backup with a compatible physical backup. Document backup duration, output size, source workload impact, preparation steps and restoration results. Never experiment with physical restore procedures on production data.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL InnoDB Consistent Backups, Transactions and Locking'::text AS title,
        'mysql-innodb-consistent-backups-transactions-locking'::text AS slug,
        'Learn how InnoDB transaction snapshots, MVCC, metadata locks and concurrent DDL affect reliable MySQL backups.'::text AS summary,
        95::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Backup Consistency Fundamentals','body','A consistent backup represents a database state that can be recovered without contradictory or partially captured transactional changes. Consistency requirements depend on storage engines, backup method and workload.'),
            jsonb_build_object('heading','2. InnoDB Transaction Model','body','InnoDB uses transactions to provide atomicity and isolation. A backup process must account for transactions that are active while data is being captured.'),
            jsonb_build_object('heading','3. MVCC and Read Views','body','Multi-Version Concurrency Control allows consistent reads to observe an appropriate version of rows. A transaction snapshot can provide a stable logical view while concurrent transactions continue.'),
            jsonb_build_object('heading','4. Single Transaction Backup','body','For InnoDB tables, mysqldump --single-transaction starts a consistent transactional snapshot. It avoids long-duration table read locks for the data dump, but does not make concurrent schema changes safe.'),
            jsonb_build_object('heading','5. Repeatable Read Isolation','body','The consistent snapshot used by InnoDB depends on transaction isolation behavior. Understand how the backup client establishes its transaction and snapshot before relying on it for production exports.'),
            jsonb_build_object('heading','6. Active Transaction Considerations','body','Long-running transactions can retain old row versions and increase undo history. A long-running backup snapshot may delay purge of obsolete row versions and increase undo tablespace pressure.'),
            jsonb_build_object('heading','7. Metadata Locks','body','MySQL metadata locks protect object definitions while statements use database objects. DDL operations such as ALTER TABLE or DROP TABLE can conflict with backup activity and may block or invalidate the intended backup workflow.'),
            jsonb_build_object('heading','8. DDL During Logical Backup','body','Avoid concurrent DDL during a --single-transaction dump. Changes to table definitions while the dump is running can cause errors or inconsistent results. Coordinate schema deployments with backup windows.'),
            jsonb_build_object('heading','9. Non-Transactional Tables','body','A transactional snapshot does not guarantee consistency for non-transactional storage engines such as MyISAM. These tables may require locking or another engine-specific consistency strategy.'),
            jsonb_build_object('heading','10. Locking Backup Alternatives','body','The mysqldump --lock-tables option requests table locks, while --lock-all-tables uses a global read lock. These approaches can block writes and should be evaluated carefully against application availability requirements.'),
            jsonb_build_object('heading','11. Global Read Lock','body','A global read lock can provide a coordinated read-only point for certain backup workflows, but it can affect writes and operational activity. Use it only with a documented impact assessment and controlled duration.'),
            jsonb_build_object('heading','12. Replication-Aware Backups','body','A backup taken from a replica may reduce workload on the primary, but replication lag and consistency must be evaluated. Record the relevant source binary log or GTID position when the backup will be used to build another replica.'),
            jsonb_build_object('heading','13. Backup Snapshot and Binary Logs','body','A consistent data snapshot and the corresponding binary log position can support point-in-time recovery. Capture the correct coordinates or GTID state using the backup tool procedure rather than guessing from timestamps.'),
            jsonb_build_object('heading','14. Monitoring Backup Impact','body','Monitor transaction duration, history list length, undo tablespace growth, metadata lock waits, replication lag, disk I/O and application latency while long backups run.'),
            jsonb_build_object('heading','15. Diagnosing Backup Blocking','body','Investigate performance_schema metadata lock information, process list activity and transaction details when DDL or application sessions are blocked. Identify the backup session and its transaction age before taking action.'),
            jsonb_build_object('heading','16. Production Backup Coordination','body','Coordinate backups with schema deployments, bulk data changes and maintenance windows. Define whether the backup is allowed to run during migrations and establish escalation procedures for excessive impact.'),
            jsonb_build_object('heading','17. DBA Consistency Checklist','body','Confirm storage engines, isolation behavior, snapshot creation, DDL restrictions, active transaction impact, replication position requirements, non-transactional tables and successful restore validation.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','In a test environment, run a mysqldump --single-transaction backup while ordinary InnoDB writes continue. Separately test a controlled DDL operation in a disposable environment, observe its interaction with the backup and document the result.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Binary Log Backup, Retention and Recovery Architecture'::text AS title,
        'mysql-binary-log-backup-retention-recovery-architecture'::text AS slug,
        'Master binary log protection, retention, GTID awareness, backup coordination and production recovery readiness.'::text AS summary,
        100::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Binary Log Fundamentals','body','The MySQL binary log records database changes and selected statements for replication and point-in-time recovery. It complements a full backup by preserving changes made after the backup snapshot.'),
            jsonb_build_object('heading','2. Binary Log Configuration','body','Binary logging is enabled through server configuration. Review log_bin, server_id, binlog_format and related settings. Configuration names and supported values can vary by MySQL release.'),
            jsonb_build_object('heading','3. Binary Log File Management','body','Binary logs are stored as a sequence of files identified by names and positions. The binary log index tracks the files managed by the server. Protect both the log files and the metadata needed to interpret them.'),
            jsonb_build_object('heading','4. Inspecting Binary Log Status','body','On supported releases, use SHOW BINARY LOG STATUS to inspect the current binary log coordinates. Older MySQL releases commonly use SHOW MASTER STATUS. Check the installed version documentation before using either command.'),
            jsonb_build_object('heading','5. Listing Binary Logs','body','Use SHOW BINARY LOGS to list binary log files known to the server. Review file sizes and retention requirements before removing or expiring logs.'),
            jsonb_build_object('heading','6. Binary Log Events','body','mysqlbinlog reads binary log events and can display or convert them into SQL statements. Use it to investigate changes, prepare recovery streams and identify relevant event positions.'),
            jsonb_build_object('heading','7. Backing Up Binary Logs','body','Binary logs must be copied or archived safely before they expire if they are required for recovery. Use a coordinated backup process that captures complete files and records file names, checksums and relevant positions.'),
            jsonb_build_object('heading','8. Remote Binary Log Collection','body','A remote archive process can collect binary logs from the database host and transfer them to protected storage. Monitor transfer completion, file integrity, ordering and retention at the destination.'),
            jsonb_build_object('heading','9. Binary Log Retention','body','Retention must cover the required point-in-time recovery window and replication needs. Configure binlog_expire_logs_seconds where supported, and avoid relying on default expiry behavior without an explicit recovery policy.'),
            jsonb_build_object('heading','10. Purging Binary Logs Safely','body','Use PURGE BINARY LOGS only after verifying that required logs are safely archived and no replica still needs them. Never manually delete active binary log files from the filesystem.'),
            jsonb_build_object('heading','11. GTID and Binary Log Recovery','body','Global Transaction Identifiers identify transactions independently of file and position coordinates. GTID-aware backup records simplify replication provisioning and recovery, but require consistent GTID state handling.'),
            jsonb_build_object('heading','12. Binary Log and Full Backup Coordination','body','A recoverable backup set combines a consistent data backup with the corresponding binary log position or GTID information and all subsequent required binary logs.'),
            jsonb_build_object('heading','13. Binary Log Encryption and Security','body','Binary logs can contain sensitive data. Protect them with filesystem permissions, encrypted storage and secure transfer. Review binary log encryption capabilities for the exact MySQL version and deployment.'),
            jsonb_build_object('heading','14. Monitoring Binary Log Growth','body','Monitor binary log disk consumption, generation rate, archive delay, expiry settings and replica consumption. Sudden growth can indicate workload changes or retention misconfiguration.'),
            jsonb_build_object('heading','15. Binary Log Backup Failures','body','Common failures include incomplete file transfers, disk exhaustion, permission errors, missing log sequences, incorrect retention and corrupted archives. Validate each archived file before marking it protected.'),
            jsonb_build_object('heading','16. Production Recovery Risks','body','A full backup without the required subsequent binary logs cannot provide the intended recovery point. Missing logs, incorrect coordinates or unavailable decryption keys can prevent successful point-in-time recovery.'),
            jsonb_build_object('heading','17. DBA Operational Checklist','body','Document binary log configuration, archive destination, transfer monitoring, retention period, replica dependencies, GTID or file-position metadata, encryption and periodic recovery tests.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','In a non-production MySQL environment, create a full backup, record its binary log position or GTID state, generate test transactions and archive the required binary logs. Verify that the archived sequence is complete and usable for a recovery exercise.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Full and Incremental Backup Strategies'::text AS title,
        'mysql-full-and-incremental-backup-strategies'::text AS slug,
        'Design efficient full, incremental and differential-style backup strategies for MySQL production environments.'::text AS summary,
        100::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Backup Strategy Fundamentals','body','A backup strategy defines what data is protected, how frequently backups run, where they are stored and how recovery is performed. It must satisfy business recovery objectives rather than simply produce backup files.'),
            jsonb_build_object('heading','2. Full Backup','body','A full backup captures the selected database state as a recovery baseline. It may be logical or physical. Full backups simplify recovery but can require substantial storage, I/O and execution time.'),
            jsonb_build_object('heading','3. Incremental Backup','body','An incremental backup captures changes since a previous backup baseline or incremental backup. It reduces repeated data copying but introduces dependencies between backup sets.'),
            jsonb_build_object('heading','4. Differential Backup Concept','body','A differential backup captures changes since the last full backup. It can simplify recovery compared with a long incremental chain, but its size generally increases as changes accumulate. Tool support and terminology vary.'),
            jsonb_build_object('heading','5. MySQL Logical Backup Patterns','body','mysqldump can create logical exports, but it does not provide a native block-level incremental backup chain. Logical change capture and binary log archiving can complement periodic logical full backups.'),
            jsonb_build_object('heading','6. Physical Incremental Backup Patterns','body','Physical backup products such as MySQL Enterprise Backup and compatible Percona XtraBackup versions support incremental workflows. Confirm tool-specific baseline, LSN tracking and preparation requirements.'),
            jsonb_build_object('heading','7. Backup Chain Dependencies','body','An incremental recovery may require the full backup and every required incremental backup in the correct order. Missing or corrupted chain members can make the final recovery unusable.'),
            jsonb_build_object('heading','8. Backup Frequency Design','body','Choose full and incremental frequencies according to database change rate, recovery point objective, storage capacity, backup duration and restore performance. Validate the design through timed recovery exercises.'),
            jsonb_build_object('heading','9. Binary Logs as Change History','body','Binary logs preserve database changes after a backup point and can support point-in-time recovery. They are not a replacement for a complete base backup because they depend on a recoverable starting state.'),
            jsonb_build_object('heading','10. Storage and Retention Planning','body','Estimate full backup size, incremental growth, binary log volume, retention duration and safety copies. Include temporary preparation space and restore staging capacity in storage calculations.'),
            jsonb_build_object('heading','11. Backup Windows and Workload Impact','body','Schedule backups with awareness of peak application traffic, storage latency, replication lag and maintenance activity. Incremental backups may reduce transferred data but can still consume significant resources.'),
            jsonb_build_object('heading','12. Backup Rotation Models','body','A rotation model defines which full and incremental copies remain available over time. Use documented retention rules and verify that deleting an old baseline will not invalidate a retained incremental chain.'),
            jsonb_build_object('heading','13. Offsite and Independent Copies','body','Keep protected backup copies outside the primary database failure domain. Use separate credentials, restricted access and immutable or offline retention where practical to reduce ransomware and operator-error risk.'),
            jsonb_build_object('heading','14. Backup Encryption and Compression','body','Compression can reduce storage and transfer requirements, while encryption protects confidentiality. Measure CPU impact and preserve all required keys and recovery metadata separately.'),
            jsonb_build_object('heading','15. Recovery Time Comparison','body','A full backup may restore directly, while incremental strategies can require several preparation or application steps. Compare total restore time, not just backup duration and backup size.'),
            jsonb_build_object('heading','16. Common Strategy Failures','body','Common problems include missing incrementals, expired binary logs, incomplete offsite copies, insufficient restore capacity, untested encryption keys and retention rules that remove required recovery dependencies.'),
            jsonb_build_object('heading','17. Production DBA Checklist','body','Document full backup frequency, incremental frequency, binary log retention, backup chain metadata, offsite copies, encryption keys, monitoring, ownership, restore tests and recovery objective compliance.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','Design a weekly full and daily incremental backup schedule for a test MySQL workload. Estimate storage requirements, identify all recovery dependencies and perform a restore test to measure actual recovery time.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Backup Automation, Scheduling and Monitoring'::text AS title,
        'mysql-backup-automation-scheduling-monitoring'::text AS slug,
        'Build reliable automated MySQL backup workflows with scheduling, monitoring, alerting, logging and failure recovery.'::text AS summary,
        95::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Backup Automation Fundamentals','body','Backup automation executes repeatable backup workflows without requiring manual intervention. A production workflow must handle execution, validation, reporting, retention and failure escalation.'),
            jsonb_build_object('heading','2. Backup Scheduling Architecture','body','Linux environments commonly use cron or systemd timers for scheduling. Containerized and cloud deployments may use orchestrators or managed scheduling services. Select a scheduler that matches the operating environment.'),
            jsonb_build_object('heading','3. Shell Script Design','body','A backup script should validate prerequisites, create a unique backup destination, execute the selected backup command, capture exit status, record timestamps and report failures. Avoid embedding passwords directly in scripts.'),
            jsonb_build_object('heading','4. Example Logical Backup Command','body','Example: mysqldump --defaults-extra-file=/secure/backup-client.cnf --single-transaction --quick --routines --events --triggers appdb > /backup/appdb.sql. Protect the option file with restrictive filesystem permissions.'),
            jsonb_build_object('heading','5. Scheduling Example','body','A cron entry such as 0 2 * * * /usr/local/sbin/mysql-backup.sh schedules a daily execution at 02:00 according to the server time zone. Confirm the scheduler environment, PATH and permissions before production deployment.'),
            jsonb_build_object('heading','6. Exit Code Handling','body','Automation must inspect the backup process exit code. A zero exit code is necessary but not sufficient: verify output completeness, expected files and successful compression or transfer operations.'),
            jsonb_build_object('heading','7. Logging and Audit Trails','body','Record backup start and finish times, hostname, instance identifier, database scope, tool version, backup type, output location, duration, size and final status. Avoid writing passwords or sensitive row data into logs.'),
            jsonb_build_object('heading','8. Backup Monitoring Metrics','body','Monitor backup success rate, duration, output size, storage consumption, archive delay, binary log retention, replication lag and last successful restore test. Establish baselines and meaningful alert thresholds.'),
            jsonb_build_object('heading','9. Failure Alerting','body','Send alerts when a backup fails, exceeds its expected duration, produces an unexpectedly small file or misses its schedule. Include enough diagnostic context for the on-call DBA without exposing credentials.'),
            jsonb_build_object('heading','10. Concurrent Backup Prevention','body','Prevent overlapping backup jobs unless the design explicitly supports them. Use lock files, scheduler concurrency controls or another reliable coordination mechanism to avoid duplicate workload and destination conflicts.'),
            jsonb_build_object('heading','11. Retention Automation','body','Automated cleanup should enforce documented retention rules and protect every backup required by an incremental chain or point-in-time recovery window. Test deletion logic before enabling it on production backup storage.'),
            jsonb_build_object('heading','12. Offsite Transfer Automation','body','Transfer completed backup artifacts to a separate failure domain. Verify transfer completion, checksums, destination capacity and access controls before considering the offsite copy protected.'),
            jsonb_build_object('heading','13. MySQL Event Scheduler Considerations','body','The MySQL Event Scheduler can execute scheduled SQL events inside the database server. It is not a general replacement for operating-system backup orchestration, external file management or robust backup tooling.'),
            jsonb_build_object('heading','14. Cloud Backup Scheduling','body','Managed MySQL services may provide automated backups and retention controls. Verify provider-specific scheduling, backup windows, export options, cross-region copies and restore limitations.'),
            jsonb_build_object('heading','15. Backup Job Troubleshooting','body','Investigate authentication failures, missing executables, scheduler environment differences, permission problems, full filesystems, network interruptions, long-running sessions and expired credentials.'),
            jsonb_build_object('heading','16. Disaster Recovery Automation','body','A mature workflow can automate restore provisioning and validation in an isolated environment. Keep destructive production recovery actions behind explicit approval and documented safeguards.'),
            jsonb_build_object('heading','17. Production Automation Checklist','body','Verify scheduling, credentials, concurrency protection, logging, exit codes, artifact validation, alerting, retention, offsite copies, capacity monitoring and periodic restore tests.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','Create a scheduled backup workflow in a non-production environment. Capture logs and exit status, validate the output, simulate a failure and confirm that an alert is generated and the failure is visible to the DBA team.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Backup Encryption, Compression and Secure Storage'::text AS title,
        'mysql-backup-encryption-compression-secure-storage'::text AS slug,
        'Protect MySQL backups using encryption, compression, key management, secure transfer, access controls and resilient storage.'::text AS summary,
        95::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Backup Security Fundamentals','body','Database backups contain valuable and potentially sensitive information. Apply confidentiality, integrity and availability controls throughout backup creation, transfer, storage, retention and restoration.'),
            jsonb_build_object('heading','2. Backup Encryption at Rest','body','Encrypt backup files and storage volumes so unauthorized users cannot read copied database information. Select encryption methods supported by the backup tool and storage platform.'),
            jsonb_build_object('heading','3. Backup Encryption in Transit','body','Use authenticated encrypted transport such as TLS or secure file-transfer mechanisms when sending backup data across networks. Verify endpoint identity and restrict transfer credentials.'),
            jsonb_build_object('heading','4. Logical Backup Encryption','body','Logical dump files can be encrypted using approved encryption utilities or encrypted storage. Ensure that temporary unencrypted files are not left behind during pipelines or failed jobs.'),
            jsonb_build_object('heading','5. Physical Backup Encryption','body','Physical backup tools may offer native encryption options or rely on encrypted destination storage. Confirm the exact feature availability and configuration for the installed tool version.'),
            jsonb_build_object('heading','6. Compression Fundamentals','body','Compression reduces backup storage requirements and network transfer volume. The benefit depends on data characteristics, compression level, CPU availability and whether the underlying files are already compressed.'),
            jsonb_build_object('heading','7. Compression Tools','body','Common external tools include gzip and other approved compression utilities. Example: mysqldump --single-transaction appdb | gzip > appdb.sql.gz. Capture pipeline exit statuses so upstream failures are not hidden.'),
            jsonb_build_object('heading','8. Compression and Performance','body','High compression levels can consume substantial CPU and extend backup duration. Benchmark realistic workloads and compare storage savings against source-system impact and recovery time.'),
            jsonb_build_object('heading','9. Key Management Architecture','body','Encryption keys must be managed separately from the protected backup data. Use a controlled key management system, documented recovery access and restricted administrative permissions.'),
            jsonb_build_object('heading','10. Key Rotation and Recovery','body','Key rotation must preserve the ability to decrypt retained backups. Document key versions, rotation dates, dependencies and recovery procedures before changing or retiring keys.'),
            jsonb_build_object('heading','11. MySQL Keyring Considerations','body','MySQL keyring components can support encryption key management for relevant MySQL features. A backup and restore design must preserve the required keyring configuration and key material securely.'),
            jsonb_build_object('heading','12. Secure Backup Storage','body','Store backups in access-controlled locations separated from the database host. Use separate identities, encryption, audit logging and protected administrative access.'),
            jsonb_build_object('heading','13. Immutable and Offline Copies','body','Immutable or offline backup copies help protect against ransomware, malicious deletion and operator mistakes. Confirm retention locks, recovery access and restore procedures before relying on these controls.'),
            jsonb_build_object('heading','14. Integrity Verification','body','Use checksums or cryptographic hashes to detect accidental corruption or unexpected modification during transfer and storage. Compare values at source and destination using a trusted process.'),
            jsonb_build_object('heading','15. Temporary Files and Credential Protection','body','Restrict permissions on temporary files, configuration files and encryption material. Avoid exposing passwords in shell history, process arguments, application logs or source control repositories.'),
            jsonb_build_object('heading','16. Secure Restore Procedures','body','Restore workflows must retrieve authorized keys, verify backup integrity, decrypt and decompress safely, and restore into an appropriately isolated environment. Avoid overwriting production data without approval.'),
            jsonb_build_object('heading','17. Production Security Checklist','body','Verify encryption at rest and in transit, key custody, rotation, compression settings, integrity checks, immutable copies, access auditing, temporary file cleanup and tested decryption procedures.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','Create a test logical backup, compress and encrypt it using approved tools, transfer it to a separate protected location, compare integrity hashes, and perform a controlled decryption and restore test.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Restore and Recovery Procedures: Logical and Physical Backups'::text AS title,
        'mysql-restore-recovery-procedures-logical-physical-backups'::text AS slug,
        'Learn structured MySQL restore procedures for logical and physical backups, validation, troubleshooting and production recovery.'::text AS summary,
        100::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Restore and Recovery Fundamentals','body','A restore copies backup data into a target MySQL environment. Recovery brings the database to a usable and consistent state, potentially by applying additional logs or recovery operations.'),
            jsonb_build_object('heading','2. Recovery Planning Before Restore','body','Identify the recovery objective, target instance, backup set, required binary logs, encryption keys, compatibility requirements and application dependencies before starting a restore.'),
            jsonb_build_object('heading','3. Logical Restore with mysql','body','A plain SQL dump can be restored with mysql -u restore_user -p appdb < appdb.sql. Review the dump for database creation statements, object dependencies and environment-specific settings before execution.'),
            jsonb_build_object('heading','4. Compressed Logical Restore','body','A gzip-compressed dump can be streamed with gzip -dc appdb.sql.gz | mysql -u restore_user -p appdb. Check pipeline exit codes and ensure the destination has sufficient capacity.'),
            jsonb_build_object('heading','5. Restoring Multiple Databases','body','A dump created with mysqldump --databases may contain CREATE DATABASE and USE statements. Confirm the intended target names and privileges before restoring into a shared environment.'),
            jsonb_build_object('heading','6. Selective Object Restoration','body','Logical backups can support selective restoration of individual databases, tables or objects when the dump format and dependencies allow it. Review routines, triggers, views and foreign-key relationships.'),
            jsonb_build_object('heading','7. Physical Restore Preparation','body','Physical backups often require a preparation phase before files can be restored. Follow the exact backup utility instructions and verify that all full and incremental backup dependencies are present.'),
            jsonb_build_object('heading','8. Physical File Restoration','body','A typical physical restore requires a stopped target server, a preserved copy of existing data, correct placement of prepared backup files and correct filesystem ownership and permissions.'),
            jsonb_build_object('heading','9. MySQL Startup After Restore','body','Start MySQL using a compatible configuration and inspect the error log. InnoDB may perform crash recovery or other initialization work before accepting connections.'),
            jsonb_build_object('heading','10. Version Compatibility','body','Validate server version, backup tool compatibility, page size, storage engine, encryption settings and platform requirements. Physical backup files are not universally interchangeable between arbitrary MySQL versions.'),
            jsonb_build_object('heading','11. User and Privilege Recovery','body','Review accounts, roles, grants and authentication configuration after restoration. Avoid unintentionally replacing destination-specific administrative accounts or environment security settings.'),
            jsonb_build_object('heading','12. Restore Validation','body','Verify expected databases, tables, indexes, routines, triggers, events, row counts and application connectivity. Check database error logs and execute representative application queries.'),
            jsonb_build_object('heading','13. Data Integrity Checks','body','Use appropriate consistency checks and application-level validation to identify missing or inconsistent records. Compare critical business totals and key relationships against trusted expectations.'),
            jsonb_build_object('heading','14. Replication After Restore','body','If the restored instance will become a replica, configure the correct source connection and replication position or GTID state. Confirm that the source and restored data represent compatible recovery points.'),
            jsonb_build_object('heading','15. Common Restore Failures','body','Common issues include insufficient disk space, missing privileges, incompatible versions, unavailable encryption keys, corrupt backup files, incorrect ownership and missing incremental dependencies.'),
            jsonb_build_object('heading','16. Production Cutover Planning','body','Plan application maintenance, traffic isolation, restore completion criteria, validation sign-off and controlled traffic reactivation. Preserve the original environment until recovery is verified and approved.'),
            jsonb_build_object('heading','17. Restore Runbook Checklist','body','Record backup identity, target instance, restore commands, required keys, preparation steps, expected duration, validation queries, rollback plan, application checks and approval responsibilities.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','Restore a logical backup into an isolated test MySQL instance. Validate database objects and application data, measure restore duration and document every issue encountered. Never test destructive restore procedures on production without an approved change plan.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Point-in-Time Recovery and Binary Log Replay'::text AS title,
        'mysql-point-in-time-recovery-binary-log-replay'::text AS slug,
        'Master MySQL point-in-time recovery using consistent backups, binary log replay, timestamps, positions and GTID-aware recovery planning.'::text AS summary,
        110::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Point-in-Time Recovery Fundamentals','body','Point-in-time recovery restores a database to a chosen state between backup creation and a later failure. It normally combines a consistent base backup with the binary logs generated after that backup.'),
            jsonb_build_object('heading','2. Recovery Prerequisites','body','Confirm a usable base backup, complete required binary logs, correct recovery metadata, compatible MySQL version, encryption keys and sufficient target storage. Missing log sequences can prevent reaching the intended recovery point.'),
            jsonb_build_object('heading','3. Recovery Timeline','body','Build a timeline containing backup start and completion, recorded binary log position or GTID state, relevant transactions and the desired recovery boundary. Distinguish server timestamps from transaction commit ordering.'),
            jsonb_build_object('heading','4. Binary Log Inspection','body','Use mysqlbinlog to inspect binary log events. Review event timestamps, positions, database context and transaction boundaries before constructing a recovery stream.'),
            jsonb_build_object('heading','5. Timestamp-Based Recovery','body','mysqlbinlog supports time filtering options such as --start-datetime and --stop-datetime. Example: mysqlbinlog --start-datetime="2026-12-30 01:00:00" --stop-datetime="2026-12-30 02:00:00" binlog.000123. Validate the timezone and exact event boundaries before replay.'),
            jsonb_build_object('heading','6. Position-Based Recovery','body','Position-based recovery uses binary log file coordinates and event positions. Options such as --start-position and --stop-position can define a replay range. Use coordinates recorded from trusted backup metadata or event inspection.'),
            jsonb_build_object('heading','7. Excluding an Erroneous Transaction','body','When a destructive transaction must be excluded, identify its exact transaction boundaries and stop replay immediately before it. Then assess later transactions and business dependencies before deciding whether replay can safely continue.'),
            jsonb_build_object('heading','8. Binary Log Replay','body','A reviewed mysqlbinlog output stream can be piped into a controlled MySQL target, for example: mysqlbinlog binlog.000123 | mysql -u recovery_user -p. Use an isolated recovery instance and verify the selected event range before execution.'),
            jsonb_build_object('heading','9. Multiple Binary Log Files','body','Replay required binary log files in their correct sequence. Check for gaps, duplicate processing and continuity across file rotations. Never assume filenames alone prove that every required event is present.'),
            jsonb_build_object('heading','10. GTID-Aware Recovery','body','GTID-based recovery identifies transactions by global transaction identifiers. Review executed and purged GTID sets, backup metadata and source history to avoid missing or duplicating transactions.'),
            jsonb_build_object('heading','11. Transaction Boundaries','body','InnoDB transactions can contain multiple row events and a commit event. Avoid cutting a recovery stream through an incomplete transaction. Inspect transaction boundaries and use a safe recovery endpoint.'),
            jsonb_build_object('heading','12. Replication and Recovery Coordinates','body','A restored instance may later be configured as a replica. Preserve the correct binary log coordinates or GTID state and confirm the source has retained all transactions required by the recovery design.'),
            jsonb_build_object('heading','13. Recovery to a Separate Instance','body','Prefer replaying logs on a separate recovery instance. This preserves the original database for investigation, validation and controlled cutover after the recovered state is approved.'),
            jsonb_build_object('heading','14. Timezone and Clock Considerations','body','Time-based filtering can be affected by timezone differences, clock settings and event timestamp interpretation. Record timezone context and prefer verified positions or transaction boundaries when timestamps are ambiguous.'),
            jsonb_build_object('heading','15. Common PITR Failures','body','Typical failures include missing binary logs, incorrect coordinates, timezone mistakes, unsupported event options, insufficient privileges, incompatible SQL modes and accidental replay beyond the intended recovery point.'),
            jsonb_build_object('heading','16. Recovery Validation','body','After replay, inspect server logs, compare critical records, verify transaction outcomes and run application-level checks. Confirm that the unwanted transaction is absent and required transactions are present.'),
            jsonb_build_object('heading','17. Production PITR Runbook','body','Document base backup identity, recovery target, log inventory, exact replay range, commands, target isolation, validation steps, approvals and cutover procedure. Require a second-person review for high-impact production recovery.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','Create a test database, take a consistent backup, generate several transactions and record binary logs. Restore the backup to an isolated instance, replay logs to a selected recovery boundary and verify the resulting data state.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Backup Failure Troubleshooting and Recovery Validation'::text AS title,
        'mysql-backup-failure-troubleshooting-recovery-validation'::text AS slug,
        'Diagnose backup failures, identify recovery risks, validate backup integrity and establish production-grade recovery testing.'::text AS summary,
        105::integer AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(
            jsonb_build_object('heading','1. Backup Failure Troubleshooting Fundamentals','body','Backup troubleshooting requires identifying the failed stage, collecting evidence, determining data-protection impact and restoring a reliable backup workflow. A backup job reporting failure must be treated as a protection incident until resolved.'),
            jsonb_build_object('heading','2. Backup Job Exit Codes','body','Inspect the backup command exit status and scheduler status. A successful process exit does not prove that the backup is complete or recoverable, so perform additional artifact and restore validation.'),
            jsonb_build_object('heading','3. MySQL Authentication Failures','body','Access denied errors can result from incorrect credentials, account host restrictions, authentication plugins or insufficient privileges. Verify the dedicated backup account and required permissions without exposing passwords.'),
            jsonb_build_object('heading','4. Disk Space and Filesystem Failures','body','Backup processes can fail when the destination filesystem reaches capacity, quotas are exceeded or temporary space is unavailable. Monitor free space, inode availability, backup growth and preparation requirements.'),
            jsonb_build_object('heading','5. Network and Connection Failures','body','Remote backup jobs may fail due to connection interruptions, firewall changes, DNS problems, TLS errors or server timeouts. Inspect client and server logs and validate connectivity independently.'),
            jsonb_build_object('heading','6. Long-Running Backup Diagnosis','body','Investigate slow storage, large transactions, source workload, lock waits, network throughput and compression overhead. Compare current execution duration with historical baselines before changing production settings.'),
            jsonb_build_object('heading','7. Incomplete Logical Backup Detection','body','A logical dump may be truncated if the process terminates early. Review exit status, file size, final output, compression integrity and expected object inventory. A file existing on disk does not prove completeness.'),
            jsonb_build_object('heading','8. Physical Backup Preparation Failures','body','Physical backup preparation can fail because of missing files, incompatible backup utility versions, damaged incremental chains or insufficient disk space. Preserve the original backup set and inspect detailed tool logs before retrying.'),
            jsonb_build_object('heading','9. Binary Log Archive Gaps','body','Missing binary logs can prevent point-in-time recovery beyond the last available transaction. Compare archived file inventories, checksums, sequence continuity and replication requirements.'),
            jsonb_build_object('heading','10. Backup Corruption Investigation','body','Investigate checksum mismatches, storage errors, incomplete transfers and damaged compressed files. Keep an untouched copy of the affected artifact for analysis and avoid modifying the only available backup.'),
            jsonb_build_object('heading','11. Encryption and Key Recovery Failures','body','An encrypted backup may be unusable if required keys, certificates or keyring configuration are unavailable. Validate key retrieval and decryption procedures as part of routine recovery testing.'),
            jsonb_build_object('heading','12. Restore Failure Diagnostics','body','Restore failures can involve insufficient privileges, incompatible versions, missing objects, unavailable storage, incorrect file ownership or SQL execution errors. Capture the exact failure point and preserve logs.'),
            jsonb_build_object('heading','13. Recovery Validation Methods','body','Validate restored databases using object counts, table checks, critical record comparisons, application queries, referential consistency and server error logs. Choose checks appropriate to the application and recovery objective.'),
            jsonb_build_object('heading','14. Automated Restore Testing','body','Automated restore testing can provision isolated environments, retrieve backups, restore them and execute validation queries. Use safeguards to prevent test automation from connecting to or overwriting production databases.'),
            jsonb_build_object('heading','15. Recovery Time and Recovery Point Measurement','body','Measure actual recovery time from restore initiation through application readiness. Measure recovery point by comparing the recovered state with the intended transaction boundary. Record results against approved RTO and RPO targets.'),
            jsonb_build_object('heading','16. Backup Incident Response','body','When protection fails, notify responsible teams, assess the remaining recovery window, preserve available backups and logs, restore the backup process and document the incident. Escalate immediately when recovery objectives are at risk.'),
            jsonb_build_object('heading','17. Production Troubleshooting Checklist','body','Review job logs, exit codes, MySQL error logs, filesystem capacity, backup inventory, checksums, binary log continuity, key availability, tool compatibility, restore evidence and outstanding recovery risks.'),
            jsonb_build_object('heading','18. Practical DBA Exercise','body','Simulate a failed backup in a non-production environment by using an invalid destination or restricted backup account. Diagnose the failure, correct the cause, rerun the backup, validate the artifact and complete an isolated restore test.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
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
      AND lm.title = 'Backup and Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Production Backup Architecture, RPO/RTO and Disaster Recovery Runbooks'::text AS title,
        'mysql-production-backup-architecture-rpo-rto-disaster-recovery-runbooks'::text AS slug,
        'Designing production-grade MySQL backup, recovery and disaster recovery strategies with measurable recovery objectives.'::text AS summary,
        'advanced'::text AS difficulty,
        120::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('heading','1. Production Backup Architecture','body','A production backup architecture combines logical backups, physical backups, binary log retention, offsite copies, encryption, monitoring and tested restoration procedures. Select methods according to database size, recovery objectives, workload and operational constraints.'),
            jsonb_build_object('heading','2. Recovery Point Objective','body','Recovery Point Objective (RPO) defines the maximum acceptable data loss measured in time. If the business RPO is five minutes, the backup and binary log protection design must preserve recoverable transactions closely enough to meet that target.'),
            jsonb_build_object('heading','3. Recovery Time Objective','body','Recovery Time Objective (RTO) defines the maximum acceptable service restoration time. Include detection, decision-making, provisioning, restore, binary log replay, validation, application reconnection and business approval when calculating actual recovery time.'),
            jsonb_build_object('heading','4. Translate Business Objectives into Technical Controls','body','Convert business RPO and RTO into measurable backup frequency, binary log shipping intervals, retention, restore throughput, standby readiness, automation and validation requirements. Obtain explicit business approval for objectives that cannot be achieved within available infrastructure.'),
            jsonb_build_object('heading','5. Full Backup Strategy','body','Schedule consistent full backups according to database size, change rate and recovery requirements. Select logical or physical backup methods based on portability, restore speed, operational overhead and compatibility. Record backup start time, end time, size, status and recovery coordinates.'),
            jsonb_build_object('heading','6. Incremental Backup Strategy','body','Where supported by the chosen physical backup product, incremental backups capture changes since an earlier backup. Maintain the complete dependency chain and test that the full backup and every required incremental can be restored in the correct sequence.'),
            jsonb_build_object('heading','7. Binary Log Protection','body','Binary logs support point-in-time recovery after a base backup. Configure suitable expiration and storage capacity, securely copy logs to independent storage, monitor shipping delays and preserve the required sequence without gaps. Confirm that binary logging and required durability settings match the recovery design.'),
            jsonb_build_object('heading','8. Backup Retention and Lifecycle','body','Define retention tiers for daily, weekly and monthly backups according to business, regulatory and operational requirements. Ensure binary log retention covers the required recovery window. Automate expiration only after confirming that retained backups and logs satisfy the recovery policy.'),
            jsonb_build_object('heading','9. Offsite and Independent Backup Copies','body','Keep protected copies outside the primary database failure domain. Consider separate accounts or administrative boundaries, immutable or object-lock storage where appropriate, restricted deletion permissions and independent credentials. A backup stored only beside the production database is not sufficient disaster protection.'),
            jsonb_build_object('heading','10. Backup Security and Encryption','body','Encrypt backup data in transit and at rest. Protect encryption keys separately from backup files, restrict access through least privilege, audit backup and restore operations, and periodically test key recovery. A backup that cannot be decrypted during a disaster is not recoverable.'),
            jsonb_build_object('heading','11. Disaster Recovery Topology','body','Choose a recovery topology such as a replica in another availability zone, a standby in another region, or a rebuild from protected backups. Replication can reduce recovery time but is not a substitute for independent backups because accidental deletion and logical corruption can replicate.'),
            jsonb_build_object('heading','12. Failover and Failback Planning','body','Document failure detection, authorization, promotion, application endpoint changes, connection handling and data consistency checks. Before failback, establish the authoritative data source, synchronize changes safely and define how the recovered primary will rejoin service. Avoid uncontrolled dual-primary writes.'),
            jsonb_build_object('heading','13. Restore Runbook','body','A restore runbook should identify the incident owner, backup location, required credentials, target infrastructure, compatible MySQL version, restore commands, binary log replay procedure, validation queries and application cutover approval. Keep instructions accessible during a production outage.'),
            jsonb_build_object('heading','14. Recovery Validation','body','Validate server startup, database availability, table accessibility, expected schemas, critical row counts, application connectivity and business transactions. Review MySQL error logs and replication status where relevant. Confirm the recovered data timestamp against the requested recovery point.'),
            jsonb_build_object('heading','15. Backup Monitoring and Alerting','body','Monitor backup completion, duration, size changes, storage capacity, binary log archival delay, retention jobs, encryption failures and restore-test results. Alert on missing backups and recovery-chain gaps rather than relying only on a successful scheduler status.'),
            jsonb_build_object('heading','16. Disaster Recovery Exercise','body','Run scheduled recovery exercises using isolated infrastructure. Measure actual restore and replay duration, data recovery point, manual intervention and application validation. Compare results with approved RPO and RTO, document gaps and assign corrective actions.'),
            jsonb_build_object('heading','17. Production Incident Scenario','body','Scenario: the production MySQL instance becomes unavailable after a regional infrastructure failure. The DBA confirms the incident, selects the approved recovery environment, identifies the latest valid base backup, restores it, replays archived binary logs to the approved recovery point, validates critical application data and obtains authorization before redirecting application traffic.'),
            jsonb_build_object('heading','18. DBA Production Checklist','body','Before declaring the design production-ready, verify documented RPO and RTO, consistent backups, protected binary logs, independent offsite copies, encryption-key recovery, access controls, retention, monitoring, tested restore procedures, disaster recovery exercises, failover and failback runbooks, and named operational ownership.')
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
    COALESCE(
        (
            SELECT MAX(l.sort_order) + 1
            FROM public.lessons l
            WHERE l.module_id = ld.module_id
        ),
        1
    ),
    true
FROM lesson_data ld
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = ld.slug
);
