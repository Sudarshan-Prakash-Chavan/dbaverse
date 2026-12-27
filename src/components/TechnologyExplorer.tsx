
import { useEffect, useState } from "react";
import {
  ArrowLeft,
  ArrowRight,
  Database,
  Server,
  Shield,
  HardDrive,
  Activity,
  Network,
  Cloud,
  Zap,
  Layers,
  RefreshCw,
  ChevronRight,
  Play,
  Pause,
  BookOpen,
  Terminal,
  Clock,
  Settings,
  Gauge,
  Lock,
  Workflow,
  CheckCircle2
} from "lucide-react";

type Topic = {
  title: string;
  detail: string;
  commands: string[];
  objectives: string[];
  operations: string[];
};

type Technology = {
  name: string;
  category: string;
  description: string;
  topics: Topic[];
};

type CloudService = {
  name: string;
  overview: string;
  responsibilities: string[];
  operations: string[];
  commands: string[];
};

type CloudProvider = {
  name: string;
  short: string;
  detail: string;
  services: CloudService[];
};

type OnPremTopic = {
  title: string;
  detail: string;
  responsibilities: string[];
  commands: string[];
};

type ArchitectureNode = {
  id: string;
  name: string;
  description: string;
  activity: string;
  icon: typeof Network;
};

const technologies: Technology[] = [
  {
    name: "PostgreSQL",
    category: "Open-source relational database",
    description:
      "Explore PostgreSQL internals, administration, performance, high availability and recovery.",
    topics: [
      {
        title: "Architecture and internals",
        detail:
          "Understand the PostgreSQL process model, postmaster, backend processes, shared memory, background workers, WAL and storage architecture.",
        commands: [
          "SELECT version();",
          "SHOW shared_buffers;",
          "SELECT * FROM pg_stat_activity;",
          "SELECT * FROM pg_stat_bgwriter;"
        ],
        objectives: [
          "Understand the PostgreSQL process architecture.",
          "Explain shared buffers and background writer responsibilities.",
          "Understand WAL and checkpoint operations.",
          "Identify active sessions and database activity."
        ],
        operations: [
          "Review active sessions and long-running queries.",
          "Monitor checkpoints and background writer activity.",
          "Review database logs and server health.",
          "Investigate unexpected backend process growth."
        ]
      },
      {
        title: "Installation and configuration",
        detail:
          "Install PostgreSQL, initialize database clusters, configure postgresql.conf, pg_hba.conf, authentication and connection settings.",
        commands: [
          "SHOW config_file;",
          "SHOW hba_file;",
          "SHOW max_connections;",
          "SHOW listen_addresses;"
        ],
        objectives: [
          "Understand PostgreSQL installation layouts.",
          "Identify configuration and authentication files.",
          "Understand connection and memory parameters.",
          "Distinguish reloadable and restart-required settings."
        ],
        operations: [
          "Validate configuration changes before deployment.",
          "Review authentication rules.",
          "Check listener and port availability.",
          "Document configuration changes."
        ]
      },
      {
        title: "Storage and vacuum",
        detail:
          "Learn heap pages, tuples, visibility maps, dead tuples, autovacuum, freezing, table bloat and tablespace management.",
        commands: [
          "VACUUM (VERBOSE, ANALYZE);",
          "SELECT relname, n_dead_tup FROM pg_stat_user_tables;",
          "SELECT pg_size_pretty(pg_database_size(current_database()));",
          "SELECT * FROM pg_tablespace;"
        ],
        objectives: [
          "Understand heap storage and page structure.",
          "Explain dead tuples and MVCC.",
          "Understand vacuum and autovacuum.",
          "Recognize transaction ID wraparound risks."
        ],
        operations: [
          "Monitor dead tuple accumulation.",
          "Review autovacuum activity.",
          "Investigate table and index bloat.",
          "Monitor database and tablespace growth."
        ]
      },
      {
        title: "Backup and recovery",
        detail:
          "Understand logical backups, physical backups, WAL archiving, point-in-time recovery, recovery targets and restore validation.",
        commands: [
          "pg_dump -Fc mydb > mydb.dump",
          "pg_restore -l mydb.dump",
          "pg_restore -d mydb mydb.dump",
          "SHOW archive_mode;"
        ],
        objectives: [
          "Compare logical and physical backup methods.",
          "Understand WAL archiving.",
          "Explain point-in-time recovery.",
          "Plan backup retention and recovery testing."
        ],
        operations: [
          "Monitor backup completion and failures.",
          "Validate backup files.",
          "Perform test restores.",
          "Verify recovery objectives."
        ]
      },
      {
        title: "Performance tuning",
        detail:
          "Investigate query plans, indexes, statistics, memory, locks, I/O and workload bottlenecks.",
        commands: [
          "EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders;",
          "SELECT * FROM pg_stat_database;",
          "SELECT * FROM pg_stat_user_indexes;",
          "SELECT * FROM pg_locks;"
        ],
        objectives: [
          "Read execution plans.",
          "Understand sequential and index scans.",
          "Identify blocking and expensive queries.",
          "Understand memory and I/O considerations."
        ],
        operations: [
          "Investigate slow query reports.",
          "Review index usage.",
          "Monitor cache hit ratios and I/O.",
          "Investigate locks and blocking sessions."
        ]
      },
      {
        title: "High availability",
        detail:
          "Explore streaming replication, replication slots, synchronous replication, standby servers, failover and recovery.",
        commands: [
          "SELECT * FROM pg_stat_replication;",
          "SELECT pg_is_in_recovery();",
          "SELECT * FROM pg_replication_slots;",
          "SELECT pg_last_wal_receive_lsn();"
        ],
        objectives: [
          "Understand primary and standby architecture.",
          "Explain streaming replication.",
          "Understand replication lag.",
          "Plan controlled failover and failback."
        ],
        operations: [
          "Monitor replication lag.",
          "Check replication slot retention.",
          "Validate standby readiness.",
          "Test failover procedures."
        ]
      },
      {
        title: "Security",
        detail:
          "Manage roles, privileges, authentication, TLS, encryption, auditing and secure database access.",
        commands: [
          "\\du",
          "SELECT * FROM information_schema.role_table_grants;",
          "SELECT * FROM pg_roles;",
          "SHOW ssl;"
        ],
        objectives: [
          "Understand role inheritance and privileges.",
          "Configure secure authentication.",
          "Understand TLS connections.",
          "Apply least-privilege access."
        ],
        operations: [
          "Review privileged accounts.",
          "Audit role and permission changes.",
          "Review authentication failures.",
          "Rotate credentials according to policy."
        ]
      }
    ]
  },
  {
    name: "MySQL",
    category: "Open-source relational database",
    description:
      "Learn MySQL server architecture, InnoDB, replication, backup, recovery and performance engineering.",
    topics: [
      {
        title: "Architecture and internals",
        detail:
          "Explore the MySQL server layer, connection handling, parser, optimizer, storage engines and InnoDB.",
        commands: [
          "SELECT VERSION();",
          "SHOW ENGINES;",
          "SHOW PROCESSLIST;",
          "SHOW VARIABLES LIKE 'innodb_buffer_pool_size';"
        ],
        objectives: [
          "Understand MySQL server architecture.",
          "Explain the SQL and storage engine layers.",
          "Understand connection handling.",
          "Identify important server processes."
        ],
        operations: [
          "Review active connections.",
          "Monitor server status counters.",
          "Inspect error logs.",
          "Investigate connection failures."
        ]
      },
      {
        title: "Installation and configuration",
        detail:
          "Install MySQL, configure server variables, users, networking, service management and configuration files.",
        commands: [
          "SHOW VARIABLES;",
          "SHOW GLOBAL STATUS;",
          "SHOW VARIABLES LIKE 'port';",
          "SHOW VARIABLES LIKE 'datadir';"
        ],
        objectives: [
          "Understand MySQL installation layouts.",
          "Identify configuration files.",
          "Understand server variables.",
          "Review service and network settings."
        ],
        operations: [
          "Validate configuration changes.",
          "Check service status.",
          "Review server startup logs.",
          "Monitor connection capacity."
        ]
      },
      {
        title: "InnoDB storage engine",
        detail:
          "Understand buffer pool, redo logs, undo logs, tablespaces, indexes, transaction processing and locking.",
        commands: [
          "SHOW ENGINE INNODB STATUS;",
          "SHOW TABLE STATUS;",
          "SHOW VARIABLES LIKE 'innodb_buffer_pool_size';",
          "SELECT * FROM information_schema.innodb_trx;"
        ],
        objectives: [
          "Understand InnoDB architecture.",
          "Explain redo and undo logs.",
          "Understand buffer pool behavior.",
          "Identify transaction and locking issues."
        ],
        operations: [
          "Monitor InnoDB status.",
          "Review long-running transactions.",
          "Monitor buffer pool utilization.",
          "Investigate deadlocks."
        ]
      },
      {
        title: "Backup and recovery",
        detail:
          "Learn logical backups, physical backups, binary logs, restore procedures and point-in-time recovery.",
        commands: [
          "mysqldump --single-transaction mydb > backup.sql",
          "SHOW BINARY LOGS;",
          "SHOW VARIABLES LIKE 'log_bin';",
          "mysql mydb < backup.sql"
        ],
        objectives: [
          "Compare logical and physical backups.",
          "Understand binary log retention.",
          "Explain point-in-time recovery.",
          "Validate restored databases."
        ],
        operations: [
          "Monitor backup jobs.",
          "Verify backup integrity.",
          "Test database restores.",
          "Review binary log retention."
        ]
      },
      {
        title: "Performance tuning",
        detail:
          "Analyze slow queries, execution plans, indexes, buffer pool, connections and workload metrics.",
        commands: [
          "EXPLAIN SELECT * FROM orders;",
          "SHOW GLOBAL STATUS LIKE 'Threads%';",
          "SHOW GLOBAL STATUS LIKE 'Slow_queries';",
          "SHOW ENGINE INNODB STATUS;"
        ],
        objectives: [
          "Analyze execution plans.",
          "Understand index selection.",
          "Identify slow queries.",
          "Understand memory and connection bottlenecks."
        ],
        operations: [
          "Review slow query logs.",
          "Monitor connection usage.",
          "Review index effectiveness.",
          "Investigate locking and waits."
        ]
      },
      {
        title: "Replication and HA",
        detail:
          "Explore binary log replication, GTID, Group Replication, InnoDB Cluster and failover.",
        commands: [
          "SHOW REPLICA STATUS\\G",
          "SHOW BINARY LOG STATUS;",
          "SELECT @@gtid_executed;",
          "SHOW VARIABLES LIKE 'server_id';"
        ],
        objectives: [
          "Understand source and replica roles.",
          "Explain GTID replication.",
          "Understand replication lag.",
          "Explore InnoDB Cluster architecture."
        ],
        operations: [
          "Monitor replication health.",
          "Investigate replication errors.",
          "Review GTID consistency.",
          "Test failover readiness."
        ]
      },
      {
        title: "Security",
        detail:
          "Manage accounts, privileges, TLS, authentication plugins, auditing and secure configuration.",
        commands: [
          "SELECT user, host FROM mysql.user;",
          "SHOW GRANTS;",
          "SHOW VARIABLES LIKE 'require_secure_transport';",
          "SHOW VARIABLES LIKE 'tls_version';"
        ],
        objectives: [
          "Understand account and host matching.",
          "Manage database privileges.",
          "Understand secure transport.",
          "Apply least-privilege access."
        ],
        operations: [
          "Review privileged accounts.",
          "Audit grants and roles.",
          "Review authentication settings.",
          "Monitor failed login attempts."
        ]
      }
    ]
  },
  {
    name: "Microsoft SQL Server",
    category: "Enterprise relational database",
    description:
      "Explore SQL Server engine architecture, Always On, performance, storage, backup and administration.",
    topics: [
      {
        title: "Engine architecture",
        detail:
          "Understand SQLOS, relational engine, storage engine, query processor, buffer pool and transaction log.",
        commands: [
          "SELECT @@VERSION;",
          "SELECT * FROM sys.dm_os_sys_info;",
          "SELECT * FROM sys.dm_exec_sessions;"
        ],
        objectives: [
          "Understand SQL Server engine components.",
          "Explain SQLOS responsibilities.",
          "Understand the buffer pool.",
          "Understand transaction log behavior."
        ],
        operations: [
          "Monitor SQL Server services.",
          "Review active sessions.",
          "Monitor memory pressure.",
          "Investigate engine-level errors."
        ]
      },
      {
        title: "Installation and configuration",
        detail:
          "Learn instances, services, memory settings, tempdb configuration and server-level options.",
        commands: [
          "SELECT name, value_in_use FROM sys.configurations;",
          "SELECT * FROM sys.master_files;",
          "SELECT SERVERPROPERTY('InstanceName');"
        ],
        objectives: [
          "Understand instances and services.",
          "Review server configuration.",
          "Understand tempdb configuration.",
          "Manage memory and parallelism settings."
        ],
        operations: [
          "Review server configuration baselines.",
          "Monitor service availability.",
          "Validate configuration changes.",
          "Review SQL Server error logs."
        ]
      },
      {
        title: "Storage and internals",
        detail:
          "Explore pages, extents, allocation structures, data files, log files, filegroups and tempdb.",
        commands: [
          "DBCC SQLPERF(LOGSPACE);",
          "SELECT * FROM sys.database_files;",
          "SELECT * FROM sys.dm_db_file_space_usage;"
        ],
        objectives: [
          "Understand pages and extents.",
          "Explain data and log files.",
          "Understand filegroups.",
          "Identify tempdb space usage."
        ],
        operations: [
          "Monitor data file growth.",
          "Review transaction log utilization.",
          "Investigate tempdb pressure.",
          "Plan storage capacity."
        ]
      },
      {
        title: "Backup and recovery",
        detail:
          "Understand full, differential and transaction log backups, recovery models and restore sequences.",
        commands: [
          "BACKUP DATABASE DBAverseDB TO DISK = 'backup.bak';",
          "RESTORE HEADERONLY FROM DISK = 'backup.bak';",
          "RESTORE VERIFYONLY FROM DISK = 'backup.bak';"
        ],
        objectives: [
          "Understand recovery models.",
          "Plan backup schedules.",
          "Understand log backup chains.",
          "Perform restore validation."
        ],
        operations: [
          "Monitor backup history.",
          "Validate backup files.",
          "Test restore sequences.",
          "Check recovery point objectives."
        ]
      },
      {
        title: "Performance tuning",
        detail:
          "Investigate execution plans, Query Store, indexes, waits, blocking, memory grants and CPU pressure.",
        commands: [
          "SELECT * FROM sys.dm_exec_requests;",
          "SELECT * FROM sys.dm_os_wait_stats;",
          "SELECT * FROM sys.dm_exec_query_stats;"
        ],
        objectives: [
          "Read actual and estimated execution plans.",
          "Understand wait statistics.",
          "Identify blocking and deadlocks.",
          "Understand Query Store."
        ],
        operations: [
          "Review expensive queries.",
          "Investigate blocking chains.",
          "Monitor CPU and memory pressure.",
          "Review index fragmentation and usage."
        ]
      },
      {
        title: "High availability",
        detail:
          "Explore Always On Availability Groups, failover cluster instances, log shipping and replication.",
        commands: [
          "SELECT * FROM sys.dm_hadr_availability_replica_states;",
          "SELECT * FROM sys.availability_groups;",
          "SELECT * FROM sys.dm_hadr_database_replica_states;"
        ],
        objectives: [
          "Understand Availability Groups.",
          "Compare synchronous and asynchronous commit.",
          "Understand failover modes.",
          "Plan disaster recovery."
        ],
        operations: [
          "Monitor replica synchronization.",
          "Review availability dashboards.",
          "Validate listener connectivity.",
          "Test planned failover."
        ]
      },
      {
        title: "Security",
        detail:
          "Learn logins, users, roles, permissions, encryption, auditing and authentication.",
        commands: [
          "SELECT * FROM sys.server_principals;",
          "SELECT * FROM sys.database_principals;",
          "SELECT * FROM sys.database_permissions;"
        ],
        objectives: [
          "Understand logins and database users.",
          "Manage roles and permissions.",
          "Understand encryption options.",
          "Review auditing requirements."
        ],
        operations: [
          "Review privileged logins.",
          "Audit permissions.",
          "Monitor security events.",
          "Review encryption configuration."
        ]
      }
    ]
  },
  {
    name: "Oracle Database",
    category: "Enterprise relational database",
    description:
      "Learn Oracle architecture, instance internals, ASM, RMAN, RAC, Data Guard and performance.",
    topics: [
      {
        title: "Architecture and internals",
        detail:
          "Explore SGA, PGA, background processes, control files, data files, redo logs and undo.",
        commands: [
          "SELECT * FROM v$instance;",
          "SELECT * FROM v$database;",
          "SELECT name, value FROM v$parameter;"
        ],
        objectives: [
          "Understand instance and database differences.",
          "Explain SGA and PGA.",
          "Understand Oracle background processes.",
          "Understand redo and undo."
        ],
        operations: [
          "Review instance status.",
          "Monitor background processes.",
          "Review alert logs.",
          "Check database open mode."
        ]
      },
      {
        title: "Installation and configuration",
        detail:
          "Understand Oracle homes, listeners, services, initialization parameters and database creation.",
        commands: [
          "SHOW PARAMETER;",
          "SELECT * FROM v$parameter;",
          "lsnrctl status"
        ],
        objectives: [
          "Understand Oracle software layout.",
          "Review listener configuration.",
          "Understand initialization parameters.",
          "Distinguish CDB and PDB concepts."
        ],
        operations: [
          "Validate listener availability.",
          "Review database services.",
          "Monitor startup and shutdown.",
          "Document parameter changes."
        ]
      },
      {
        title: "Storage and ASM",
        detail:
          "Explore tablespaces, segments, extents, blocks, ASM disk groups and space management.",
        commands: [
          "SELECT tablespace_name, status FROM dba_tablespaces;",
          "SELECT * FROM v$asm_diskgroup;",
          "SELECT * FROM dba_data_files;"
        ],
        objectives: [
          "Understand Oracle logical storage.",
          "Explain tablespaces and segments.",
          "Understand ASM disk groups.",
          "Monitor data file capacity."
        ],
        operations: [
          "Monitor tablespace utilization.",
          "Review ASM disk group capacity.",
          "Investigate data file growth.",
          "Plan storage expansion."
        ]
      },
      {
        title: "Backup and recovery",
        detail:
          "Learn RMAN backups, archived redo logs, restore, recovery and flashback technologies.",
        commands: [
          "RMAN> BACKUP DATABASE PLUS ARCHIVELOG;",
          "RMAN> LIST BACKUP SUMMARY;",
          "RMAN> RESTORE DATABASE VALIDATE;"
        ],
        objectives: [
          "Understand RMAN architecture.",
          "Explain archived redo logs.",
          "Understand restore and recovery.",
          "Plan recovery testing."
        ],
        operations: [
          "Monitor RMAN backup jobs.",
          "Review backup retention.",
          "Validate backup availability.",
          "Perform recovery exercises."
        ]
      },
      {
        title: "Performance tuning",
        detail:
          "Investigate AWR, ASH, execution plans, wait events, indexes, memory and SQL tuning.",
        commands: [
          "SELECT * FROM v$session;",
          "SELECT * FROM v$system_event;",
          "SELECT * FROM v$sql;"
        ],
        objectives: [
          "Understand Oracle wait events.",
          "Review execution plans.",
          "Understand AWR and ASH.",
          "Identify expensive SQL."
        ],
        operations: [
          "Review active sessions.",
          "Investigate wait events.",
          "Analyze expensive SQL statements.",
          "Monitor resource utilization."
        ]
      },
      {
        title: "High availability",
        detail:
          "Explore RAC, Data Guard, standby databases, switchover, failover and disaster recovery.",
        commands: [
          "SELECT database_role, open_mode FROM v$database;",
          "SELECT * FROM v$dataguard_stats;",
          "SELECT * FROM gv$instance;"
        ],
        objectives: [
          "Understand RAC architecture.",
          "Explain Data Guard protection modes.",
          "Understand switchover and failover.",
          "Monitor standby synchronization."
        ],
        operations: [
          "Monitor Data Guard lag.",
          "Review RAC instance status.",
          "Validate standby readiness.",
          "Test planned role transitions."
        ]
      },
      {
        title: "Security",
        detail:
          "Manage users, roles, privileges, profiles, auditing, encryption and database security.",
        commands: [
          "SELECT username, account_status FROM dba_users;",
          "SELECT * FROM dba_role_privs;",
          "SELECT * FROM dba_sys_privs;"
        ],
        objectives: [
          "Understand users and roles.",
          "Manage system and object privileges.",
          "Understand profiles and password policies.",
          "Review auditing and encryption."
        ],
        operations: [
          "Review privileged accounts.",
          "Audit database permissions.",
          "Monitor account lockouts.",
          "Review security configuration."
        ]
      }
    ]
  }
];

const makeService = (
  name: string,
  overview: string,
  responsibilities: string[],
  operations: string[],
  commands: string[] = []
): CloudService => ({
  name,
  overview,
  responsibilities,
  operations,
  commands
});

const cloudProviders: CloudProvider[] = [
  {
    name: "Amazon Web Services",
    short: "AWS",
    detail:
      "Learn managed database services, self-managed databases on EC2, migration, monitoring, backup and disaster recovery.",
    services: [
      makeService(
        "Amazon RDS",
        "Amazon Relational Database Service provides managed relational database engines. AWS manages much of the underlying infrastructure, while DBAs remain responsible for database configuration, access, performance and data protection.",
        [
          "Understand DB instance classes and storage options.",
          "Configure parameter groups and option groups.",
          "Manage security groups and database access.",
          "Understand Multi-AZ and read replicas."
        ],
        [
          "Monitor CPU, storage and database connections.",
          "Review automated backup retention.",
          "Investigate failover and maintenance events.",
          "Tune database parameters and queries."
        ],
        [
          "AWS Console → RDS → Databases",
          "AWS CLI: aws rds describe-db-instances",
          "AWS CLI: aws rds describe-db-snapshots"
        ]
      ),
      makeService(
        "Amazon Aurora",
        "Aurora is an AWS-managed relational database compatible with PostgreSQL or MySQL. Its distributed storage architecture separates compute instances from the storage layer.",
        [
          "Understand Aurora clusters and instances.",
          "Explore writer and reader endpoints.",
          "Understand distributed storage and replication.",
          "Review Aurora Serverless options."
        ],
        [
          "Monitor cluster health and replica lag.",
          "Review failover priorities.",
          "Monitor storage and I/O behavior.",
          "Tune connection pooling and queries."
        ],
        [
          "AWS CLI: aws rds describe-db-clusters",
          "AWS CLI: aws rds describe-db-cluster-endpoints"
        ]
      ),
      makeService(
        "Amazon EC2 databases",
        "Run self-managed PostgreSQL, MySQL, SQL Server or Oracle on Amazon EC2 virtual machines. The DBA has more operating system and database-level responsibility.",
        [
          "Understand EC2 instance families.",
          "Plan EBS storage and IOPS.",
          "Configure operating system and database services.",
          "Plan networking and security."
        ],
        [
          "Patch operating systems and database engines.",
          "Monitor CPU, memory, disk and network.",
          "Manage database backup and recovery.",
          "Configure high availability."
        ],
        [
          "AWS CLI: aws ec2 describe-instances",
          "AWS CLI: aws ec2 describe-volumes"
        ]
      ),
      makeService(
        "AWS Database Migration Service",
        "AWS DMS helps migrate databases to AWS and between supported database platforms using full-load and change data capture approaches.",
        [
          "Understand source and target endpoints.",
          "Configure replication instances or serverless resources.",
          "Understand full-load and CDC tasks.",
          "Plan homogeneous and heterogeneous migrations."
        ],
        [
          "Monitor task status and latency.",
          "Validate source and target data.",
          "Investigate table-level migration errors.",
          "Plan cutover and application switching."
        ],
        [
          "AWS Console → Database Migration Service",
          "AWS CLI: aws dms describe-replication-tasks"
        ]
      ),
      makeService(
        "AWS Schema Conversion Tool",
        "AWS SCT helps assess and convert database schemas when migrating between different database engines.",
        [
          "Assess source database compatibility.",
          "Identify unsupported objects.",
          "Review automatic conversion results.",
          "Plan manual remediation."
        ],
        [
          "Generate migration assessment reports.",
          "Review conversion action items.",
          "Validate converted schemas.",
          "Coordinate schema and data migration."
        ],
        [
          "AWS SCT assessment report",
          "Review source and target schema differences"
        ]
      ),
      makeService(
        "AWS Backup",
        "AWS Backup centralizes backup policy management and protection for supported AWS resources.",
        [
          "Understand backup plans and vaults.",
          "Configure retention and lifecycle.",
          "Understand cross-account and cross-region protection.",
          "Review backup access policies."
        ],
        [
          "Monitor backup job status.",
          "Validate recovery points.",
          "Test restore procedures.",
          "Review retention compliance."
        ],
        [
          "AWS CLI: aws backup list-backup-jobs",
          "AWS CLI: aws backup list-recovery-points"
        ]
      ),
      makeService(
        "Amazon CloudWatch",
        "CloudWatch collects metrics, logs and alarms for AWS infrastructure and supported database services.",
        [
          "Understand metrics and namespaces.",
          "Create alarms and dashboards.",
          "Explore database monitoring metrics.",
          "Understand log groups and retention."
        ],
        [
          "Monitor database CPU and connections.",
          "Create storage threshold alerts.",
          "Investigate performance anomalies.",
          "Review operational dashboards."
        ],
        [
          "AWS Console → CloudWatch → Metrics",
          "AWS CLI: aws cloudwatch describe-alarms"
        ]
      )
    ]
  },
  {
    name: "Microsoft Azure",
    short: "Azure",
    detail:
      "Explore Azure PaaS and IaaS database administration, SQL modernization, PostgreSQL operations, migration and monitoring.",
    services: [
      makeService(
        "Azure SQL Database",
        "A fully managed relational database service based on the SQL Server engine. Azure manages infrastructure and many platform maintenance activities.",
        [
          "Understand DTU and vCore purchasing models.",
          "Explore single databases and elastic pools.",
          "Understand service tiers and compute options.",
          "Configure firewall and identity access."
        ],
        [
          "Monitor CPU, data I/O and log I/O.",
          "Review automatic backups and retention.",
          "Investigate query performance.",
          "Review service health and availability."
        ],
        [
          "Azure Portal → SQL databases",
          "Azure CLI: az sql db list",
          "Azure CLI: az sql db show"
        ]
      ),
      makeService(
        "Azure SQL Managed Instance",
        "A managed SQL Server instance service designed to provide broad SQL Server engine compatibility while reducing infrastructure administration.",
        [
          "Understand managed instance architecture.",
          "Explore virtual network integration.",
          "Review instance configuration.",
          "Understand SQL Agent and compatibility."
        ],
        [
          "Monitor instance health.",
          "Review storage and compute utilization.",
          "Manage backups and recovery.",
          "Investigate connectivity and performance."
        ],
        [
          "Azure Portal → SQL managed instances",
          "Azure CLI: az sql mi list"
        ]
      ),
      makeService(
        "SQL Server on Azure VMs",
        "Run SQL Server on Azure virtual machines with greater control over the operating system, SQL Server installation and configuration.",
        [
          "Understand VM sizing and disk layout.",
          "Plan SQL Server licensing.",
          "Configure storage and networking.",
          "Understand Azure VM extensions."
        ],
        [
          "Manage SQL Server patching.",
          "Monitor VM and database metrics.",
          "Configure backup and recovery.",
          "Plan availability and disaster recovery."
        ],
        [
          "Azure CLI: az vm list",
          "Azure Portal → Virtual machines"
        ]
      ),
      makeService(
        "Azure Database for PostgreSQL",
        "Azure Database for PostgreSQL Flexible Server provides a managed PostgreSQL environment with configurable compute, storage, networking and maintenance.",
        [
          "Understand Flexible Server architecture.",
          "Configure compute and storage.",
          "Review networking and private access.",
          "Understand high availability options."
        ],
        [
          "Monitor connections and database metrics.",
          "Review backup retention.",
          "Investigate slow queries.",
          "Review maintenance and failover events."
        ],
        [
          "Azure CLI: az postgres flexible-server list",
          "Azure CLI: az postgres flexible-server show"
        ]
      ),
      makeService(
        "Azure Database Migration Service",
        "Azure migration services support database assessment and migration to Azure database platforms.",
        [
          "Understand source and target assessment.",
          "Plan offline and online migration.",
          "Review compatibility requirements.",
          "Plan cutover activities."
        ],
        [
          "Monitor migration progress.",
          "Validate schema and data.",
          "Investigate migration failures.",
          "Confirm application connectivity after cutover."
        ],
        [
          "Azure Portal → Azure Database Migration",
          "Review migration project status"
        ]
      ),
      makeService(
        "Azure Monitor",
        "Azure Monitor collects platform metrics, logs and diagnostic information for Azure resources.",
        [
          "Understand metrics and diagnostic settings.",
          "Explore Log Analytics workspaces.",
          "Create alerts and dashboards.",
          "Understand resource health."
        ],
        [
          "Monitor database availability.",
          "Configure threshold alerts.",
          "Investigate resource-level errors.",
          "Correlate database and infrastructure metrics."
        ],
        [
          "Azure Portal → Monitor",
          "Azure Portal → Log Analytics workspaces"
        ]
      )
    ]
  },
  { name: "Oracle Cloud Infrastructure",
    short: "OCI",
    detail:
      "Explore Oracle database infrastructure, Exadata, Autonomous Database, cloud migration and enterprise database management.",
    services: [
      makeService(
        "Base Database Service",
        "OCI Base Database Service provides Oracle Database deployments on OCI infrastructure with configurable shapes, storage and database management options.",
        [
          "Understand DB systems and shapes.",
          "Explore database editions and versions.",
          "Understand virtual cloud networks.",
          "Review backup and maintenance options."
        ],
        [
          "Monitor database and host utilization.",
          "Manage database backups.",
          "Review patching activities.",
          "Investigate connectivity and performance."
        ],
        [
          "OCI Console → Oracle Database → DB Systems",
          "OCI CLI: oci db system list"
        ]
      ),
      makeService(
        "Autonomous Database",
        "Autonomous Database automates several database management activities, including provisioning, patching, tuning and backup.",
        [
          "Understand Autonomous Database architecture.",
          "Explore workload types.",
          "Understand scaling and access controls.",
          "Review automated maintenance."
        ],
        [
          "Monitor workload performance.",
          "Review service availability.",
          "Manage database access.",
          "Investigate SQL performance."
        ],
        [
          "OCI Console → Oracle Database → Autonomous Database",
          "Review database metrics and performance hub"
        ]
      ),
      makeService(
        "Exadata Database Service",
        "Exadata Database Service provides Oracle database deployments on Exadata infrastructure in OCI.",
        [
          "Understand Exadata architecture.",
          "Explore database and VM clusters.",
          "Understand storage servers and smart features.",
          "Review infrastructure configuration."
        ],
        [
          "Monitor database and storage performance.",
          "Review infrastructure health.",
          "Plan capacity and scaling.",
          "Manage patching and maintenance."
        ],
        [
          "OCI Console → Oracle Database → Exadata",
          "Review VM cluster and infrastructure metrics"
        ]
      ),
      makeService(
        "MySQL HeatWave",
        "MySQL HeatWave is a managed MySQL service with an integrated in-memory query acceleration engine for analytical workloads.",
        [
          "Understand MySQL DB systems.",
          "Explore HeatWave clusters.",
          "Understand analytical acceleration.",
          "Review networking and backups."
        ],
        [
          "Monitor MySQL performance.",
          "Review HeatWave cluster health.",
          "Investigate query performance.",
          "Manage backup and restore."
        ],
        [
          "OCI Console → MySQL HeatWave",
          "OCI CLI: oci mysql db-system list"
        ]
      ),
      makeService(
        "OCI Database Migration",
        "OCI Database Migration supports database migration workflows into Oracle Cloud Infrastructure.",
        [
          "Understand migration sources and targets.",
          "Assess migration prerequisites.",
          "Plan online and offline migration.",
          "Understand migration architecture."
        ],
        [
          "Monitor migration jobs.",
          "Validate target database objects.",
          "Investigate migration errors.",
          "Plan cutover and rollback."
        ],
        [
          "OCI Console → Oracle Database Migration",
          "Review migration job status"
        ]
      ),
      makeService(
        "OCI Monitoring",
        "OCI Monitoring collects metrics and supports alarms for OCI resources and database infrastructure.",
        [
          "Understand metric namespaces.",
          "Explore metric queries.",
          "Configure alarms.",
          "Understand notification integration."
        ],
        [
          "Monitor database resource usage.",
          "Configure operational alerts.",
          "Investigate metric anomalies.",
          "Review resource availability."
        ],
        [
          "OCI Console → Observability & Management → Monitoring",
          "OCI CLI: oci monitoring metric-data summarize-metrics-data"
        ]
      )
    ]
  },
  {
    name: "Google Cloud Platform",
    short: "GCP",
    detail:
      "Learn managed relational services, globally distributed databases, analytics, migration and replication.",
    services: [
      makeService(
        "Cloud SQL",
        "Cloud SQL is a managed relational database service supporting MySQL, PostgreSQL and SQL Server.",
        [
          "Understand instance configuration.",
          "Explore machine types and storage.",
          "Understand high availability and replicas.",
          "Review private IP connectivity."
        ],
        [
          "Monitor database metrics.",
          "Review automated backups.",
          "Investigate connection and query issues.",
          "Manage maintenance and availability."
        ],
        [
          "Google Cloud Console → Cloud SQL",
          "gcloud sql instances list",
          "gcloud sql instances describe INSTANCE"
        ]
      ),
      makeService(
        "AlloyDB",
        "AlloyDB for PostgreSQL is a managed PostgreSQL-compatible database service designed for demanding transactional and analytical workloads.",
        [
          "Understand AlloyDB cluster architecture.",
          "Explore primary and read pool instances.",
          "Understand storage and compute separation.",
          "Review PostgreSQL compatibility."
        ],
        [
          "Monitor cluster performance.",
          "Review read pool utilization.",
          "Investigate query performance.",
          "Manage backup and recovery."
        ],
        [
          "Google Cloud Console → AlloyDB",
          "gcloud alloydb clusters list"
        ]
      ),
      makeService(
        "Cloud Spanner",
        "Cloud Spanner is a globally distributed relational database designed for strong consistency and horizontal scalability.",
        [
          "Understand instance and database architecture.",
          "Explore regional and multi-region configurations.",
          "Understand consistency and transactions.",
          "Review schema design."
        ],
        [
          "Monitor CPU and storage utilization.",
          "Review query performance.",
          "Investigate transaction contention.",
          "Plan capacity and regional availability."
        ],
        [
          "Google Cloud Console → Spanner",
          "gcloud spanner instances list"
        ]
      ),
      makeService(
        "BigQuery",
        "BigQuery is a serverless analytical data warehouse for large-scale SQL analytics and data processing.",
        [
          "Understand datasets and tables.",
          "Explore partitioning and clustering.",
          "Understand query execution and billing.",
          "Review access and governance."
        ],
        [
          "Monitor query performance and cost.",
          "Review slot utilization.",
          "Optimize partition filters.",
          "Manage dataset permissions."
        ],
        [
          "Google Cloud Console → BigQuery",
          "bq ls",
          "bq query 'SELECT CURRENT_DATE()'"
        ]
      ),
      makeService(
        "Database Migration Service",
        "Google Cloud Database Migration Service supports migrations to supported Google Cloud database targets.",
        [
          "Understand migration jobs.",
          "Review source and destination requirements.",
          "Understand continuous migration.",
          "Plan migration cutover."
        ],
        [
          "Monitor migration job health.",
          "Validate source and target data.",
          "Investigate replication lag.",
          "Coordinate final cutover."
        ],
        [
          "Google Cloud Console → Database Migration",
          "Review migration job status"
        ]
      ),
      makeService(
        "Datastream",
        "Datastream provides serverless change data capture and replication for supported data sources and destinations.",
        [
          "Understand change data capture.",
          "Explore source and destination profiles.",
          "Understand stream configuration.",
          "Review supported data sources."
        ],
        [
          "Monitor stream health.",
          "Investigate replication lag.",
          "Review schema changes.",
          "Validate destination consistency."
        ],
        [
          "Google Cloud Console → Datastream",
          "Review stream status and event metrics"
        ]
      ),
      makeService(
        "Cloud Monitoring",
        "Cloud Monitoring provides metrics, dashboards, alerting and observability for Google Cloud resources.",
        [
          "Understand metrics and monitored resources.",
          "Create dashboards.",
          "Configure alert policies.",
          "Explore uptime checks."
        ],
        [
          "Monitor database availability.",
          "Configure capacity alerts.",
          "Investigate metric anomalies.",
          "Correlate application and database metrics."
        ],
        [
          "Google Cloud Console → Monitoring",
          "gcloud monitoring dashboards list"
        ]
      )
    ]
  }
];

const onPremTopics: OnPremTopic[] = [
  {
    title: "Server and operating systems",
    detail:
      "Understand physical servers, Linux, Windows Server, CPU, RAM, processes, services, patching and operating system resource management.",
    responsibilities: [
      "Understand CPU sockets, cores and memory architecture.",
      "Manage Linux and Windows database hosts.",
      "Monitor operating system processes and services.",
      "Plan operating system patching and maintenance."
    ],
    commands: [
      "Linux: top",
      "Linux: free -h",
      "Linux: df -h",
      "Linux: systemctl status postgresql",
      "Windows: Get-Service"
    ]
  },
  {
    title: "Storage engineering",
    detail:
      "Learn SAN, NAS, local disks, RAID, IOPS, throughput, latency, multipathing and storage capacity planning.",
    responsibilities: [
      "Understand block and file storage.",
      "Evaluate IOPS and throughput requirements.",
      "Monitor storage latency.",
      "Plan capacity and growth."
    ],
    commands: [
      "Linux: lsblk",
      "Linux: df -h",
      "Linux: iostat -xz 1",
      "Linux: multipath -ll"
    ]
  },
  {
    title: "Networking",
    detail:
      "Understand DNS, routing, firewalls, ports, load balancers, TLS, network paths and database connectivity.",
    responsibilities: [
      "Understand IP addressing and routing.",
      "Validate DNS resolution.",
      "Investigate firewall and port restrictions.",
      "Understand database network encryption."
    ],
    commands: [
      "Linux: ip addr",
      "Linux: ip route",
      "Linux: nslookup hostname",
      "Linux: ss -lntp",
      "Linux: traceroute hostname"
    ]
  },
  {
    title: "Virtualization",
    detail:
      "Explore VMware, Hyper-V, virtual hardware, virtual networking, snapshots, resource allocation and capacity planning.",
    responsibilities: [
      "Understand virtual machine resources.",
      "Plan CPU and memory reservations.",
      "Understand virtual storage.",
      "Review snapshot risks for databases."
    ],
    commands: [
      "Linux: lscpu",
      "Linux: free -h",
      "Linux: lsblk",
      "Review hypervisor performance dashboards"
    ]
  },
  {
    title: "Clustering and HA",
    detail:
      "Learn failover clustering, quorum, fencing, cluster networking, shared storage and database availability.",
    responsibilities: [
      "Understand cluster membership.",
      "Explain quorum and split-brain risks.",
      "Understand fencing and failover.",
      "Plan cluster maintenance."
    ],
    commands: [
      "Linux: systemctl status pacemaker",
      "Linux: pcs status",
      "Linux: crm_mon -1",
      "Review cluster event logs"
    ]
  },
  {
    title: "Backup and disaster recovery",
    detail:
      "Understand backup infrastructure, recovery sites, RPO, RTO, retention, off-site copies and disaster recovery testing.",
    responsibilities: [
      "Define RPO and RTO.",
      "Plan backup retention.",
      "Understand off-site backup protection.",
      "Conduct recovery exercises."
    ],
    commands: [
      "Review backup job history",
      "Validate backup integrity",
      "Document recovery runbooks",
      "Record recovery test results"
    ]
  },
  {
    title: "Security and compliance",
    detail:
      "Learn access management, operating system hardening, encryption, auditing, patch governance and security controls.",
    responsibilities: [
      "Apply least-privilege access.",
      "Secure operating system accounts.",
      "Understand encryption at rest and in transit.",
      "Review audit and compliance requirements."
    ],
    commands: [
      "Linux: who",
      "Linux: last",
      "Linux: ss -lntp",
      "Linux: sudo -l"
    ]
  },
  {
    title: "Monitoring and operations",
    detail:
      "Understand infrastructure monitoring, alerting, capacity management, incident response, runbooks and daily DBA operations.",
    responsibilities: [
      "Build operational dashboards.",
      "Define meaningful alert thresholds.",
      "Manage incident response.",
      "Maintain daily, weekly and monthly DBA checklists."
    ],
    commands: [
      "Linux: uptime",
      "Linux: vmstat 1",
      "Linux: iostat -xz 1",
      "Linux: journalctl -p err -n 50"
    ]
  }
];
const architectureProfiles = [
  "PostgreSQL",
  "MySQL",
  "SQL Server",
  "Oracle",
  "AWS",
  "Azure",
  "OCI",
  "GCP",
  "On-premises"
];

const architectureNodes: ArchitectureNode[] = [
  {
    id: "client",
    name: "Application client",
    description:
      "Applications, APIs, reporting tools and users initiate database connections and submit SQL requests.",
    activity:
      "A client sends a database request using a database driver or connection library.",
    icon: Network
  },
  {
    id: "connection",
    name: "Connection layer",
    description:
      "The connection layer handles network listeners, authentication, connection pooling, session management and access control.",
    activity:
      "The database validates the connection, authenticates the user and establishes a session.",
    icon: Shield
  },
  {
    id: "query",
    name: "Query processing",
    description:
      "The database engine parses SQL, validates objects, checks permissions, optimizes the query and creates an execution plan.",
    activity:
      "The SQL statement is parsed and the optimizer selects an execution strategy.",
    icon: Zap
  },
  {
    id: "memory",
    name: "Memory and cache",
    description:
      "Frequently accessed data pages, execution structures, plans and other working information are managed in memory.",
    activity:
      "The engine checks available memory and cache before requesting additional data from storage.",
    icon: Layers
  },
  {
    id: "transaction",
    name: "Transaction and logs",
    description:
      "Transaction management, locks, redo or WAL records and durability mechanisms protect data consistency.",
    activity:
      "The engine manages the transaction and records the changes needed for durability and recovery.",
    icon: RefreshCw
  },
  {
    id: "storage",
    name: "Persistent storage",
    description:
      "Data files, indexes, tablespaces, log files and storage volumes persist database information.",
    activity:
      "The database reads or writes the required data and persists changes according to its durability design.",
    icon: HardDrive
  },
  {
    id: "ha",
    name: "High availability",
    description:
      "Replication, standby systems, managed failover, backups and disaster recovery protect service availability.",
    activity:
      "Changes are replicated or protected through the configured availability and recovery mechanisms.",
    icon: Activity
  }
];

const profileDescriptions: Record<string, string> = {
  PostgreSQL:
    "PostgreSQL uses a process-based architecture, shared buffers, WAL, background workers and MVCC. Its architecture includes a primary server process, backend sessions and optional standby servers.",
  MySQL:
    "MySQL uses a server layer and pluggable storage engines. InnoDB provides buffer pool management, redo and undo logs, transaction handling and crash recovery.",
  "SQL Server":
    "SQL Server combines the relational engine, query processor, SQLOS and storage engine. The buffer pool and transaction log are central to data access and durability.",
  Oracle:
    "Oracle Database separates the instance from the database. The instance includes SGA and background processes, while database files contain persistent data and recovery information.",
  AWS:
    "AWS database architecture can use managed services such as RDS and Aurora or self-managed engines on EC2. Availability, networking, backups and monitoring are designed through AWS services.",
  Azure:
    "Azure database architecture includes managed services such as Azure SQL Database and PostgreSQL Flexible Server, as well as SQL Server deployments on virtual machines.",
  OCI:
    "OCI database architecture includes Base Database Service, Autonomous Database and Exadata Database Service, with networking, backup and monitoring integrated into OCI.",
  GCP:
    "Google Cloud database architecture includes Cloud SQL, AlloyDB, Spanner and analytical services, supported by cloud networking, monitoring and migration tools.",
  "On-premises":
    "On-premises database architecture combines physical or virtual servers, operating systems, network infrastructure, storage arrays, database engines and local or remote recovery systems."
};

export default function TechnologyExplorer({
  onBack,
  initialTab = "databases"
}: {
  onBack: () => void;
  initialTab?: "databases" | "cloud" | "onprem" | "architecture";
}) {
  const [tab, setTab] = useState<
    "databases" | "cloud" | "onprem" | "architecture"
  >(initialTab);

  const [selectedDb, setSelectedDb] = useState<Technology | null>(null);
  const [selectedTopic, setSelectedTopic] = useState<Topic | null>(null);
  const [selectedCloud, setSelectedCloud] = useState<CloudProvider | null>(null);
  const [selectedService, setSelectedService] = useState<CloudService | null>(null);
  const [selectedOnPrem, setSelectedOnPrem] = useState<OnPremTopic | null>(null);

  const [architectureProfile, setArchitectureProfile] = useState("PostgreSQL");
  const [selectedNode, setSelectedNode] = useState(architectureNodes[0]);
  const [playing, setPlaying] = useState(false);
  const [step, setStep] = useState(0);

  useEffect(() => {
    setTab(initialTab);
  }, [initialTab]);

  useEffect(() => {
    if (!playing) return;

    const timer = window.setInterval(() => {
      setStep(current => (current + 1) % architectureNodes.length);
    }, 1800);

    return () => window.clearInterval(timer);
  }, [playing]);

  useEffect(() => {
    setSelectedNode(architectureNodes[step]);
  }, [step]);

  const reset = () => {
    setSelectedDb(null);
    setSelectedTopic(null);
    setSelectedCloud(null);
    setSelectedService(null);
    setSelectedOnPrem(null);
  };

  const changeTab = (
    nextTab: "databases" | "cloud" | "onprem" | "architecture"
  ) => {
    setPlaying(false);
    reset();
    setTab(nextTab);
  };

  const tabs = [
    ["databases", "Database systems"],
    ["cloud", "Cloud platforms"],
    ["onprem", "On-premises"],
    ["architecture", "Architecture lab"]
  ] as const;

  const backWithinExplorer = () => {
    if (selectedTopic) {
      setSelectedTopic(null);
    } else if (selectedService) {
      setSelectedService(null);
    } else if (selectedOnPrem) {
      setSelectedOnPrem(null);
    } else {
      reset();
    }
  };

  const hasDetail =
    selectedTopic !== null ||
    selectedService !== null ||
    selectedOnPrem !== null ||
    selectedDb !== null ||
    selectedCloud !== null;

  const currentNodeIndex = architectureNodes.findIndex(
    node => node.id === selectedNode.id
  );

  return (
    <section className="technology-explorer">
      <style>{`
        .technology-explorer {
          color: inherit;
          width: 100%;
        }

        .te-tabs {
          display: flex;
          gap: 8px;
          overflow-x: auto;
          margin: 20px 0;
          padding-bottom: 8px;
        }

        .te-tab,
        .te-button {
          border: 1px solid var(--border, #27344b);
          background: var(--surface, #111b2e);
          color: inherit;
          padding: 11px 15px;
          border-radius: 11px;
          cursor: pointer;
          font-weight: 600;
          white-space: nowrap;
        }

        .te-tab.active,
        .te-button.primary {
          background: #1768d5;
          border-color: #368aff;
          color: white;
        }

        .te-button:disabled {
          opacity: .45;
          cursor: not-allowed;
        }

        .te-grid {
          display: grid;
          grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
          gap: 15px;
        }

        .te-card,
        .te-panel {
          background: var(--surface, #111b2e);
          border: 1px solid var(--border, #27344b);
          border-radius: 16px;
          padding: 19px;
          min-width: 0;
        }

        .te-card {
          transition: transform .2s, border-color .2s, box-shadow .2s;
        }

        button.te-card {
          cursor: pointer;
          color: inherit;
          text-align: left;
          width: 100%;
          font: inherit;
        }

        button.te-card:hover,
        .te-click-card:hover {
          transform: translateY(-3px);
          border-color: #398bff;
          box-shadow: 0 8px 24px #00000020;
        }

        .te-card h3 {
          margin: 12px 0 7px;
        }

        .te-muted {
          opacity: .76;
          line-height: 1.7;
        }

        .te-icon {
          width: 43px;
          height: 43px;
          display: grid;
          place-items: center;
          border-radius: 13px;
          background: #173b68;
          color: #75b8ff;
          flex-shrink: 0;
        }

        .te-back {
          display: inline-flex;
          align-items: center;
          gap: 8px;
          margin: 15px 0;
        }

        .te-topic {
          display: flex;
          align-items: center;
          justify-content: space-between;
          gap: 10px;
          width: 100%;
          text-align: left;
          margin: 8px 0;
          padding: 15px;
          border-radius: 12px;
          border: 1px solid var(--border, #27344b);
          background: var(--surface, #111b2e);
          color: inherit;
          cursor: pointer;
        }

        .te-topic:hover {
          border-color: #398bff;
          background: #142641;
        }

        .te-topic small {
          display: block;
          opacity: .65;
          margin-bottom: 5px;
        }

        .te-command {
          display: block;
          white-space: pre-wrap;
          overflow-wrap: anywhere;
          background: #07101e;
          border: 1px solid #263a54;
          padding: 12px;
          border-radius: 9px;
          margin: 9px 0;
          color: #9bd4ff;
          font-size: 13px;
        }

        .te-section-title {
          display: flex;
          align-items: center;
          gap: 9px;
          margin: 22px 0 12px;
        }

        .te-check-list {
          padding-left: 20px;
          line-height: 1.9;
        }

        .te-service-label {
          display: inline-block;
          font-size: 11px;
          letter-spacing: .08em;
          opacity: .7;
          margin-bottom: 8px;
        }

        .te-flow {
          display: grid;
          grid-template-columns: repeat(4, minmax(0, 1fr));
          gap: 12px;
          align-items: stretch;
          margin: 20px 0;
        }

        .te-node {
          padding: 17px 10px;
          border: 1px solid #315273;
          background: #101f34;
          border-radius: 13px;
          text-align: center;
          cursor: pointer;
          color: white;
          min-width: 0;
          transition: .25s ease;
        }

        .te-node:hover {
          border-color: #55aaff;
          transform: translateY(-2px);
        }

        .te-node.selected {
          border: 2px solid #48a5ff;
          background: #12345a;
          box-shadow: 0 0 20px #268cff55;
        }

        .te-node svg {
          display: block;
          margin: 0 auto 9px;
          color: #8ccaff;
        }

        .te-node strong {
          display: block;
          font-size: 13px;
          line-height: 1.4;
        }

        .te-node small {
          display: block;
          opacity: .7;
          margin-top: 6px;
        }

        .te-pulse {
          animation: tePulse 1.5s ease-in-out infinite;
        }

        @keyframes tePulse {
          0%, 100% {
            box-shadow: 0 0 0 0 #3195ff33;
          }
          50% {
            box-shadow: 0 0 0 9px #3195ff00;
          }
        }

        .te-progress {
          height: 7px;
          background: #25364c;
          border-radius: 8px;
          overflow: hidden;
          margin: 15px 0;
        }

        .te-progress span {
          display: block;
          height: 100%;
          background: linear-gradient(90deg, #2678ed, #43c6e8);
          transition: width .4s ease;
        }

        .te-select {
          width: 100%;
          max-width: 420px;
          padding: 12px;
          border-radius: 10px;
          border: 1px solid #315273;
          background: #101f34;
          color: white;
          margin: 10px 0;
          font-size: 14px;
        }

        .te-architecture-detail {
          border: 1px solid #315273;
          background: linear-gradient(135deg, #10243d, #111b2e);
          border-radius: 16px;
          padding: 20px;
          margin-top: 15px;
        }

        .te-architecture-detail h3 {
          margin: 8px 0;
        }

        .te-status {
          display: flex;
          align-items: center;
          gap: 8px;
          flex-wrap: wrap;
          margin: 10px 0;
          font-size: 13px;
          opacity: .8;
        }

        .te-button-row {
          display: flex;
          flex-wrap: wrap;
          gap: 9px;
          margin-top: 16px;
        }

        .te-intro {
          padding: 16px 0 5px;
        }

        .te-intro h1 {
          margin: 8px 0;
        }

        .te-empty {
          padding: 25px;
          border: 1px dashed #45617e;
          border-radius: 14px;
          opacity: .8;
        }

        @media(max-width: 700px) {
          .te-grid {
            grid-template-columns: 1fr;
          }

          .te-flow {
            grid-template-columns: repeat(2, minmax(0, 1fr));
          }

          .te-card,
          .te-panel {
            padding: 15px;
          }

          .te-node {
            padding: 14px 7px;
          }
        }
      `}</style>

       <div className="te-intro page-intro">
        <span className="section-kicker">DBAVERSE TECHNOLOGY ACADEMY</span>
        <h1>Explore technologies in depth</h1>
        <p>
          Learn database engines, cloud services, on-premises infrastructure,
          real DBA operations and interactive architecture.
        </p>
      </div>

      <button className="te-button te-back" onClick={onBack}>
        <ArrowLeft size={17} />
        Back to dashboard
      </button>

      <div className="te-tabs">
        {tabs.map(([id, label]) => (
          <button
            key={id}
            className={`te-tab ${tab === id ? "active" : ""}`}
            onClick={() => changeTab(id)}
          >
            {label}
          </button>
        ))}
      </div>

      {hasDetail && tab !== "architecture" && (
        <button className="te-button te-back" onClick={backWithinExplorer}>
          <ArrowLeft size={17} />
          Back
        </button>
      )}

      {tab === "databases" && !selectedDb && (
        <div>
          <h2>Database systems</h2>
          <p className="te-muted">
            Select a database engine to open its learning curriculum and
            detailed DBA modules.
          </p>

          <div className="te-grid">
            {technologies.map(db => (
              <button
                className="te-card"
                key={db.name}
                onClick={() => setSelectedDb(db)}
              >
                <div className="te-icon">
                  <Database />
                </div>
                <h3>{db.name}</h3>
                <p className="te-muted">{db.category}</p>
                <p className="te-muted">{db.description}</p>
                <strong>
                  Explore curriculum <ArrowRight size={15} />
                </strong>
              </button>
            ))}
          </div>
        </div>
      )}

      {tab === "databases" && selectedDb && !selectedTopic && (
        <div className="te-panel">
          <span className="section-kicker">{selectedDb.category}</span>
          <h2>{selectedDb.name} learning curriculum</h2>
          <p className="te-muted">{selectedDb.description}</p>

          <div className="te-status">
            <BookOpen size={16} />
            {selectedDb.topics.length} learning modules
            <span>•</span>
            Architecture, operations and administration
          </div>

          <div>
            {selectedDb.topics.map((topic, index) => (
              <button
                className="te-topic"
                key={topic.title}
                onClick={() => setSelectedTopic(topic)}
              >
                <span>
                  <small>
                    MODULE {String(index + 1).padStart(2, "0")}
                  </small>
                  <strong>{topic.title}</strong>
                  <span className="te-muted" style={{ display: "block" }}>
                    {topic.detail.slice(0, 105)}...
                  </span>
                </span>
                <ChevronRight />
              </button>
            ))}
          </div>
        </div>
      )}

      {tab === "databases" && selectedDb && selectedTopic && (
        <div className="te-panel">
          <span className="section-kicker">{selectedDb.name} MODULE</span>
          <h2>{selectedTopic.title}</h2>
          <p className="te-muted">{selectedTopic.detail}</p>

          <h3 className="te-section-title">
            <BookOpen size={19} />
            Learning objectives
          </h3>

          <ul className="te-check-list">
            {selectedTopic.objectives.map(item => (
              <li key={item}>{item}</li>
            ))}
          </ul>

          <h3 className="te-section-title">
            <Terminal size={19} />
            Command reference
          </h3>

          {selectedTopic.commands.map(command => (
            <code className="te-command" key={command}>
              {command}
            </code>
          ))}

          <h3 className="te-section-title">
            <Clock size={19} />
            Real DBA operations
          </h3>

          <ul className="te-check-list">
            {selectedTopic.operations.map(item => (
              <li key={item}>{item}</li>
            ))}
          </ul>

          <div className="te-architecture-detail">
            <strong>Production DBA reminder</strong>
            <p className="te-muted">
              Commands are examples for learning. Validate permissions,
              database version, execution impact and environment before
              running commands on a production system.
            </p>
          </div>
        </div>
      )}

      {tab === "cloud" && !selectedCloud && (
        <div>
          <h2>Cloud database platforms</h2>
          <p className="te-muted">
            Choose a cloud provider to explore its database services,
            architecture, operations and migration responsibilities.
          </p>

          <div className="te-grid">
            {cloudProviders.map(provider => (
              <button
                className="te-card"
                key={provider.short}
                onClick={() => setSelectedCloud(provider)}
              >
                <div className="te-icon">
                  <Cloud />
                </div>
                <h3>{provider.name}</h3>
                <p className="te-muted">{provider.detail}</p>
                <strong>
                  Explore {provider.services.length} services{" "}
                  <ArrowRight size={15} />
                </strong>
              </button>
            ))}
          </div>
        </div>
      )}

      {tab === "cloud" && selectedCloud && !selectedService && (
        <div className="te-panel">
          <span className="section-kicker">{selectedCloud.short} CLOUD DBA</span>
          <h2>{selectedCloud.name}</h2>
          <p className="te-muted">{selectedCloud.detail}</p>

          <h3 className="te-section-title">
            <Cloud size={19} />
            Database services and tools
          </h3>

          <div className="te-grid">
            {selectedCloud.services.map((service, index) => (
              <button
                className="te-card"
                key={service.name}
                onClick={() => setSelectedService(service)}
              >
                <span className="te-service-label">
                  SERVICE {String(index + 1).padStart(2, "0")}
                </span>
                <div className="te-icon">
                  <Database />
                </div>
                <h3>{service.name}</h3>
                <p className="te-muted">
                  {service.overview.slice(0, 125)}...
                </p>
                <strong>
                  Open service details <ArrowRight size={15} />
                </strong>
              </button>
            ))}
          </div>
        </div>
      )}

      {tab === "cloud" && selectedCloud && selectedService && (
        <div className="te-panel">
          <span className="section-kicker">
            {selectedCloud.short} SERVICE DEEP DIVE
          </span>
          <h2>{selectedService.name}</h2>
          <p className="te-muted">{selectedService.overview}</p>

          <h3 className="te-section-title">
            <Layers size={19} />
            Architecture and responsibilities
          </h3>

          <ul className="te-check-list">
            {selectedService.responsibilities.map(item => (
              <li key={item}>{item}</li>
            ))}
          </ul>

          <h3 className="te-section-title">
            <Activity size={19} />
            DBA operational responsibilities
          </h3>

          <ul className="te-check-list">
            {selectedService.operations.map(item => (
              <li key={item}>{item}</li>
            ))}
          </ul>

          <h3 className="te-section-title">
            <Terminal size={19} />
            Tools and command references
          </h3>

          {selectedService.commands.map(command => (
            <code className="te-command" key={command}>
              {command}
            </code>
          ))}

          <div className="te-architecture-detail">
            <strong>What to learn next</strong>
            <p className="te-muted">
              Study service architecture, network connectivity, identity and
              access, backup and recovery, monitoring, performance tuning and
              migration planning for this service.
            </p>
          </div>
        </div>
      )}

      {tab === "onprem" && !selectedOnPrem && (
        <div>
          <h2>On-premises DBA engineering</h2>
          <p className="te-muted">
            Learn to operate databases on physical servers, virtual machines,
            private infrastructure and traditional data centres.
          </p>

          <div className="te-grid">
            {onPremTopics.map((topic, index) => (
              <button
                className="te-card"
                key={topic.title}
                onClick={() => setSelectedOnPrem(topic)}
              >
                <span className="te-service-label">
                  INFRASTRUCTURE MODULE {index + 1}
                </span>
                <div className="te-icon">
                  <Server />
                </div>
                <h3>{topic.title}</h3>
                <p className="te-muted">{topic.detail}</p>
                <strong>
                  Explore topic <ArrowRight size={15} />
                </strong>
              </button>
            ))}
          </div>
        </div>
      )}

      {tab === "onprem" && selectedOnPrem && (
        <div className="te-panel">
          <span className="section-kicker">ON-PREMISES DBA ENGINEERING</span>
          <h2>{selectedOnPrem.title}</h2>
          <p className="te-muted">{selectedOnPrem.detail}</p>

          <h3 className="te-section-title">
            <Settings size={19} />
            DBA responsibilities
          </h3>

          <ul className="te-check-list">
            {selectedOnPrem.responsibilities.map(item => (
              <li key={item}>{item}</li>
            ))}
          </ul>

          <h3 className="te-section-title">
            <Terminal size={19} />
            Command reference
          </h3>

          {selectedOnPrem.commands.map(command => (
            <code className="te-command" key={command}>
              {command}
            </code>
          ))}

          <div className="te-architecture-detail">
            <strong>Operational approach</strong>
            <p className="te-muted">
              Always correlate database symptoms with operating system,
              storage, network and infrastructure metrics before concluding
              that the database engine is the root cause.
            </p>
          </div>
        </div>
      )}

      {tab === "architecture" && (
        <div className="te-panel">
          <span className="section-kicker">INTERACTIVE ARCHITECTURE LAB</span>
          <h2>Database architecture explorer</h2>
          <p className="te-muted">
            Select a technology, inspect each component and play the animated
            flow to understand how a database request travels through the
            system.
          </p>

          <h3 className="te-section-title">
            <Database size={19} />
            Select technology
          </h3>

          <select
            className="te-select"
            value={architectureProfile}
            onChange={event => {
              setArchitectureProfile(event.target.value);
              setPlaying(false);
              setStep(0);
            }}
          >
            {architectureProfiles.map(profile => (
              <option key={profile} value={profile}>
                {profile}
              </option>
            ))}
          </select>

          <div className="te-architecture-detail">
            <strong>{architectureProfile} architecture</strong>
            <p className="te-muted">
              {profileDescriptions[architectureProfile]}
            </p>
            <p className="te-muted">
              The diagram below represents a simplified learning model.
              Actual components and request paths vary by database engine,
              service configuration and deployment architecture.
            </p>
          </div>

          <h3 className="te-section-title">
            <Workflow size={19} />
            Request lifecycle
          </h3>

          <div className="te-flow">
            {architectureNodes.map((node, index) => {
              const Icon = node.icon;

              return (
                <button
                  key={node.id}
                  className={`te-node ${
                    selectedNode.id === node.id ? "selected" : ""
                  } ${
                    playing && step === index ? "te-pulse" : ""
                  }`}
                  onClick={() => {
                    setPlaying(false);
                    setStep(index);
                  }}
                >
                  <Icon size={24} />
                  <strong>{node.name}</strong>
                  <small>Stage {index + 1}</small>
                </button>
              );
            })}
          </div>

          <div className="te-progress">
            <span
              style={{
                width: `${((step + 1) / architectureNodes.length) * 100}%`
              }}
            />
          </div>

          <div className="te-status">
            <CheckCircle2 size={16} />
            Stage {step + 1} of {architectureNodes.length}
            <span>•</span>
            {playing ? "Animation running" : "Animation paused"}
          </div>

          <div className="te-architecture-detail">
            <span className="section-kicker">CURRENT COMPONENT</span>

            <div className="te-icon" style={{ marginTop: 10 }}>
              {(() => {
                const Icon = selectedNode.icon;
                return <Icon />;
              })()}
            </div>

            <h3>{selectedNode.name}</h3>
            <p className="te-muted">{selectedNode.description}</p>

            <strong>What happens at this stage?</strong>
            <p className="te-muted">{selectedNode.activity}</p>

            <div className="te-button-row">
              <button
                className="te-button primary"
                onClick={() => {
                  if (playing) {
                    setPlaying(false);
                  } else {
                    if (step === architectureNodes.length - 1) {
                      setStep(0);
                    }
                    setPlaying(true);
                  }
                }}
              >
                {playing ? (
                  <>
                    <Pause size={16} /> Pause animation
                  </>
                ) : (
                  <>
                    <Play size={16} /> Play animation
                  </>
                )}
              </button>

              <button
                className="te-button"
                onClick={() => {
                  setPlaying(false);
                  setStep((currentNodeIndex + 1) % architectureNodes.length);
                }}
              >
                Next stage <ArrowRight size={15} />
              </button>

              <button
                className="te-button"
                onClick={() => {
                  setPlaying(false);
                  setStep(0);
                }}
              >
                Reset
              </button>
            </div>
          </div>

          <div className="te-architecture-detail" style={{ marginTop: 18 }}>
            <h3>How to use this architecture lab</h3>
            <ul className="te-check-list">
              <li>Select a database or cloud technology above.</li>
              <li>Click individual architecture components to inspect them.</li>
              <li>Press Play animation to follow the request lifecycle.</li>
              <li>Pause the animation to study a specific component.</li>
              <li>Use Next stage to move manually through the lifecycle.</li>
            </ul>
          </div>
        </div>
      )}
    </section>
  );
}
