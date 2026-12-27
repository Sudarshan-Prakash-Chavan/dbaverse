
import { useState } from "react";
import {
  ArrowLeft, ArrowRight, Database, Server, Shield, HardDrive,
  Activity, Network, Cloud, Zap, Layers, Lock, RefreshCw,
  ChevronRight, Play, Pause, BookOpen, Terminal, CheckCircle2
} from "lucide-react";

type Technology = {
  name: string;
  category: string;
  description: string;
  topics: { title: string; detail: string; commands: string[] }[];
};

const technologies: Technology[] = [
  {
    name: "PostgreSQL",
    category: "Open-source relational database",
    description: "Explore PostgreSQL internals, administration, performance, high availability and recovery.",
    topics: [
      { title: "Architecture and internals", detail: "Understand the PostgreSQL process model, shared memory, storage architecture, WAL and background workers.", commands: ["SELECT version();", "SHOW shared_buffers;", "SELECT * FROM pg_stat_activity;"] },
      { title: "Installation and configuration", detail: "Install PostgreSQL, initialize clusters, configure postgresql.conf, pg_hba.conf and connection settings.", commands: ["SHOW config_file;", "SHOW hba_file;", "SHOW max_connections;"] },
      { title: "Storage and vacuum", detail: "Learn heap pages, tuples, visibility maps, dead tuples, autovacuum and table bloat.", commands: ["VACUUM (VERBOSE, ANALYZE);", "SELECT relname, n_dead_tup FROM pg_stat_user_tables;"] },
      { title: "Backup and recovery", detail: "Understand logical backups, physical backups, WAL archiving, PITR and recovery targets.", commands: ["pg_dump -Fc mydb > mydb.dump", "pg_restore -d mydb mydb.dump"] },
      { title: "Performance tuning", detail: "Investigate query plans, indexes, statistics, memory, locks and workload bottlenecks.", commands: ["EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders;", "SELECT * FROM pg_stat_database;"] },
      { title: "High availability", detail: "Explore streaming replication, replication slots, synchronous replication and failover.", commands: ["SELECT * FROM pg_stat_replication;", "SELECT pg_is_in_recovery();"] },
      { title: "Security", detail: "Manage roles, privileges, authentication, encryption and audit requirements.", commands: ["\\du", "SELECT * FROM information_schema.role_table_grants;"] }
    ]
  },
  {
    name: "MySQL",
    category: "Open-source relational database",
    description: "Learn MySQL server architecture, InnoDB, replication, backup, recovery and performance engineering.",
    topics: [
      { title: "Architecture and internals", detail: "Explore the MySQL server layer, connection handling, parser, optimizer, storage engines and InnoDB.", commands: ["SELECT VERSION();", "SHOW ENGINES;", "SHOW VARIABLES LIKE 'innodb_buffer_pool_size';"] },
      { title: "Installation and configuration", detail: "Install MySQL, configure server variables, users, networking and service management.", commands: ["SHOW VARIABLES;", "SHOW GLOBAL STATUS;"] },
      { title: "InnoDB storage engine", detail: "Understand buffer pool, redo logs, undo logs, tablespaces, indexes and transaction processing.", commands: ["SHOW ENGINE INNODB STATUS;", "SHOW TABLE STATUS;"] },
      { title: "Backup and recovery", detail: "Learn logical backups, physical backups, binary logs and point-in-time recovery.", commands: ["mysqldump --single-transaction mydb > backup.sql", "SHOW BINARY LOGS;"] },
      { title: "Performance tuning", detail: "Analyze slow queries, execution plans, indexes, buffer pool and workload metrics.", commands: ["EXPLAIN SELECT * FROM orders;", "SHOW GLOBAL STATUS LIKE 'Threads%';"] },
      { title: "Replication and HA", detail: "Explore binary log replication, GTID, Group Replication and InnoDB Cluster.", commands: ["SHOW REPLICA STATUS\\G", "SHOW MASTER STATUS;"] },
      { title: "Security", detail: "Manage accounts, privileges, TLS, authentication and auditing.", commands: ["SELECT user, host FROM mysql.user;", "SHOW GRANTS;"] }
    ]
  },
  {
    name: "Microsoft SQL Server",
    category: "Enterprise relational database",
    description: "Explore SQL Server engine architecture, Always On, performance, storage, backup and administration.",
    topics: [
      { title: "Engine architecture", detail: "Understand SQLOS, relational engine, storage engine, query processor, buffer pool and transaction log.", commands: ["SELECT @@VERSION;", "SELECT * FROM sys.dm_os_sys_info;"] },
      { title: "Installation and configuration", detail: "Learn instances, services, memory settings, tempdb configuration and server-level options.", commands: ["SELECT name, value_in_use FROM sys.configurations;", "SELECT * FROM sys.master_files;"] },
      { title: "Storage and internals", detail: "Explore pages, extents, allocation structures, data files, log files and tempdb.", commands: ["DBCC SQLPERF(LOGSPACE);", "SELECT * FROM sys.dm_db_file_space_usage;"] },
      { title: "Backup and recovery", detail: "Understand full, differential and transaction log backups, recovery models and restore sequences.", commands: ["BACKUP DATABASE DBAverseDB TO DISK = 'backup.bak';", "RESTORE HEADERONLY FROM DISK = 'backup.bak';"] },
      { title: "Performance tuning", detail: "Investigate execution plans, Query Store, indexes, waits, blocking and memory grants.", commands: ["SELECT * FROM sys.dm_exec_requests;", "SELECT * FROM sys.dm_os_wait_stats;"] },
      { title: "High availability", detail: "Explore Always On Availability Groups, failover cluster instances, log shipping and replication.", commands: ["SELECT * FROM sys.dm_hadr_availability_replica_states;"] },
      { title: "Security", detail: "Learn logins, users, roles, permissions, encryption and auditing.", commands: ["SELECT * FROM sys.server_principals;", "SELECT * FROM sys.database_principals;"] }
    ]
  },
  {
    name: "Oracle Database",
    category: "Enterprise relational database",
    description: "Learn Oracle architecture, instance internals, ASM, RMAN, RAC, Data Guard and performance.",
    topics: [
      { title: "Architecture and internals", detail: "Explore SGA, PGA, background processes, control files, data files, redo logs and undo.", commands: ["SELECT * FROM v$instance;", "SELECT * FROM v$database;"] },
      { title: "Installation and configuration", detail: "Understand Oracle homes, listeners, services, initialization parameters and database creation.", commands: ["SHOW PARAMETER;", "SELECT * FROM v$parameter;"] },
      { title: "Storage and ASM", detail: "Explore tablespaces, segments, extents, blocks, ASM disk groups and space management.", commands: ["SELECT tablespace_name, status FROM dba_tablespaces;", "SELECT * FROM v$asm_diskgroup;"] },
      { title: "Backup and recovery", detail: "Learn RMAN backups, archived redo logs, restore, recovery and flashback technologies.", commands: ["RMAN> BACKUP DATABASE PLUS ARCHIVELOG;", "RMAN> LIST BACKUP SUMMARY;"] },
      { title: "Performance tuning", detail: "Investigate AWR, ASH, execution plans, wait events, indexes and SQL tuning.", commands: ["SELECT * FROM v$session;", "SELECT * FROM v$system_event;"] },
      { title: "High availability", detail: "Explore RAC, Data Guard, standby databases, switchover and failover.", commands: ["SELECT database_role, open_mode FROM v$database;", "SELECT * FROM v$dataguard_stats;"] },
      { title: "Security", detail: "Manage users, roles, privileges, profiles, auditing and encryption.", commands: ["SELECT username, account_status FROM dba_users;", "SELECT * FROM dba_role_privs;"] }
    ]
  }
];

const cloudProviders = [
  {
    name: "Amazon Web Services", short: "AWS",
    services: ["Amazon RDS", "Amazon Aurora", "Amazon EC2 databases", "AWS Database Migration Service", "AWS SCT", "AWS Backup", "CloudWatch"],
    detail: "Managed relational databases, self-managed databases on EC2, migration, monitoring, backup and disaster recovery."
  },
  {
    name: "Microsoft Azure", short: "Azure",
    services: ["Azure SQL Database", "Azure SQL Managed Instance", "SQL Server on Azure VMs", "Azure Database for PostgreSQL", "Azure Database Migration Service", "Azure Monitor"],
    detail: "PaaS and IaaS database administration, SQL modernization, PostgreSQL operations, migration and monitoring."
  },
  {
    name: "Oracle Cloud Infrastructure", short: "OCI",
    services: ["Base Database Service", "Autonomous Database", "Exadata Database Service", "MySQL HeatWave", "OCI Database Migration", "OCI Monitoring"],
    detail: "Oracle database infrastructure, Exadata, autonomous operations, cloud migration and enterprise database management."
  },
  {
    name: "Google Cloud Platform", short: "GCP",
    services: ["Cloud SQL", "AlloyDB", "Spanner", "BigQuery", "Database Migration Service", "Datastream", "Cloud Monitoring"],
    detail: "Managed relational services, globally distributed databases, analytics, migration and replication."
  }
];

const architectureNodes = [
  { id: "client", name: "Application client", description: "Applications and users initiate connections and submit SQL requests.", icon: Network },
  { id: "connection", name: "Connection layer", description: "Connection listeners, authentication, connection pooling and session management.", icon: Shield },
  { id: "query", name: "Query processing", description: "The engine parses SQL, validates objects, optimizes the query and creates an execution plan.", icon: Zap },
  { id: "memory", name: "Memory and cache", description: "Frequently accessed pages and execution structures are managed in memory.", icon: Layers },
  { id: "transaction", name: "Transaction and logs", description: "Transaction management, locks, redo or WAL records and durability mechanisms.", icon: RefreshCw },
  { id: "storage", name: "Persistent storage", description: "Data files, indexes, tablespaces and storage volumes persist database information.", icon: HardDrive },
  { id: "ha", name: "High availability", description: "Replication, standby systems, failover and disaster recovery protect service availability.", icon: Activity }
];

export default function TechnologyExplorer({
  onBack
}: {
  onBack: () => void;
}) {
  const [tab, setTab] = useState<"databases" | "cloud" | "onprem" | "architecture">("databases");
  const [selectedDb, setSelectedDb] = useState<Technology | null>(null);
  const [selectedTopic, setSelectedTopic] = useState<Technology["topics"][number] | null>(null);
  const [selectedCloud, setSelectedCloud] = useState<typeof cloudProviders[number] | null>(null);
  const [selectedNode, setSelectedNode] = useState(architectureNodes[0]);
  const [playing, setPlaying] = useState(false);
  const [step, setStep] = useState(0);

  const tabs = [
    ["databases", "Database systems"],
    ["cloud", "Cloud platforms"],
    ["onprem", "On-premises"],
    ["architecture", "Architecture"]
  ] as const;

  const reset = () => {
    setSelectedDb(null);
    setSelectedTopic(null);
    setSelectedCloud(null);
  };

  return (
    <section className="technology-explorer">
      <style>{`
        .technology-explorer{color:inherit}
        .te-tabs{display:flex;gap:8px;overflow-x:auto;margin:20px 0;padding-bottom:8px}
        .te-tab,.te-button{border:1px solid var(--border,#27344b);background:var(--surface,#111b2e);color:inherit;padding:11px 15px;border-radius:11px;cursor:pointer;font-weight:600;white-space:nowrap}
        .te-tab.active,.te-button.primary{background:#1768d5;border-color:#368aff;color:white}
        .te-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:15px}
        .te-card,.te-panel{background:var(--surface,#111b2e);border:1px solid var(--border,#27344b);border-radius:16px;padding:19px}
        .te-card{cursor:pointer;transition:transform .2s,border-color .2s}
        .te-card:hover{transform:translateY(-4px);border-color:#398bff}
        .te-card h3{margin:12px 0 7px}
        .te-muted{opacity:.72;line-height:1.65}
        .te-icon{width:43px;height:43px;display:grid;place-items:center;border-radius:13px;background:#173b68;color:#75b8ff}
        .te-back{display:flex;align-items:center;gap:8px;margin:15px 0}
        .te-topic{display:flex;align-items:center;justify-content:space-between;gap:10px;width:100%;text-align:left;margin:8px 0;padding:15px;border-radius:12px;border:1px solid var(--border,#27344b);background:var(--surface,#111b2e);color:inherit;cursor:pointer}
        .te-command{display:block;white-space:pre-wrap;overflow-wrap:anywhere;background:#07101e;border:1px solid #263a54;padding:12px;border-radius:9px;margin:9px 0;color:#9bd4ff;font-size:13px}
        .te-flow{display:grid;grid-template-columns:repeat(auto-fit,minmax(125px,1fr));gap:10px;align-items:stretch;margin:20px 0}
        .te-node{padding:15px 9px;border:1px solid #315273;background:#101f34;border-radius:13px;text-align:center;cursor:pointer;color:inherit;min-width:0}
        .te-node.selected{border:2px solid #48a5ff;background:#12345a;box-shadow:0 0 20px #268cff55}
        .te-node svg{display:block;margin:0 auto 9px}
        .te-node small{display:block;opacity:.7;margin-top:5px}
        .te-pulse{animation:tePulse 1.5s ease-in-out infinite}
        @keyframes tePulse{0%,100%{box-shadow:0 0 0 0 #3195ff33}50%{box-shadow:0 0 0 9px #3195ff00}}
        .te-progress{height:6px;background:#25364c;border-radius:8px;overflow:hidden;margin:12px 0}
        .te-progress span{display:block;height:100%;background:#3d9bff;transition:width .3s}
        @media(max-width:600px){.te-grid{grid-template-columns:1fr}.te-flow{grid-template-columns:repeat(2,minmax(0,1fr))}}
      `}</style>

      <div className="page-intro">
        <span className="section-kicker">DBAVERSE TECHNOLOGY ACADEMY</span>
        <h1>Explore technologies in depth</h1>
        <p>Database engines, cloud services, on-premises infrastructure and interactive architecture.</p>
      </div>

      <div className="te-tabs">
        {tabs.map(([id, label]) => (
          <button key={id} className={`te-tab ${tab === id ? "active" : ""}`} onClick={() => { setTab(id); reset(); }}>
            {label}
          </button>
        ))}
      </div>

      {(selectedDb || selectedCloud || selectedTopic) && (
        <button className="te-button te-back" onClick={() => {
          if (selectedTopic) setSelectedTopic(null);
          else reset();
        }}>
          <ArrowLeft size={17}/> Back
        </button>
      )}

      {tab === "databases" && !selectedDb && (
        <div className="te-grid">
          {technologies.map(db => (
            <button className="te-card" key={db.name} onClick={() => setSelectedDb(db)} style={{color:"inherit",textAlign:"left"}}>
              <div className="te-icon"><Database/></div>
              <h3>{db.name}</h3>
              <p className="te-muted">{db.category}</p>
              <p className="te-muted">{db.description}</p>
              <strong>Explore curriculum <ArrowRight size={15}/></strong>
            </button>
          ))}
        </div>
      )}

      {tab === "databases" && selectedDb && !selectedTopic && (
        <div className="te-panel">
          <span className="section-kicker">{selectedDb.category}</span>
          <h2>{selectedDb.name} learning curriculum</h2>
          <p className="te-muted">{selectedDb.description}</p>
          <div className="te-grid">
            {selectedDb.topics.map((topic, i) => (
              <button className="te-topic" key={topic.title} onClick={() => setSelectedTopic(topic)}>
                <span><small>MODULE {String(i + 1).padStart(2,"0")}</small><strong>{topic.title}</strong></span>
                <ChevronRight/>
              </button>
            ))}
          </div>
        </div>
      )}

      {tab === "databases" && selectedTopic && (
        <div className="te-panel">
          <span className="section-kicker">{selectedDb?.name} MODULE</span>
          <h2>{selectedTopic.title}</h2>
          <p className="te-muted">{selectedTopic.detail}</p>
          <h3><BookOpen size={18}/> Learning objectives</h3>
          <ul>
            <li>Understand the core concepts and architecture.</li>
            <li>Recognize important operational metrics and failure patterns.</li>
            <li>Practice diagnostic commands in a safe environment.</li>
            <li>Explain the impact, risk and verification of administrative changes.</li>
          </ul>
          <h3><Terminal size={18}/> Command reference</h3>
          {selectedTopic.commands.map(command => <code className="te-command" key={command}>{command}</code>)}
          <p className="te-muted">Commands are examples for learning. Validate permissions, version and environment before executing them on a real system.</p>
        </div>
      )}

      {tab === "cloud" && !selectedCloud && (
        <div className="te-grid">
          {cloudProviders.map(provider => (
            <button className="te-card" key={provider.short} onClick={() => setSelectedCloud(provider)} style={{color:"inherit",textAlign:"left"}}>
              <div className="te-icon"><Cloud/></div>
              <h3>{provider.name}</h3>
              <p className="te-muted">{provider.detail}</p>
              <strong>Explore services <ArrowRight size={15}/></strong>
            </button>
          ))}
        </div>
      )}

      {tab === "cloud" && selectedCloud && (
        <div className="te-panel">
          <span className="section-kicker">{selectedCloud.short} CLOUD DBA</span>
          <h2>{selectedCloud.name}</h2>
          <p className="te-muted">{selectedCloud.detail}</p>
          <h3>Database services and tools</h3>
          <div className="te-grid">
            {selectedCloud.services.map((service, i) => (
              <div className="te-card" key={service}>
                <div className="te-icon"><Database/></div>
                <strong>{service}</strong>
                <p className="te-muted">Service overview, architecture, DBA responsibilities, monitoring, backup, security and operational scenarios.</p>
                <small>Service {i + 1}</small>
              </div>
            ))}
          </div>
        </div>
      )}

      {tab === "onprem" && (
        <div className="te-panel">
          <span className="section-kicker">DATA CENTRE AND PRIVATE INFRASTRUCTURE</span>
          <h2>On-premises DBA engineering</h2>
          <p className="te-muted">Learn to operate databases on physical servers, virtual machines and private infrastructure.</p>
          <div className="te-grid">
            {[
              ["Server and operating systems","Linux, Windows Server, CPU, RAM, processes, services and patching."],
              ["Storage engineering","SAN, NAS, local disks, RAID, IOPS, throughput, latency and multipathing."],
              ["Networking","DNS, routing, firewalls, ports, load balancers, TLS and connectivity."],
              ["Virtualization","VMware, Hyper-V, virtual hardware, snapshots and capacity planning."],
              ["Clustering and HA","Failover clustering, quorum, fencing, cluster networking and availability."],
              ["Backup and DR","Backup infrastructure, recovery sites, RPO, RTO and disaster recovery testing."],
              ["Security and compliance","Access management, hardening, encryption, auditing and patch governance."],
              ["Monitoring and operations","Infrastructure monitoring, alerting, capacity, incident response and runbooks."]
            ].map(([title, detail]) => (
              <div className="te-card" key={title}>
                <div className="te-icon"><Server/></div>
                <h3>{title}</h3><p className="te-muted">{detail}</p>
              </div>
            ))}
          </div>
        </div>
      )}

      {tab === "architecture" && (
        <div className="te-panel">
          <span className="section-kicker">INTERACTIVE ARCHITECTURE LAB</span>
          <h2>How a database request travels</h2>
          <p className="te-muted">Select a component to understand its role. Play the animation to follow a request through a simplified database lifecycle.</p>
          <div className="te-flow">
            {architectureNodes.map((node, i) => {
              const Icon = node.icon;
              return (
                <button key={node.id} className={`te-node ${selectedNode.id === node.id ? "selected" : ""} ${playing && step === i ? "te-pulse" : ""}`} onClick={() => {setSelectedNode(node);setStep(i);setPlaying(false);}}>
                  <Icon size={23}/>
                  <strong>{node.name}</strong>
                  <small>Stage {i + 1}</small>
                </button>
              );
            })}
          </div>
          <div className="te-progress"><span style={{width:`${((step+1)/architectureNodes.length)*100}%`}}/></div>
          <div className="te-card">
            <span className="section-kicker">COMPONENT DETAILS</span>
            <h3>{selectedNode.name}</h3>
            <p className="te-muted">{selectedNode.description}</p>
            <div style={{display:"flex",gap:10,flexWrap:"wrap"}}>
              <button className="te-button primary" onClick={() => {setPlaying(!playing); if (!playing) setStep(0);}}>
                {playing ? <Pause size={16}/> : <Play size={16}/>} {playing ? "Pause" : "Play flow"}
              </button>
              <button className="te-button" onClick={() => {setPlaying(false);setStep(0);setSelectedNode(architectureNodes[0]);}}>
                Reset
              </button>
              <button className="te-button" onClick={() => {const next=(step+1)%architectureNodes.length;setStep(next);setSelectedNode(architectureNodes[next]);setPlaying(false);}}>
                Next component <ArrowRight size={15}/>
              </button>
            </div>
          </div>
          {playing && (
            <div className="te-muted" style={{marginTop:12}}>
              Animation step {step+1} of {architectureNodes.length}. The highlighted component represents the current stage.
            </div>
          )}
        </div>
      )}
    </section>
  );
}
