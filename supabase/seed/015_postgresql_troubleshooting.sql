
WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Production Troubleshooting'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Production Troubleshooting Methodology and Incident Triage'::text AS title,
        'postgresql-production-troubleshooting-methodology-incident-triage'::text AS slug,
        'A practical production DBA framework for incident detection, triage, evidence collection, diagnosis, mitigation, recovery, root cause analysis and prevention.'::text AS summary,
        75 AS estimated_minutes,
        'intermediate'::text AS difficulty,
        10 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. Why production troubleshooting requires a structured approach",
    "body": "Production troubleshooting is the disciplined process of identifying service-impacting database problems, understanding their causes, restoring service safely and preventing recurrence. A production DBA must avoid random parameter changes, unnecessary restarts and unverified assumptions. The priority is to protect data integrity while restoring the business service.",
    "key_points": [
      "Understand business impact before changing the database.",
      "Collect evidence before modifying configuration or terminating sessions.",
      "Distinguish symptoms from root causes.",
      "Use reversible and low-risk mitigation wherever possible.",
      "Verify application functionality after recovery.",
      "Document the incident and preventive actions."
    ],
    "dba_notes": "A database can be technically available while the business application is unavailable. Always evaluate database health together with application impact."
  },
  {
    "type": "concept",
    "title": "2. Understand incident severity and business impact",
    "body": "Incident severity should reflect the effect on business operations, users, data and service-level objectives. A single failed query may be low impact, while widespread connection failures or data integrity concerns can require immediate escalation.",
    "key_points": [
      "Critical: major business service unavailable or data integrity at risk.",
      "High: important functionality unavailable or severe degradation.",
      "Medium: limited functionality affected with a viable workaround.",
      "Low: minor issue with limited user or operational impact.",
      "Consider affected users, applications, databases, business processes and recovery time."
    ],
    "warning": "Use your organisation's approved incident severity matrix. Do not downgrade an incident simply because PostgreSQL reports that the server is running."
  },
  {
    "type": "concept",
    "title": "3. The production incident lifecycle",
    "body": "A consistent incident lifecycle prevents important investigation steps from being missed. The DBA should move from detection to triage, evidence collection, diagnosis, mitigation, recovery, validation and post-incident review.",
    "key_points": [
      "Detect: identify alerts, application failures or reported symptoms.",
      "Triage: establish severity, scope and business impact.",
      "Collect: preserve logs, metrics, timestamps and database evidence.",
      "Diagnose: test hypotheses and identify the most likely root cause.",
      "Mitigate: reduce impact using an approved safe action.",
      "Recover: restore normal service and validate functionality.",
      "Review: document root cause and preventive improvements."
    ],
    "example": "If applications cannot connect, first establish whether the database is unavailable, connections are exhausted, authentication is failing or a network dependency is broken."
  },
  {
    "type": "command",
    "title": "4. Establish database availability and basic health",
    "body": "Start with read-only checks to understand whether PostgreSQL is accepting connections and whether the current session can execute SQL.",
    "commands": [
      {
        "label": "Check server version and current database",
        "code": "SELECT version(), current_database(), current_user;",
        "explanation": "Confirms the server version, connected database and current role."
      },
      {
        "label": "Check current timestamp and server uptime context",
        "code": "SELECT now() AS database_time, pg_postmaster_start_time() AS server_started_at;",
        "explanation": "Helps correlate database activity with incident timelines and possible recent restarts."
      },
      {
        "label": "Check whether the current session is in recovery",
        "code": "SELECT pg_is_in_recovery();",
        "explanation": "Returns true on a standby server and false on a primary server."
      }
    ],
    "expected_output": "The queries should return server information, timestamps and the recovery status. A successful query confirms that the current connection can communicate with PostgreSQL, not that every application workload is healthy.",
    "dba_notes": "A standby returning true from pg_is_in_recovery() is normal. Interpret the result according to the expected database role."
  },
  {
    "type": "command",
    "title": "5. Capture active sessions and wait events",
    "body": "The pg_stat_activity view is one of the most useful first diagnostic sources during a production incident. It shows sessions, query states, wait events and transaction timing.",
    "commands": [
      {
        "label": "Inspect active sessions",
        "code": "SELECT pid, usename, application_name, client_addr, state, wait_event_type, wait_event, now() - query_start AS query_duration, LEFT(query, 500) AS query_text FROM pg_stat_activity WHERE pid <> pg_backend_pid() ORDER BY query_start NULLS LAST;",
        "explanation": "Identifies active sessions and their wait conditions. Query text visibility depends on permissions."
      },
      {
        "label": "Summarise session states",
        "code": "SELECT state, count(*) AS session_count FROM pg_stat_activity GROUP BY state ORDER BY session_count DESC;",
        "explanation": "Shows the distribution of active, idle and other session states."
      },
      {
        "label": "Inspect database connection limits",
        "code": "SHOW max_connections;",
        "explanation": "Displays the configured maximum number of concurrent connections."
      }
    ],
    "expected_output": "Look for unusually high session counts, long-running queries, sessions waiting on locks and unexpected application names.",
    "warning": "Do not terminate sessions simply because they appear old. Confirm ownership, transaction impact and business approval before taking action."
  },
  {
    "type": "concept",
    "title": "6. Build a reliable evidence timeline",
    "body": "A timeline helps connect database symptoms with application deployments, configuration changes, infrastructure events and scheduled jobs. Record timestamps consistently and account for differences between application, operating system and database time zones.",
    "key_points": [
      "Record the first known failure time and detection time.",
      "Capture the last known healthy time.",
      "Record affected database names and application services.",
      "Identify recent releases, migrations and configuration changes.",
      "Preserve relevant PostgreSQL logs and monitoring metrics.",
      "Record every mitigation action and its timestamp."
    ],
    "dba_notes": "Avoid relying only on memory or a single screenshot. Preserve evidence before log rotation or temporary conditions remove useful information."
  },
  {
    "type": "command",
    "title": "7. Inspect PostgreSQL logging configuration",
    "body": "PostgreSQL logs can provide evidence of authentication failures, crashes, checkpoints, deadlocks, connection problems and other operational events.",
    "commands": [
      {
        "label": "Identify the logging collector configuration",
        "code": "SHOW logging_collector;",
        "explanation": "Shows whether PostgreSQL's logging collector is enabled."
      },
      {
        "label": "Inspect the configured log destination",
        "code": "SHOW log_destination;",
        "explanation": "Shows the configured destination such as stderr, csvlog or jsonlog."
      },
      {
        "label": "Inspect the log directory setting",
        "code": "SHOW log_directory;",
        "explanation": "Shows the configured log directory. Relative paths are interpreted in relation to the data directory."
      },
      {
        "label": "Inspect the log filename pattern",
        "code": "SHOW log_filename;",
        "explanation": "Displays the configured log file naming pattern."
      }
    ],
    "expected_output": "The results identify important logging settings. Actual log access depends on the operating system, managed database service and DBA permissions.",
    "dba_notes": "Cloud-managed PostgreSQL services may expose logs through a provider console or logging service rather than direct filesystem access."
  },
  {
    "type": "troubleshooting",
    "title": "8. Separate symptoms from possible root causes",
    "body": "A symptom is an observable failure. A root cause is the underlying condition that produced it. Multiple root causes can create similar symptoms, so diagnosis should be based on evidence rather than assumptions.",
    "symptoms": [
      "Applications report database connection failures.",
      "Queries are slower than their normal baseline.",
      "Users report intermittent timeouts.",
      "The database has unusually high CPU or storage activity.",
      "Transactions remain blocked for long periods.",
      "Replication or backup monitoring reports failures."
    ],
    "diagnosis": "Classify the symptom first, then investigate the relevant database, application, operating system and infrastructure signals. Compare current measurements against a known healthy baseline.",
    "possible_root_causes": [
      "Connection exhaustion or connection pool misconfiguration.",
      "Lock contention or long-running transactions.",
      "Poor query plans or missing suitable indexes.",
      "Insufficient memory or excessive disk I/O.",
      "Storage capacity exhaustion.",
      "Replication, network or authentication failures.",
      "Recent application releases or database configuration changes."
    ],
    "verification": "A suspected cause should be supported by evidence and should explain the observed symptoms and incident timeline."
  },
  {
    "type": "concept",
    "title": "9. Safe mitigation and change control",
    "body": "Mitigation aims to reduce business impact while a complete root-cause investigation continues. A mitigation is not necessarily a permanent fix. Every production action should consider risk, reversibility, data integrity and the organisation's change-control process.",
    "key_points": [
      "Prefer read-only diagnostics before state-changing operations.",
      "Confirm the target environment and database role.",
      "Assess the effect on active transactions and application workloads.",
      "Use an approved rollback or recovery plan.",
      "Communicate expected impact before executing disruptive changes.",
      "Verify the outcome immediately after the action."
    ],
    "warning": "Avoid restarting PostgreSQL, changing max_connections, killing sessions, deleting files or promoting a standby without confirming the situation and following the approved recovery procedure."
  },
  {
    "type": "troubleshooting",
    "title": "10. When an incident does not have an obvious cause",
    "body": "Some production incidents involve multiple contributing conditions. For example, a deployment may increase connection usage while a long-running transaction prevents connections from becoming available. Investigate interacting components rather than stopping at the first abnormal metric.",
    "diagnostic_steps": [
      "Confirm whether the issue affects one application or multiple applications.",
      "Compare database metrics with the normal baseline.",
      "Check active sessions, wait events and transaction ages.",
      "Review PostgreSQL logs around the incident timeline.",
      "Compare recent application and infrastructure changes.",
      "Test each hypothesis against the collected evidence.",
      "Escalate when the suspected cause involves infrastructure or application ownership."
    ],
    "possible_root_causes": [
      "Multiple independent issues occurring together.",
      "A workload change exposing an existing capacity limitation.",
      "A monitoring blind spot or misleading alert.",
      "A dependency failure outside the database.",
      "A configuration change with delayed effects."
    ]
  },
  {
    "type": "exercise",
    "title": "11. Practical incident triage exercise",
    "body": "Scenario: An application team reports that users are experiencing intermittent database timeouts. PostgreSQL is responding to some connections, but the application reports failed requests. You are the on-call DBA.",
    "tasks": [
      "Assign an initial incident severity and explain your reasoning.",
      "List the first five pieces of evidence you would collect.",
      "Run the read-only pg_stat_activity queries from this lesson.",
      "Determine whether session counts or wait events appear abnormal.",
      "Inspect PostgreSQL logging settings and identify where logs are available.",
      "Create at least three possible root-cause hypotheses.",
      "Describe a safe mitigation and the checks required before executing it.",
      "Define how you would confirm that application service has recovered."
    ],
    "success_criteria": "The learner produces an evidence-based incident timeline, separates symptoms from causes, avoids unapproved destructive actions and defines measurable recovery checks."
  },
  {
    "type": "interview",
    "title": "12. Production DBA troubleshooting interview questions",
    "questions": [
      {
        "question": "What is the difference between an incident symptom and its root cause?",
        "answer": "A symptom is an observable effect such as a timeout. The root cause is the underlying condition responsible for that effect, such as connection exhaustion or lock contention."
      },
      {
        "question": "What would you check first when an application reports PostgreSQL connection failures?",
        "answer": "Establish scope and impact, verify database availability, inspect connection counts and pg_stat_activity, review authentication and PostgreSQL logs, and compare application connection-pool behaviour."
      },
      {
        "question": "Why should a DBA collect evidence before restarting PostgreSQL?",
        "answer": "A restart can remove valuable runtime evidence, interrupt transactions and cause additional service impact. Evidence collection helps identify the cause and select a safer recovery action."
      },
      {
        "question": "How do you know that a production incident is resolved?",
        "answer": "Confirm database health, application connectivity, successful business transactions, recovery of relevant metrics, absence of recurring errors and agreement from the affected service owners."
      },
      {
        "question": "What should a post-incident review contain?",
        "answer": "It should document business impact, timeline, detection, root cause, contributing factors, mitigation, recovery evidence, communication and measurable preventive actions."
      }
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


WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Production Troubleshooting'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Connection Exhaustion, Authentication and Application Connectivity'::text AS title,
        'postgresql-connection-exhaustion-authentication-application-connectivity'::text AS slug,
        'Diagnose PostgreSQL connection exhaustion, authentication failures, connection pool problems, network connectivity and application database access incidents.'::text AS summary,
        70 AS estimated_minutes,
        'intermediate'::text AS difficulty,
        20 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. Understanding PostgreSQL connection architecture",
    "body": "PostgreSQL uses a process-based connection model. A client connection is normally handled by a PostgreSQL backend process. Every application connection consumes server resources, including memory and process overhead. Connection management is therefore an important production DBA responsibility.",
    "key_points": [
      "Each established client connection normally has a dedicated backend process.",
      "max_connections controls the maximum number of concurrent connections.",
      "Reserved connection slots may be available for privileged recovery access.",
      "Applications often use connection pools to reuse database connections.",
      "Excessive connections can increase memory consumption and operational overhead."
    ],
    "dba_notes": "Connection limits should be designed according to workload, memory, application architecture and available connection-pooling infrastructure."
  },
  {
    "type": "concept",
    "title": "2. Recognising connection exhaustion",
    "body": "Connection exhaustion occurs when applications cannot establish additional database sessions because available connection capacity has been consumed.",
    "symptoms": [
      "Applications report too many connections.",
      "New database connections fail intermittently.",
      "Application requests time out while waiting for a database connection.",
      "Monitoring shows connection usage close to the configured limit.",
      "Some administrative connections still work while application connections fail."
    ],
    "possible_root_causes": [
      "Application connection pools are configured too large.",
      "Connections are not returned to the pool.",
      "Long-running or idle transactions retain sessions.",
      "A sudden application traffic increase creates additional demand.",
      "Multiple application instances independently allocate large pools.",
      "A connection leak causes session counts to grow over time."
    ]
  },
  {
    "type": "command",
    "title": "3. Check configured and current connection usage",
    "body": "Use the following read-only queries to understand the configured connection capacity and current session usage.",
    "commands": [
      {
        "label": "Check maximum connections",
        "code": "SHOW max_connections;",
        "explanation": "Returns the configured maximum number of concurrent connections."
      },
      {
        "label": "Count all current sessions",
        "code": "SELECT count(*) AS total_connections FROM pg_stat_activity;",
        "explanation": "Counts sessions visible in pg_stat_activity, including the current session."
      },
      {
        "label": "Count sessions by state",
        "code": "SELECT state, count(*) AS session_count FROM pg_stat_activity GROUP BY state ORDER BY session_count DESC;",
        "explanation": "Helps identify whether sessions are active, idle or idle in transaction."
      },
      {
        "label": "Count sessions by application",
        "code": "SELECT COALESCE(application_name, 'unknown') AS application_name, count(*) AS session_count FROM pg_stat_activity GROUP BY application_name ORDER BY session_count DESC;",
        "explanation": "Identifies applications contributing most heavily to connection usage."
      }
    ],
    "expected_output": "Compare total sessions with max_connections and investigate unexpected growth or concentration from a particular application.",
    "dba_notes": "Monitoring roles may see restricted information depending on PostgreSQL permissions. Reserved connection slots also affect the number of connections available to ordinary users."
  },
  {
    "type": "command",
    "title": "4. Identify long-running and idle transactions",
    "body": "Idle sessions are not automatically a problem. However, idle-in-transaction sessions can retain locks and prevent cleanup of old row versions. Long-running transactions may also contribute to operational pressure.",
    "commands": [
      {
        "label": "Find idle transactions",
        "code": "SELECT pid, usename, application_name, client_addr, state, now() - xact_start AS transaction_age, now() - state_change AS idle_duration, LEFT(query, 300) AS last_query FROM pg_stat_activity WHERE state = 'idle in transaction' ORDER BY xact_start;",
        "explanation": "Identifies sessions that have an open transaction but are not currently executing a query."
      },
      {
        "label": "Find long-running active queries",
        "code": "SELECT pid, usename, application_name, now() - query_start AS query_age, wait_event_type, wait_event, LEFT(query, 300) AS query_text FROM pg_stat_activity WHERE state = 'active' AND query_start IS NOT NULL ORDER BY query_start;",
        "explanation": "Shows active queries ordered by their start time."
      },
      {
        "label": "Inspect connection state by database and user",
        "code": "SELECT datname, usename, state, count(*) AS sessions FROM pg_stat_activity GROUP BY datname, usename, state ORDER BY sessions DESC;",
        "explanation": "Helps identify which database and role contribute to session usage."
      }
    ],
    "warning": "Do not terminate idle or long-running sessions without checking transaction ownership, application impact and business approval."
  },
  {
    "type": "concept",
    "title": "5. Application connection pool troubleshooting",
    "body": "Connection pools maintain reusable database connections so applications do not need to create a new physical database connection for every request. Incorrect pool sizing or connection lifecycle management can cause connection exhaustion.",
    "key_points": [
      "Calculate the maximum possible connections across all application instances.",
      "Include background workers, scheduled jobs and administrative clients.",
      "Review pool maximum size and minimum idle settings.",
      "Investigate connections that are not returned after application requests.",
      "Check pool acquisition timeouts and connection lifetime settings.",
      "Monitor pool waiting requests as well as PostgreSQL session counts."
    ],
    "example": "If 8 application instances each allow 30 database connections, the application fleet can request up to 240 connections. Additional reporting jobs and administrative sessions increase the total demand.",
    "dba_notes": "Pool limits should be considered across the entire application fleet, not configured independently without a shared connection budget."
  },
  {
    "type": "troubleshooting",
    "title": "6. Diagnose the too many connections error",
    "body": "The PostgreSQL error 'too many connections' indicates that the server cannot accept another ordinary connection within the configured connection capacity.",
    "symptoms": [
      "New application connections fail.",
      "PostgreSQL logs contain connection-limit errors.",
      "Existing application sessions may continue working.",
      "Administrative access may be limited depending on reserved connection availability."
    ],
    "diagnostic_steps": [
      "Confirm the error timestamp and affected applications.",
      "Check max_connections and current session counts.",
      "Group sessions by application_name, username and database.",
      "Identify idle-in-transaction sessions and long-running work.",
      "Check application pool sizing and number of application instances.",
      "Determine whether traffic increased or a connection leak occurred.",
      "Coordinate an approved mitigation with application owners."
    ],
    "possible_root_causes": [
      "Connection pool capacity exceeds the database connection budget.",
      "Application connections are leaking.",
      "A traffic spike causes a temporary connection surge.",
      "Long-running transactions prevent sessions from being released.",
      "A monitoring or batch process creates unexpected sessions."
    ],
    "resolution": "Depending on evidence, reduce excessive application pool demand, correct connection leaks, control incoming workload or introduce an appropriate pooling layer. Increasing max_connections should not be the automatic first response.",
    "verification": "Confirm new application connections succeed, session counts return to an expected range and application pool waiting times decrease."
  },
  {
    "type": "concept",
    "title": "7. PostgreSQL authentication architecture",
    "body": "PostgreSQL authentication determines whether a client is allowed to establish a database session. Authentication rules are primarily configured in pg_hba.conf, while role properties and passwords are managed within PostgreSQL.",
    "key_points": [
      "Client authentication rules are evaluated using connection type, database, user and client address.",
      "The first matching pg_hba.conf rule is used.",
      "A matching rule that fails authentication does not cause PostgreSQL to try later rules.",
      "Password authentication methods include SCRAM-SHA-256.",
      "Role permissions are separate from authentication success.",
      "Managed database platforms may provide additional identity and network controls."
    ],
    "dba_notes": "Successful authentication does not guarantee permission to access a particular schema, table or operation."
  },
  {
    "type": "command",
    "title": "8. Inspect authentication configuration",
    "body": "These queries help identify the active authentication configuration and inspect effective settings.",
    "commands": [
      {
        "label": "Find the active HBA file",
        "code": "SHOW hba_file;",
        "explanation": "Displays the configured pg_hba.conf file location."
      },
      {
        "label": "Inspect authentication rules",
        "code": "SELECT line_number, type, database, user_name, address, auth_method, error FROM pg_hba_file_rules ORDER BY line_number;",
        "explanation": "Shows parsed HBA rules and parsing errors. Access and column availability should be checked for the installed PostgreSQL version."
      },
      {
        "label": "Inspect password encryption setting",
        "code": "SHOW password_encryption;",
        "explanation": "Displays the configured default password encryption method for newly set passwords."
      },
      {
        "label": "Check whether HBA rules contain errors",
        "code": "SELECT line_number, error FROM pg_hba_file_rules WHERE error IS NOT NULL ORDER BY line_number;",
        "explanation": "Identifies configuration parsing errors in the HBA file."
      }
    ],
    "warning": "Do not expose password hashes, credentials or sensitive connection details in support tickets or public logs."
  },
  {
    "type": "troubleshooting",
    "title": "9. Diagnose password authentication failures",
    "body": "Password authentication failures can result from an incorrect password, an unexpected authentication rule, a role configuration issue or an application using outdated credentials.",
    "symptoms": [
      "Password authentication failed for user.",
      "Applications fail after credential rotation.",
      "One application fails while another can connect.",
      "Authentication behaviour changes after an HBA modification."
    ],
    "diagnostic_steps": [
      "Confirm the exact database username and target database.",
      "Identify the client address and connection type.",
      "Review PostgreSQL logs for the authentication error.",
      "Inspect matching pg_hba.conf rules.",
      "Confirm that the intended role exists and can log in.",
      "Check whether the application uses the latest approved credentials.",
      "Validate access through an approved secure connection test."
    ],
    "possible_root_causes": [
      "Incorrect or expired application credentials.",
      "A different HBA rule matches the connection.",
      "The role does not have LOGIN capability.",
      "A password rotation was not applied consistently.",
      "A client is connecting to the wrong database or environment."
    ],
    "resolution": "Correct the identified authentication or credential issue through the approved security process. Avoid placing passwords directly in SQL scripts, source control or command history.",
    "verification": "Confirm successful authentication using the intended application identity and test the required database operation."
  },
  {
    "type": "troubleshooting",
    "title": "10. Diagnose connection timeout and network failures",
    "body": "A connection timeout is not necessarily a PostgreSQL authentication problem. The client may fail before PostgreSQL receives the connection request.",
    "symptoms": [
      "Connection attempts time out.",
      "The application cannot reach the database endpoint.",
      "Some network locations can connect while others cannot.",
      "The issue occurs after firewall, routing or DNS changes."
    ],
    "diagnostic_steps": [
      "Confirm the database hostname and port.",
      "Check DNS resolution from the application environment.",
      "Verify routing and firewall rules.",
      "Check security groups, network ACLs and database access policies.",
      "Confirm PostgreSQL is listening on the expected interface and port where applicable.",
      "Compare connectivity from the application host with an approved diagnostic host.",
      "Review database logs to determine whether connection attempts reached PostgreSQL."
    ],
    "possible_root_causes": [
      "DNS resolution problems.",
      "Firewall or security group restrictions.",
      "Incorrect database endpoint or port.",
      "Routing or VPN connectivity failure.",
      "PostgreSQL listener configuration.",
      "Managed service network access policy changes."
    ],
    "dba_notes": "If PostgreSQL has no corresponding log entry, investigate the client and network path before assuming that database authentication is failing."
  },
  {
    "type": "command",
    "title": "11. Check PostgreSQL listener and network settings",
    "body": "The following read-only SQL statements help inspect listener-related configuration.",
    "commands": [
      {
        "label": "Check listening port",
        "code": "SHOW port;",
        "explanation": "Displays the configured PostgreSQL TCP port."
      },
      {
        "label": "Check listening interfaces",
        "code": "SHOW listen_addresses;",
        "explanation": "Shows which network interfaces PostgreSQL is configured to listen on."
      },
      {
        "label": "Check SSL configuration",
        "code": "SHOW ssl;",
        "explanation": "Shows whether PostgreSQL SSL support is enabled."
      },
      {
        "label": "Inspect current client addresses",
        "code": "SELECT client_addr, count(*) AS connections FROM pg_stat_activity GROUP BY client_addr ORDER BY connections DESC;",
        "explanation": "Shows the distribution of current sessions by client address."
      }
    ],
    "dba_notes": "On managed PostgreSQL services, listener and network settings may be controlled by the provider rather than directly through server configuration files."
  },
  {
    "type": "concept",
    "title": "12. Connection pooling with PgBouncer",
    "body": "PgBouncer is a lightweight connection pooler commonly used with PostgreSQL. It can reduce the number of direct PostgreSQL backend connections by reusing server connections across client requests.",
    "key_points": [
      "Session pooling assigns a server connection for the duration of a client session.",
      "Transaction pooling returns the server connection after a transaction completes.",
      "Statement pooling has stricter transaction and session-feature limitations.",
      "Application compatibility must be assessed before selecting a pooling mode.",
      "Monitor both client connections and backend PostgreSQL connections.",
      "Pool sizing and queue timeouts must be designed for the workload."
    ],
    "warning": "Transaction pooling can affect applications that rely on session-level state, temporary objects, session settings or prepared statement behaviour. Validate application compatibility before deployment."
  },
  {
    "type": "exercise",
    "title": "13. Practical connection exhaustion investigation",
    "body": "Scenario: A production application reports intermittent connection failures. The PostgreSQL server remains online. You discover that a large number of sessions belong to the same application_name.",
    "tasks": [
      "Retrieve max_connections and the current session count.",
      "Group connections by application_name and state.",
      "Identify any idle-in-transaction sessions.",
      "Explain how application pool size multiplied by instance count affects total demand.",
      "List evidence needed to confirm a connection leak.",
      "Describe a safe mitigation without immediately restarting PostgreSQL.",
      "Define the metrics you would monitor after mitigation."
    ],
    "success_criteria": "The learner identifies connection demand, distinguishes idle sessions from problematic transactions, proposes a safe mitigation and explains how recovery will be validated."
  },
  {
    "type": "interview",
    "title": "14. Production connectivity interview questions",
    "questions": [
      {
        "question": "What is the difference between max_connections and an application connection pool limit?",
        "answer": "max_connections limits concurrent PostgreSQL connections, while an application pool limit controls how many connections a particular application or pool can use. The combined demand from all clients must fit within database capacity."
      },
      {
        "question": "Why can increasing max_connections make performance worse?",
        "answer": "More backend processes consume resources and can increase memory pressure, scheduling overhead and contention. Increasing the setting without capacity analysis can worsen an overloaded server."
      },
      {
        "question": "How does PostgreSQL select an authentication rule?",
        "answer": "PostgreSQL uses the first pg_hba.conf rule that matches the connection type, database, username and client address. It does not continue searching later rules after authentication fails."
      },
      {
        "question": "What is the difference between connection refused and connection timed out?",
        "answer": "Connection refused usually indicates that the target actively rejected the connection or no service is listening. A timeout generally indicates that a response did not arrive within the expected period, often due to network or filtering issues."
      },
      {
        "question": "Why are idle-in-transaction sessions important?",
        "answer": "They retain open transactions and can hold locks and old transaction snapshots, contributing to blocking and delayed vacuum cleanup."
      },
      {
        "question": "When would you consider PgBouncer?",
        "answer": "When application connection demand creates excessive direct PostgreSQL connections or connection setup overhead. Pooling mode must be compatible with application session behaviour."
      }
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


WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Production Troubleshooting'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL CPU, Memory, Disk I/O and Storage Performance Incidents'::text AS title,
        'postgresql-cpu-memory-disk-io-storage-performance-incidents'::text AS slug,
        'Diagnose production performance incidents involving CPU saturation, memory pressure, disk latency, I/O bottlenecks, storage capacity and PostgreSQL resource consumption.'::text AS summary,
        75 AS estimated_minutes,
        'advanced'::text AS difficulty,
        30 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. Understanding PostgreSQL resource bottlenecks",
    "body": "PostgreSQL performance depends on several interconnected resources. CPU executes query processing and background work, memory supports shared buffers and backend operations, storage provides persistent database files and WAL, and the operating system manages processes and I/O. A bottleneck in one resource can affect the entire application.",
    "key_points": [
      "CPU saturation can increase query execution and scheduling delays.",
      "Memory pressure can cause excessive disk reads, swapping or process termination.",
      "High storage latency can slow reads, writes, checkpoints and WAL activity.",
      "Storage capacity exhaustion can interrupt database operations.",
      "Network latency can appear as slow database response even when server resources are healthy.",
      "Multiple resource bottlenecks can occur simultaneously."
    ],
    "dba_notes": "Do not assume that high CPU, memory or disk usage automatically indicates a database defect. Compare measurements with workload patterns and a healthy baseline."
  },
  {
    "type": "concept",
    "title": "2. Establish a performance baseline",
    "body": "A performance baseline describes normal resource consumption during representative business periods. Without a baseline, an unusual metric may be difficult to distinguish from normal workload behaviour.",
    "key_points": [
      "Record normal CPU utilisation and load patterns.",
      "Track available memory, swap activity and cache behaviour.",
      "Measure storage throughput, latency and queue depth.",
      "Monitor database size and filesystem free capacity.",
      "Track query throughput, transaction rates and connection counts.",
      "Compare business peak hours with quiet periods.",
      "Record changes after deployments and maintenance activities."
    ],
    "dba_notes": "A baseline should include workload context. A database using high CPU during a known reporting window may be healthy if response times and service objectives remain acceptable."
  },
  {
    "type": "command",
    "title": "3. Identify CPU-intensive database activity",
    "body": "PostgreSQL exposes query activity and statistics that can help identify workload contributors. Operating-system tools are also required to determine actual CPU utilisation.",
    "commands": [
      {
        "label": "Inspect active queries",
        "code": "SELECT pid, usename, application_name, state, now() - query_start AS duration, wait_event_type, wait_event, LEFT(query, 500) AS query_text FROM pg_stat_activity WHERE state = 'active' ORDER BY query_start;",
        "explanation": "Shows currently executing queries and their wait events."
      },
      {
        "label": "Inspect database transaction activity",
        "code": "SELECT datname, xact_commit, xact_rollback, blks_read, blks_hit, tup_returned, tup_fetched, tup_inserted, tup_updated, tup_deleted FROM pg_stat_database WHERE datname IS NOT NULL ORDER BY datname;",
        "explanation": "Provides cumulative database workload and block statistics."
      },
      {
        "label": "Inspect database cache hit ratio",
        "code": "SELECT datname, round(100.0 * blks_hit / NULLIF(blks_hit + blks_read, 0), 2) AS cache_hit_percent FROM pg_stat_database WHERE datname IS NOT NULL ORDER BY datname;",
        "explanation": "Calculates a shared-buffer hit ratio from database statistics. Interpret it alongside workload and actual storage latency."
      }
    ],
    "expected_output": "Identify active workload, database activity and cache statistics. These are cumulative or instantaneous observations and should be compared over time.",
    "dba_notes": "A high cache hit ratio does not prove that every query is efficient. Sequential scans and inefficient query plans can still consume significant CPU."
  },
  {
    "type": "concept",
    "title": "4. CPU saturation and common causes",
    "body": "CPU saturation occurs when available processor capacity cannot keep up with workload demand. PostgreSQL can consume CPU through query execution, sorting, hashing, parallel workers, vacuum operations and background processes.",
    "possible_root_causes": [
      "A sudden increase in concurrent application requests.",
      "Expensive queries performing large scans or joins.",
      "Inefficient execution plans or missing suitable indexes.",
      "Excessive parallel query activity.",
      "High-frequency reporting or batch jobs.",
      "Autovacuum and maintenance competing with application workloads.",
      "A database host with insufficient CPU capacity."
    ],
    "diagnostic_steps": [
      "Check operating-system CPU utilisation and load.",
      "Identify active queries and their execution duration.",
      "Compare query workload against normal business periods.",
      "Inspect execution plans for expensive operations.",
      "Review parallel worker activity and configuration.",
      "Check whether maintenance or scheduled jobs overlap with peak traffic."
    ]
  },
  {
    "type": "command",
    "title": "5. Investigate CPU usage at the operating-system level",
    "body": "Database SQL statistics cannot fully explain host-level CPU saturation. On self-managed Linux PostgreSQL servers, approved operating-system monitoring commands provide additional evidence.",
    "commands": [
      {
        "label": "View process CPU and memory usage",
        "code": "ps -eo pid,ppid,%cpu,%mem,stat,comm --sort=-%cpu | head -20",
        "explanation": "Lists processes using the most CPU. Match process IDs with PostgreSQL backend information carefully."
      },
      {
        "label": "View CPU and load information",
        "code": "uptime",
        "explanation": "Shows system uptime and load averages."
      },
      {
        "label": "View live process activity",
        "code": "top",
        "explanation": "Provides live CPU, memory and process information."
      },
      {
        "label": "View CPU details",
        "code": "lscpu",
        "explanation": "Displays processor architecture and CPU configuration."
      }
    ],
    "warning": "These commands apply to Linux environments where you have authorised shell access. Managed database services may expose equivalent metrics through provider monitoring dashboards."
  },
  {
    "type": "troubleshooting",
    "title": "6. CPU saturation incident investigation",
    "body": "Scenario: PostgreSQL application response times increase during business hours. CPU utilisation remains high and several queries are running for much longer than usual.",
    "symptoms": [
      "High CPU utilisation on database hosts.",
      "Increasing query response times.",
      "Application requests waiting for database responses.",
      "High database activity during peak traffic.",
      "CPU usage increases after a deployment or workload change."
    ],
    "diagnostic_steps": [
      "Confirm CPU utilisation and load at the operating-system or cloud monitoring level.",
      "Check pg_stat_activity for active queries.",
      "Identify query patterns and affected application names.",
      "Review EXPLAIN plans for expensive queries.",
      "Check for parallel query and maintenance workload overlap.",
      "Compare current workload with the historical baseline.",
      "Identify whether the issue is query-specific or host-wide."
    ],
    "resolution": "Possible corrective actions include query optimisation, workload scheduling, correcting inefficient application requests, adjusting resource allocation or reviewing parallel execution settings. Validate each change before production implementation.",
    "verification": "Confirm CPU utilisation returns to an expected range, query latency improves and business transactions complete successfully."
  },
  {
    "type": "concept",
    "title": "7. PostgreSQL memory architecture",
    "body": "PostgreSQL memory is allocated through several mechanisms. shared_buffers is the main shared memory cache. Each backend can also use memory for operations such as sorts and hashes, influenced by settings including work_mem. Other allocations include maintenance_work_mem and operating-system filesystem cache.",
    "key_points": [
      "shared_buffers controls PostgreSQL shared buffer allocation.",
      "work_mem can be consumed by individual sort or hash operations.",
      "One query may use multiple work_mem allocations.",
      "maintenance_work_mem supports maintenance operations.",
      "The operating system also uses memory for filesystem caching.",
      "Excessive memory demand can cause swapping or operating-system pressure."
    ],
    "warning": "work_mem is not a fixed per-session memory reservation. A single complex query may have several operations that each use memory."
  },
  {
    "type": "command",
    "title": "8. Inspect PostgreSQL memory settings",
    "body": "Use SQL to inspect effective memory-related settings before investigating memory pressure.",
    "commands": [
      {
        "label": "Check shared buffers",
        "code": "SHOW shared_buffers;",
        "explanation": "Displays PostgreSQL shared buffer allocation."
      },
      {
        "label": "Check work memory",
        "code": "SHOW work_mem;",
        "explanation": "Displays the default memory limit for applicable query operations."
      },
      {
        "label": "Check maintenance memory",
        "code": "SHOW maintenance_work_mem;",
        "explanation": "Displays memory available to applicable maintenance operations."
      },
      {
        "label": "Check effective cache size",
        "code": "SHOW effective_cache_size;",
        "explanation": "Displays the planner's estimate of available cache; it is not a direct memory allocation."
      },
      {
        "label": "Inspect memory settings together",
        "code": "SELECT name, setting, unit, source, pending_restart FROM pg_settings WHERE name IN ('shared_buffers', 'work_mem', 'maintenance_work_mem', 'effective_cache_size', 'max_connections') ORDER BY name;",
        "explanation": "Shows current values, configuration sources and restart status."
      }
    ],
    "dba_notes": "Parameter changes should be based on total host memory, concurrent workload and provider limitations rather than generic tuning recommendations."
  },
  {
    "type": "troubleshooting",
    "title": "9. Diagnose memory pressure and swapping",
    "body": "Memory pressure occurs when available physical memory is insufficient for operating-system and database demands. Heavy swapping can significantly increase query latency because memory pages must be moved between RAM and storage.",
    "symptoms": [
      "Slow database response despite moderate CPU utilisation.",
      "High swap usage or swap-in and swap-out activity.",
      "Operating-system memory pressure alerts.",
      "PostgreSQL processes being terminated by the operating system.",
      "Unpredictable latency during concurrent query execution."
    ],
    "diagnostic_steps": [
      "Inspect available memory and swap at the operating-system level.",
      "Review PostgreSQL shared_buffers, work_mem and maintenance_work_mem.",
      "Estimate concurrent query operations rather than counting sessions alone.",
      "Check for large sorts, hashes and memory-intensive reports.",
      "Review operating-system logs for out-of-memory events.",
      "Compare memory pressure with application workload and maintenance schedules."
    ],
    "possible_root_causes": [
      "work_mem is too large for actual query concurrency.",
      "Too many simultaneous memory-intensive operations.",
      "Insufficient physical memory for database and operating-system demand.",
      "Unexpected reporting or batch workloads.",
      "Memory consumption from other services on the same host."
    ],
    "resolution": "Control excessive workload, correct application concurrency, review memory settings and increase capacity when supported by evidence. Do not blindly increase work_mem.",
    "verification": "Monitor available memory, swap activity, query latency and operating-system pressure after the corrective action."
  },
  {
    "type": "concept",
    "title": "10. Disk I/O performance and latency",
    "body": "PostgreSQL depends on storage for database reads, writes, WAL and temporary files. High I/O latency can increase query response time, slow checkpoints and affect transaction throughput even when CPU utilisation is not high.",
    "key_points": [
      "Read latency affects queries requiring storage access.",
      "Write latency affects data pages, WAL and checkpoint activity.",
      "Sequential workloads and random workloads have different I/O characteristics.",
      "Storage throughput and IOPS are capacity measurements, not substitutes for latency.",
      "Queue depth can indicate competing I/O demand.",
      "Cloud storage performance may depend on provisioned capacity and service limits."
    ],
    "possible_root_causes": [
      "Storage throughput or IOPS limits reached.",
      "High random read or write workload.",
      "Checkpoint bursts.",
      "Heavy temporary file activity.",
      "Competing operating-system or database workloads.",
      "Underlying storage service degradation."
    ]
  },
  {
    "type": "command",
    "title": "11. Inspect PostgreSQL I/O statistics",
    "body": "PostgreSQL statistics provide visibility into block activity and, on supported versions, I/O timing information.",
    "commands": [
      {
        "label": "Inspect database block activity",
        "code": "SELECT datname, blks_read, blks_hit, temp_files, temp_bytes, blk_read_time, blk_write_time FROM pg_stat_database WHERE datname IS NOT NULL ORDER BY datname;",
        "explanation": "Shows database block reads, cache hits, temporary file usage and I/O timing where enabled."
      },
      {
        "label": "Check I/O timing configuration",
        "code": "SHOW track_io_timing;",
        "explanation": "Shows whether PostgreSQL collects I/O timing statistics."
      },
      {
        "label": "Inspect table-level I/O statistics",
        "code": "SELECT schemaname, relname, heap_blks_read, heap_blks_hit, idx_blks_read, idx_blks_hit FROM pg_statio_user_tables ORDER BY heap_blks_read DESC LIMIT 20;",
        "explanation": "Identifies tables with high cumulative heap and index block reads."
      },
      {
        "label": "Inspect temporary file activity",
        "code": "SELECT datname, temp_files, pg_size_pretty(temp_bytes) AS temporary_data_written FROM pg_stat_database WHERE datname IS NOT NULL ORDER BY temp_bytes DESC;",
        "explanation": "Highlights databases generating significant temporary file activity."
      }
    ],
    "dba_notes": "Statistics are cumulative since the last statistics reset. Compare snapshots over time to understand current rates rather than interpreting totals as incident-period measurements."
  },
  {
    "type": "concept",
    "title": "12. PostgreSQL checkpoints and write pressure",
    "body": "Checkpoints flush dirty buffers to durable storage and establish recovery points. Checkpoint activity can create significant write demand. Poorly understood checkpoint behaviour can contribute to latency spikes and storage pressure.",
    "key_points": [
      "Checkpoints are part of normal PostgreSQL operation.",
      "Frequent checkpoints can increase write pressure.",
      "checkpoint_timeout and max_wal_size influence checkpoint behaviour.",
      "WAL generation rate affects checkpoint frequency.",
      "Checkpoint monitoring should be correlated with storage latency.",
      "Parameter changes require capacity and recovery analysis."
    ],
    "commands": [
      {
        "label": "Inspect checkpoint settings",
        "code": "SELECT name, setting, unit, source FROM pg_settings WHERE name IN ('checkpoint_timeout', 'max_wal_size', 'min_wal_size', 'checkpoint_completion_target') ORDER BY name;",
        "explanation": "Shows current checkpoint-related configuration."
      },
      {
        "label": "Inspect checkpoint and buffer statistics",
        "code": "SELECT checkpoints_timed, checkpoints_req, checkpoint_write_time, checkpoint_sync_time, buffers_checkpoint, stats_reset FROM pg_stat_bgwriter;",
        "explanation": "On PostgreSQL versions where these columns are available, shows checkpoint and background writer statistics. Newer versions expose some checkpoint statistics through pg_stat_checkpointer."
      }
    ],
    "dba_notes": "Use statistics views appropriate to the installed PostgreSQL major version. PostgreSQL 17 and later changed the organisation of several background writer and checkpointer statistics."
  },
  {
    "type": "troubleshooting",
    "title": "13. Diagnose high disk latency",
    "body": "Scenario: Query latency increases sharply, CPU usage is not especially high and monitoring reports elevated disk latency.",
    "diagnostic_steps": [
      "Confirm storage latency and throughput using host or provider monitoring.",
      "Inspect PostgreSQL database and table I/O statistics.",
      "Check temporary file growth and query plans.",
      "Review checkpoint activity and WAL generation.",
      "Determine whether the issue affects all databases or one workload.",
      "Correlate storage metrics with application latency.",
      "Check for storage service limits or infrastructure alerts."
    ],
    "possible_root_causes": [
      "Insufficient storage IOPS or throughput.",
      "Large sequential or random I/O workload.",
      "Excessive temporary file generation.",
      "Checkpoint-related write pressure.",
      "Storage capacity or infrastructure degradation."
    ],
    "resolution": "Optimise the workload, reduce unnecessary I/O, review checkpoint behaviour, address temporary file generation or increase storage performance where appropriate.",
    "verification": "Confirm storage latency and query response times improve, and ensure no new capacity or data-integrity issues are introduced."
  },
  {
    "type": "concept",
    "title": "14. Storage capacity and filesystem exhaustion",
    "body": "A database filesystem approaching capacity is a serious production risk. PostgreSQL requires storage for data files, WAL, temporary files, logs and operational maintenance. Running out of disk space can cause transaction failures and interrupt recovery or maintenance.",
    "key_points": [
      "Monitor the data directory and WAL filesystem separately where applicable.",
      "Monitor log and temporary storage growth.",
      "Identify unexpected database and table growth.",
      "Check replication slots and WAL retention.",
      "Understand backup storage separately from live database storage.",
      "Set warning and critical thresholds before capacity is exhausted."
    ],
    "warning": "Never delete PostgreSQL data files or WAL files manually to free disk space. Use supported database and storage administration procedures."
  },
  {
    "type": "command",
    "title": "15. Inspect database and table storage consumption",
    "body": "SQL can identify databas and relation sizes. Operating-system or provider metrics are still needed to understand the total filesystem capacity.",
    "commands": [
      {
        "label": "Check database sizes",
        "code": "SELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size FROM pg_database WHERE datallowconn ORDER BY pg_database_size(datname) DESC;",
        "explanation": "Shows database sizes in descending order."
      },
      {
        "label": "Find the largest user tables",
        "code": "SELECT schemaname, relname, pg_size_pretty(pg_total_relation_size(relid)) AS total_size, pg_size_pretty(pg_relation_size(relid)) AS table_size, pg_size_pretty(pg_indexes_size(relid)) AS indexes_size FROM pg_stat_user_tables ORDER BY pg_total_relation_size(relid) DESC LIMIT 20;",
        "explanation": "Shows total relation size, table size and index size."
      },
      {
        "label": "Inspect WAL directory size",
        "code": "SELECT pg_size_pretty(COALESCE(sum(size), 0)::bigint) AS wal_directory_size FROM pg_ls_waldir();",
        "explanation": "Shows WAL directory size on supported self-managed installations when the executing role has the required permissions."
      }
    ],
    "warning": "pg_ls_waldir() may be restricted or unavailable in managed services. Do not use privileged functions without understanding their access requirements."
  },
  {
    "type": "troubleshooting",
    "title": "16. Diagnose a rapidly growing WAL directory",
    "body": "WAL growth can consume substantial disk capacity when WAL generation is high or required WAL segments cannot be recycled. Replication slots and archiving failures are important areas to investigate.",
    "symptoms": [
      "WAL filesystem usage increases rapidly.",
      "Available disk space declines.",
      "Replication lag or archiving alerts appear.",
      "WAL retention is higher than normal."
    ],
    "diagnostic_steps": [
      "Check replication slot retention using pg_replication_slots.",
      "Inspect replication status using pg_stat_replication on the primary.",
      "Review archive command failures and PostgreSQL logs.",
      "Check the rate of WAL generation.",
      "Identify inactive or lagging consumers that retain WAL.",
      "Confirm backup and replication dependencies before changing retention."
    ],
    "possible_root_causes": [
      "Inactive replication slots.",
      "Standby servers falling behind.",
      "WAL archiving failures.",
      "High write workload.",
      "Incorrect retention expectations or configuration."
    ],
    "resolution": "Restore failed archive or replication consumers, investigate unnecessary slot retention and apply an approved WAL management plan. Never remove required WAL files manually.",
    "verification": "Confirm WAL growth stabilises, archive and replication processes recover and filesystem free space remains above operational thresholds."
  },
  {
    "type": "exercise",
    "title": "17. Multi-resource production incident simulation",
    "body": "Scenario: A PostgreSQL production database experiences slow queries, high storage latency and increasing memory pressure during a reporting workload.",
    "tasks": [
      "Collect active session and query information.",
      "Inspect database block and temporary file statistics.",
      "Review PostgreSQL memory settings.",
      "Identify operating-system metrics required to confirm memory pressure.",
      "Check storage latency, IOPS and throughput.",
      "Determine whether reporting queries create excessive temporary files.",
      "Create a root-cause hypothesis supported by multiple measurements.",
      "Recommend a low-risk mitigation and measurable recovery checks."
    ],
    "success_criteria": "The learner distinguishes CPU, memory and storage symptoms, correlates PostgreSQL and host-level evidence and produces a safe incident response plan."
  },
  {
    "type": "interview",
    "title": "18. CPU, memory and storage troubleshooting interview questions",
    "questions": [
      {
        "question": "Can high CPU usage indicate a healthy database?",
        "answer": "Yes. CPU usage must be interpreted alongside throughput, latency, workload and service objectives. High utilisation during expected peak workload does not automatically indicate an incident."
      },
      {
        "question": "Why can increasing work_mem cause memory problems?",
        "answer": "Multiple concurrent queries can perform several memory-consuming operations. Total memory demand can become much larger than work_mem multiplied by the number of sessions."
      },
      {
        "question": "What is the difference between shared_buffers and effective_cache_size?",
        "answer": "shared_buffers allocates PostgreSQL shared memory. effective_cache_size is a planner estimate of cache available from PostgreSQL and the operating-system cache; it does not allocate memory."
      },
      {
        "question": "Why can disk latency increase while CPU usage remains low?",
        "answer": "Queries may be waiting for storage operations. CPU resources can remain underutilised while processes wait for I/O completion."
      },
      {
        "question": "What can cause PostgreSQL temporary file growth?",
        "answer": "Sorts, hashes and other query operations may spill to temporary files when they cannot complete within available operation memory."
      },
      {
        "question": "Why should WAL files never be deleted manually?",
        "answer": "WAL is essential for crash recovery, replication and point-in-time recovery. Removing required files can cause corruption or make recovery and replication impossible."
      },
      {
        "question": "How do you distinguish a PostgreSQL problem from a storage infrastructure problem?",
        "answer": "Correlate database I/O statistics and query behaviour with host or cloud storage latency, throughput, IOPS, queue depth and infrastructure health metrics."
      }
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


WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Production Troubleshooting'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Slow Queries, Blocking, Deadlocks and Lock Contention'::text AS title,
        'postgresql-slow-queries-blocking-deadlocks-lock-contention'::text AS slug,
        'Investigate slow SQL execution, inefficient query plans, blocking transactions, lock contention, deadlocks and production query performance incidents.'::text AS summary,
        80 AS estimated_minutes,
        'advanced'::text AS difficulty,
        40 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. Understanding slow query incidents",
    "body": "A slow query incident occurs when SQL execution takes significantly longer than its expected baseline or service objective. Slow execution can be caused by inefficient query plans, excessive data access, locking, resource pressure, poor application behaviour or infrastructure problems.",
    "key_points": [
      "Compare query duration with a known healthy baseline.",
      "Identify whether one query or an entire workload is affected.",
      "Separate execution time from time spent waiting for locks or resources.",
      "Investigate recent application releases and data growth.",
      "Review execution plans before changing indexes or configuration.",
      "Consider the effect of concurrent workload."
    ],
    "dba_notes": "A query can be slow because it is waiting, not because its execution plan is inefficient."
  },
  {
    "type": "concept",
    "title": "2. Common causes of slow queries",
    "body": "Slow queries can have several causes. Effective diagnosis requires examining the SQL statement, execution plan, data distribution and concurrent workload.",
    "possible_root_causes": [
      "Sequential scans over large relations.",
      "Missing or unsuitable indexes.",
      "Outdated table statistics.",
      "Inefficient joins or join order.",
      "Large sorts and hash operations.",
      "Excessive row retrieval by the application.",
      "Lock contention and blocking transactions.",
      "Storage latency or memory pressure.",
      "Parameter-sensitive query behaviour.",
      "Unexpected data growth or skew."
    ]
  },
  {
    "type": "command",
    "title": "3. Identify long-running queries",
    "body": "Start by identifying active sessions, query duration and wait events. These read-only queries provide a first view of current workload behaviour.",
    "commands": [
      {
        "label": "Find the longest active queries",
        "code": "SELECT pid, usename, application_name, datname, now() - query_start AS duration, wait_event_type, wait_event, LEFT(query, 1000) AS query_text FROM pg_stat_activity WHERE state = 'active' AND pid <> pg_backend_pid() ORDER BY query_start ASC;",
        "explanation": "Lists active queries, including their wait events and execution age."
      },
      {
        "label": "Find sessions waiting on locks",
        "code": "SELECT pid, usename, application_name, now() - query_start AS query_duration, wait_event_type, wait_event, LEFT(query, 500) AS query_text FROM pg_stat_activity WHERE wait_event_type = 'Lock' ORDER BY query_start;",
        "explanation": "Identifies sessions currently waiting for lock acquisition."
      },
      {
        "label": "Inspect transaction age",
        "code": "SELECT pid, usename, application_name, state, now() - xact_start AS transaction_age, now() - state_change AS state_duration, LEFT(query, 500) AS query_text FROM pg_stat_activity WHERE xact_start IS NOT NULL ORDER BY xact_start;",
        "explanation": "Highlights old transactions that may contribute to blocking or vacuum cleanup delays."
      }
    ],
    "expected_output": "Identify unusually long-running queries, lock waits and old transactions. Validate whether their duration is abnormal for the workload."
  },
  {
    "type": "concept",
    "title": "4. Understanding EXPLAIN and EXPLAIN ANALYZE",
    "body": "EXPLAIN displays the query planner's selected execution strategy. EXPLAIN ANALYZE executes the statement and reports actual runtime measurements, including actual rows and execution time.",
    "key_points": [
      "EXPLAIN estimates query execution without executing the statement.",
      "EXPLAIN ANALYZE executes the statement and measures actual behaviour.",
      "Compare estimated rows with actual rows.",
      "Review scan methods, join methods and sort operations.",
      "Inspect shared buffer reads and hits where available.",
      "Consider planning time and execution time separately."
    ],
    "warning": "EXPLAIN ANALYZE executes the query. For INSERT, UPDATE or DELETE statements, it can modify data. Test carefully in an appropriate environment and use transaction rollback only where safe and suitable."
  },
  {
    "type": "command",
    "title": "5. Analyse query execution plans",
    "body": "Use representative SQL statements to inspect query plans. Avoid testing expensive queries against production without assessing their resource impact.",
    "commands": [
      {
        "label": "Display a basic query plan",
        "code": "EXPLAIN SELECT * FROM public.example_table WHERE id = 100;",
        "explanation": "Shows the planner's estimated execution strategy. Replace the example table and condition with a real query."
      },
      {
        "label": "Display actual execution statistics",
        "code": "EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.example_table WHERE id = 100;",
        "explanation": "Executes the SELECT and reports actual execution and buffer statistics."
      },
      {
        "label": "Inspect planner statistics freshness",
        "code": "SELECT schemaname, relname, last_analyze, last_autoanalyze, n_live_tup, n_dead_tup FROM pg_stat_user_tables ORDER BY n_dead_tup DESC LIMIT 20;",
        "explanation": "Helps identify tables with substantial estimated dead-row counts and analyse history."
      }
    ],
    "dba_notes": "Do not assume a sequential scan is always wrong. For small tables or queries returning a large proportion of rows, it may be the most efficient plan."
  },
  {
    "type": "troubleshooting",
    "title": "6. Diagnose an inefficient execution plan",
    "body": "Scenario: A query that previously completed in seconds now takes several minutes after substantial table growth.",
    "diagnostic_steps": [
      "Capture the exact SQL statement and parameter values where appropriate.",
      "Compare current execution time with the previous baseline.",
      "Run EXPLAIN in a safe environment.",
      "Inspect actual row counts and estimated row counts when safe to run EXPLAIN ANALYZE.",
      "Review index availability and selectivity.",
      "Check statistics freshness and data distribution.",
      "Inspect join and sort operations.",
      "Determine whether the query is waiting for a lock or resource."
    ],
    "possible_root_causes": [
      "Data growth changed the optimal execution plan.",
      "Planner statistics are stale.",
      "A suitable index is absent or not useful.",
      "A query predicate prevents effective index usage.",
      "The query returns too many rows.",
      "Concurrent workload creates resource contention."
    ],
    "resolution": "Depending on evidence, improve SQL, review indexes, refresh statistics through approved maintenance, or address resource contention. Test changes against representative data.",
    "verification": "Compare execution plans and runtime measurements before and after the correction. Confirm application behaviour and database resource usage remain healthy."
  },
  {
    "type": "concept",
    "title": "7. PostgreSQL locking fundamentals",
    "body": "PostgreSQL uses locks to coordinate concurrent database operations and protect consistency. Many locks are acquired automatically during SQL execution. Lock contention occurs when a transaction waits for a lock held by another transaction.",
    "key_points": [
      "Row-level locks coordinate concurrent modifications to rows.",
      "Table-level locks protect relation-level operations.",
      "DDL statements can require stronger locks than ordinary DML.",
      "Transactions can hold locks until commit or rollback.",
      "Long-running transactions increase the chance of blocking.",
      "Lock compatibility determines whether another operation can proceed."
    ],
    "dba_notes": "Not every lock shown in pg_locks represents a problem. Interpret lock mode, granted status and the waiting relationship."
  },
  {
    "type": "command",
    "title": "8. Inspect PostgreSQL lock activity",
    "body": "The pg_locks system view exposes current lock information. Combine it with pg_stat_activity to identify the sessions involved.",
    "commands": [
      {
        "label": "Summarise locks by mode and status",
        "code": "SELECT locktype, mode, granted, count(*) AS lock_count FROM pg_locks GROUP BY locktype, mode, granted ORDER BY lock_count DESC;",
        "explanation": "Provides a high-level summary of granted and waiting locks."
      },
      {
        "label": "Inspect waiting lock requests",
        "code": "SELECT a.pid, a.usename, a.application_name, a.state, a.wait_event_type, a.wait_event, l.locktype, l.mode, l.relation::regclass AS relation_name, now() - a.query_start AS query_duration, LEFT(a.query, 500) AS query_text FROM pg_stat_activity a JOIN pg_locks l ON l.pid = a.pid WHERE NOT l.granted ORDER BY a.query_start;",
        "explanation": "Shows sessions with ungranted locks and related query information."
      },
      {
        "label": "Find sessions with blocking relationships",
        "code": "SELECT blocked.pid AS blocked_pid, blocked.usename AS blocked_user, blocker.pid AS blocker_pid, blocker.usename AS blocker_user, now() - blocked.query_start AS blocked_duration, LEFT(blocked.query, 300) AS blocked_query, LEFT(blocker.query, 300) AS blocker_query FROM pg_stat_activity blocked CROSS JOIN LATERAL unnest(pg_blocking_pids(blocked.pid)) AS blocking_pid(pid) JOIN pg_stat_activity blocker ON blocker.pid = blocking_pid.pid ORDER BY blocked.query_start;",
        "explanation": "Uses pg_blocking_pids() to identify blocker and blocked session relationships."
      }
    ],
    "expected_output": "Identify blocked sessions and their blockers. Investigate the blocker transaction and application owner before considering any intervention."
  },
  {
    "type": "troubleshooting",
    "title": "9. Investigate a blocking transaction",
    "body": "Scenario: Several application queries are waiting for a row or table lock. A transaction appears to have been open for a long time.",
    "symptoms": [
      "Queries remain active but make no progress.",
      "pg_stat_activity reports Lock wait events.",
      "Multiple sessions depend on one blocking session.",
      "Application request latency increases.",
      "A transaction remains open longer than expected."
    ],
    "diagnostic_steps": [
      "Identify blocked sessions using pg_blocking_pids().",
      "Identify the blocking session and its application.",
      "Inspect transaction start time and session state.",
      "Determine whether the blocker is running a query or idle in transaction.",
      "Identify the affected tables and application operations.",
      "Contact the responsible application or service owner.",
      "Assess rollback impact and business consequences before mitigation."
    ],
    "possible_root_causes": [
      "An application transaction remains open while waiting for user input.",
      "A transaction performs slow operations before committing.",
      "A DDL operation conflicts with application queries.",
      "Application code uses inconsistent transaction ordering.",
      "A failed application workflow leaves transactions open."
    ],
    "resolution": "Where appropriate, coordinate a safe transaction completion or rollback with the application owner. Correct transaction lifecycle and application behaviour to prevent recurrence.",
    "warning": "pg_terminate_backend() can abort work and cause application errors. Never terminate a blocker based only on its age."
  },
  {
    "type": "concept",
    "title": "10. Understanding deadlocks",
    "body": "A deadlock occurs when two or more transactions wait for resources held by one another, creating a cycle that prevents progress. PostgreSQL detects deadlocks and aborts one transaction to break the cycle.",
    "example": "Transaction A locks row 1 and then requests row 2. Transaction B locks row 2 and then requests row 1. Each transaction waits for the other to release its lock.",
    "key_points": [
      "Deadlocks require a circular waiting dependency.",
      "PostgreSQL detects deadlocks automatically.",
      "One transaction is selected as the victim and aborted.",
      "Applications should handle deadlock errors and retry suitable transactions.",
      "Consistent object and row access order can reduce deadlock risk.",
      "Short transactions reduce the time locks are held."
    ]
  },
  {
    "type": "command",
    "title": "11. Inspect deadlock and lock timeout settings",
    "body": "PostgreSQL provides settings that control deadlock detection and lock wait behaviour.",
    "commands": [
      {
        "label": "Inspect deadlock detection timeout",
        "code": "SHOW deadlock_timeout;",
        "explanation": "Shows the delay before PostgreSQL performs deadlock detection after a lock wait begins."
      },
      {
        "label": "Inspect lock timeout",
        "code": "SHOW lock_timeout;",
        "explanation": "Shows the maximum time a statement may wait to acquire a lock before timing out."
      },
      {
        "label": "Inspect statement timeout",
        "code": "SHOW statement_timeout;",
        "explanation": "Shows the maximum permitted statement execution time, if configured."
      },
      {
        "label": "Inspect deadlock-related logging",
        "code": "SHOW log_lock_waits;",
        "explanation": "Shows whether PostgreSQL logs lock waits that exceed deadlock_timeout."
      }
    ],
    "dba_notes": "Timeout settings should reflect application requirements. Excessively short timeouts can cause unnecessary transaction failures."
  },
  {
    "type": "troubleshooting",
    "title": "12. Investigate recurring deadlocks",
    "body": "Recurring deadlocks often indicate inconsistent transaction design, concurrent updates or unsuitable application workflows.",
    "diagnostic_steps": [
      "Collect PostgreSQL deadlock log entries.",
      "Identify the SQL statements and relations involved.",
      "Determine which transaction was aborted.",
      "Compare row access and table access order across transactions.",
      "Review application retry handling.",
      "Check whether transactions remain open longer than required.",
      "Reproduce the workload safely in a non-production environment."
    ],
    "possible_root_causes": [
      "Transactions update shared rows in different orders.",
      "Multiple workflows lock related tables inconsistently.",
      "Long transactions overlap with concurrent modifications.",
      "Application code retries without appropriate backoff.",
      "Concurrent maintenance or DDL operations conflict with workload."
    ],
    "resolution": "Standardise transaction access order, shorten transaction duration, improve retry handling and adjust application workflows. Do not disable deadlock detection as a fix.",
    "verification": "Monitor deadlock counts and logs after deployment. Confirm application transactions complete reliably under representative concurrency."
  },
  {
    "type": "concept",
    "title": "13. Understanding lock timeout versus statement timeout",
    "body": "lock_timeout limits how long a statement waits to acquire a lock. statement_timeout limits the total duration of a statement. They address different conditions and should not be treated as interchangeable.",
    "key_points": [
      "lock_timeout is specifically concerned with lock acquisition.",
      "statement_timeout applies to overall statement execution.",
      "A statement can time out because it is blocked or because execution itself is slow.",
      "Application-level timeouts may differ from database settings.",
      "Timeout errors should be correlated with database logs and application traces."
    ]
  },
  {
    "type": "troubleshooting",
    "title": "14. Slow query versus lock wait: decision framework",
    "body": "A DBA must determine whether a slow statement is consuming resources or waiting for another transaction.",
    "diagnostic_steps": [
      "Inspect state and wait_event_type in pg_stat_activity.",
      "If wait_event_type is Lock, investigate blockers.",
      "If the query is actively executing, examine the query plan and resource usage.",
      "Compare query duration with the expected baseline.",
      "Check whether multiple sessions run the same expensive query.",
      "Correlate application request traces with database observations."
    ],
    "example": "A query running for 90 seconds with a Lock wait event needs blocking investigation. A query actively performing a large scan for 90 seconds needs execution-plan and workload investigation.",
    "dba_notes": "An active state does not guarantee the query is consuming CPU. Wait event information provides important additional context."
  },
  {
    "type": "concept",
    "title": "15. Query optimisation and index investigation",
    "body": "Indexes can improve selected query patterns but also introduce write overhead and storage consumption. An index should be justified by query behaviour, selectivity and workload.",
    "key_points": [
      "Review WHERE, JOIN and ORDER BY predicates.",
      "Check whether an existing index matches the access pattern.",
      "Consider multicolumn index ordering and selectivity.",
      "Review index usage statistics with workload context.",
      "Avoid creating duplicate or unnecessary indexes.",
      "Test index changes with representative data and concurrent workload."
    ],
    "warning": "Do not create or drop production indexes during an incident without checking locking, I/O, storage and application impact. Concurrent index operations have their own operational requirements."
  },
  {
    "type": "command",
    "title": "16. Inspect index and table usage statistics",
    "body": "These queries provide a starting point for investigating index usage and table access patterns.",
    "commands": [
      {
        "label": "Inspect index usage",
        "code": "SELECT schemaname, relname, indexrelname, idx_scan, idx_tup_read, idx_tup_fetch FROM pg_stat_user_indexes ORDER BY idx_scan ASC LIMIT 30;",
        "explanation": "Lists indexes with lower cumulative scan counts. Low usage alone does not prove an index is unnecessary."
      },
      {
        "label": "Inspect sequential and index scans",
        "code": "SELECT schemaname, relname, seq_scan, seq_tup_read, idx_scan, idx_tup_fetch, n_live_tup FROM pg_stat_user_tables ORDER BY seq_tup_read DESC LIMIT 30;",
        "explanation": "Helps identify tables with substantial sequential read activity."
      },
      {
        "label": "Inspect table statistics timestamps",
        "code": "SELECT schemaname, relname, last_analyze, last_autoanalyze, n_live_tup, n_dead_tup FROM pg_stat_user_tables ORDER BY last_autoanalyze NULLS FIRST LIMIT 30;",
        "explanation": "Provides statistics maintenance context for query plan investigations."
      }
    ],
    "dba_notes": "Statistics counters reset and may be affected by workload history. Use deltas and monitoring windows when comparing performance."
  },
  {
    "type": "exercise",
    "title": "17. Hands-on blocking and deadlock investigation",
    "body": "Scenario: A production application reports that several update requests are stuck. PostgreSQL shows sessions waiting for locks. Another application team reports occasional deadlock errors.",
    "tasks": [
      "Identify sessions waiting on locks.",
      "Use pg_blocking_pids() to find the blocking relationships.",
      "Inspect transaction age and application_name for blocker sessions.",
      "Explain why an idle-in-transaction session can be dangerous.",
      "Review deadlock_timeout, lock_timeout and statement_timeout.",
      "Describe a transaction-ordering change that could prevent deadlocks.",
      "Prepare a safe mitigation plan and verification checklist.",
      "Explain how you would distinguish lock contention from an inefficient query plan."
    ],
    "success_criteria": "The learner correctly identifies blockers, understands deadlock cycles, distinguishes execution from waiting and recommends a safe application-aware resolution."
  },
  {
    "type": "interview",
    "title": "18. Advanced query and locking interview questions",
    "questions": [
      {
        "question": "What is the difference between a slow query and a blocked query?",
        "answer": "A slow query may spend time executing its plan, while a blocked query waits for a resource such as a lock. Wait events and execution-plan analysis help distinguish them."
      },
      {
        "question": "How does PostgreSQL resolve a deadlock?",
        "answer": "PostgreSQL detects the circular waiting condition and aborts one transaction to break the deadlock. The application should handle the resulting error appropriately."
      },
      {
        "question": "What is the difference between lock_timeout and statement_timeout?",
        "answer": "lock_timeout limits time spent waiting to acquire locks, while statement_timeout limits total statement execution time."
      },
      {
        "question": "Why should DBAs avoid terminating every long-running session?",
        "answer": "A long-running session may be a valid business operation. Termination can abort transactions, cause application failures and create additional recovery work."
      },
      {
        "question": "Does a sequential scan always indicate a missing index?",
        "answer": "No. Sequential scans may be optimal for small tables or queries returning a large proportion of rows."
      },
      {
        "question": "How can applications reduce deadlocks?",
        "answer": "Use consistent resource access ordering, keep transactions short, avoid unnecessary locks and implement appropriate retry handling."
      },
      {
        "question": "Why is EXPLAIN ANALYZE potentially risky in production?",
        "answer": "It executes the statement and consumes real database resources. For modifying statements it can change data, so testing and rollback considerations are essential."
      }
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


WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Production Troubleshooting'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL WAL Growth, Disk Full and Checkpoint Pressure Incidents'::text AS title,
        'postgresql-wal-growth-disk-full-checkpoint-pressure-incidents'::text AS slug,
        'Investigate WAL accumulation, filesystem exhaustion, replication slot retention, archiving failures, checkpoint pressure and production storage recovery incidents.'::text AS summary,
        80 AS estimated_minutes,
        'advanced'::text AS difficulty,
        50 AS sort_order,
        $json$
[
  {
    "type": "concept",
    "title": "1. Understanding WAL and its production importance",
    "body": "Write-Ahead Logging (WAL) is a fundamental PostgreSQL mechanism for durability and crash recovery. Changes are recorded in WAL before corresponding data pages are considered safely written. WAL also supports physical replication and point-in-time recovery.",
    "key_points": [
      "WAL protects database consistency during crash recovery.",
      "WAL records are generated by database changes.",
      "WAL segments are stored in the pg_wal directory.",
      "WAL is required for physical replication.",
      "WAL archiving supports point-in-time recovery.",
      "Replication slots can retain WAL required by consumers.",
      "WAL retention must be monitored as a storage-capacity concern."
    ],
    "dba_notes": "Never manually remove WAL files from pg_wal. PostgreSQL manages WAL lifecycle and required retention."
  },
  {
    "type": "concept",
    "title": "2. Understanding normal and abnormal WAL growth",
    "body": "WAL generation naturally increases with write activity. Abnormal growth occurs when WAL is generated faster than it can be recycled or archived, or when consumers retain segments that PostgreSQL must preserve.",
    "possible_root_causes": [
      "High INSERT, UPDATE or DELETE workload.",
      "Bulk loading or large batch transactions.",
      "Replication slots retaining old WAL.",
      "Standby servers falling behind.",
      "WAL archiving failures.",
      "Backup or recovery processes not progressing.",
      "Long-running replication consumers."
    ],
    "key_points": [
      "WAL generation rate should be compared with historical workload.",
      "WAL directory size alone does not identify the cause.",
      "Check slot retention, archiving and replication together.",
      "Monitor both filesystem free space and WAL generation."
    ]
  },
  {
    "type": "command",
    "title": "3. Inspect WAL configuration and directory usage",
    "body": "Start with read-only inspection of WAL-related settings and storage usage.",
    "commands": [
      {
        "label": "Check WAL directory location",
        "code": "SHOW data_directory;",
        "explanation": "Shows the PostgreSQL data directory. WAL is normally stored under its pg_wal subdirectory."
      },
      {
        "label": "Check WAL retention configuration",
        "code": "SELECT name, setting, unit, source FROM pg_settings WHERE name IN ('wal_level', 'max_wal_size', 'min_wal_size', 'wal_keep_size', 'archive_mode', 'archive_timeout') ORDER BY name;",
        "explanation": "Displays important WAL and archiving settings."
      },
      {
        "label": "Measure WAL directory size",
        "code": "SELECT pg_size_pretty(COALESCE(sum(size), 0)::bigint) AS wal_directory_size FROM pg_ls_waldir();",
        "explanation": "Measures WAL directory size on supported self-managed systems when permissions allow."
      },
      {
        "label": "Inspect current WAL position",
        "code": "SELECT pg_current_wal_lsn() AS current_wal_lsn;",
        "explanation": "Returns the current WAL write position on a primary server."
      }
    ],
    "warning": "pg_ls_waldir() requires suitable privileges and may be unavailable in managed services. pg_current_wal_lsn() is intended for primary-side use."
  },
  {
    "type": "command",
    "title": "4. Monitor WAL generation over time",
    "body": "WAL generation rate is more useful when measured across two time-separated samples. A single WAL position does not indicate the rate of generation.",
    "commands": [
      {
        "label": "Capture the first WAL position",
        "code": "SELECT clock_timestamp() AS sample_time, pg_current_wal_lsn() AS wal_lsn;",
        "explanation": "Record the timestamp and current WAL position."
      },
      {
        "label": "Capture a later WAL position",
        "code": "SELECT clock_timestamp() AS sample_time, pg_current_wal_lsn() AS wal_lsn;",
        "explanation": "Run after a defined monitoring interval and compare with the first sample."
      },
      {
        "label": "Calculate WAL bytes generated between two LSN values",
        "code": "SELECT pg_wal_lsn_diff('0/2000000', '0/1000000') AS wal_bytes_generated;",
        "explanation": "Demonstrates LSN subtraction. Replace the example values with actual first and second sample LSNs, using the later LSN first."
      }
    ],
    "dba_notes": "Use primary-side LSN samples from the same server and interpret the result over a known time interval. A short sample may not represent the normal workload."
  },
  {
    "type": "concept",
    "title": "5. Replication slots and WAL retention",
    "body": "Replication slots ensure that required WAL is retained until a replication consumer has processed it. If a consumer stops or falls behind, the slot can prevent WAL recycling and contribute to disk exhaustion.",
    "key_points": [
      "Physical slots support standby replication.",
      "Logical slots support logical replication consumers.",
      "Restart LSN indicates the oldest WAL position that may still be required.",
      "Inactive slots can retain WAL indefinitely unless managed.",
      "max_slot_wal_keep_size can limit retained WAL in supported versions.",
      "Slot removal can break replication or logical consumers."
    ],
    "warning": "Never drop a replication slot simply because it retains WAL. Identify its owner and confirm recovery implications first."
  },
  {
    "type": "command",
    "title": "6. Inspect replication slot retention",
    "body": "The pg_replication_slots view provides information about replication slots and retained WAL.",
    "commands": [
      {
        "label": "Inspect all replication slots",
        "code": "SELECT slot_name, slot_type, active, restart_lsn, confirmed_flush_lsn, wal_status, safe_wal_size FROM pg_replication_slots ORDER BY slot_name;",
        "explanation": "Shows slot state and WAL retention information on PostgreSQL versions that expose these columns."
      },
      {
        "label": "Inspect slot owners and activity",
        "code": "SELECT slot_name, slot_type, database, active, active_pid, restart_lsn, confirmed_flush_lsn FROM pg_replication_slots ORDER BY active, slot_name;",
        "explanation": "Helps identify inactive slots and associated consumer information."
      },
      {
        "label": "Inspect standby replication lag",
        "code": "SELECT application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication ORDER BY application_name;",
        "explanation": "Displays primary-side standby replication progress and reported lag."
      }
    ],
    "dba_notes": "Columns available in pg_replication_slots vary by PostgreSQL major version. Check the installed version before using version-specific fields."
  },
  {
    "type": "troubleshooting",
    "title": "7. Production incident: WAL directory growing rapidly",
    "body": "Scenario: Monitoring reports that the PostgreSQL WAL filesystem is approaching its critical capacity threshold. Database writes are still working, but free space is decreasing rapidly.",
    "symptoms": [
      "WAL directory usage increases continuously.",
      "Filesystem free capacity declines.",
      "Replication lag or archive failures appear.",
      "Monitoring reports unusually high WAL retention.",
      "Database operations become increasingly risky as disk space decreases."
    ],
    "diagnostic_steps": [
      "Confirm filesystem capacity and growth rate.",
      "Measure current WAL directory usage.",
      "Inspect replication slots and identify inactive consumers.",
      "Check standby replay progress.",
      "Review archive command errors and archive destination capacity.",
      "Compare WAL generation rate with the normal workload.",
      "Identify recent bulk operations or application changes."
    ],
    "possible_root_causes": [
      "An inactive logical replication slot.",
      "A standby unable to consume WAL.",
      "Archive destination unavailable or full.",
      "Unexpected write-heavy workload.",
      "Incorrect WAL retention configuration."
    ],
    "resolution": "Restore failed consumers or archiving, resolve the underlying storage issue and apply an approved slot or retention management plan. Do not manually delete WAL files.",
    "verification": "Confirm WAL growth stabilises, replication or archiving recovers and sufficient filesystem capacity remains available."
  },
  {
    "type": "concept",
    "title": "8. WAL archiving and archive_command",
    "body": "WAL archiving copies completed WAL segments to an archive destination. It is commonly used to support point-in-time recovery and backup retention requirements.",
    "key_points": [
      "archive_mode controls WAL archiving behaviour.",
      "archive_command defines the archive operation on self-managed installations.",
      "archive_timeout can force segment switches based on elapsed time.",
      "Archive failures can prevent required WAL from being recycled.",
      "Archive destinations require monitoring and capacity management.",
      "Archive success must be verified rather than assumed."
    ],
    "dba_notes": "Managed PostgreSQL services may provide provider-controlled automated WAL archiving without exposing archive_command directly."
  },
  {
    "type": "command",
    "title": "9. Inspect WAL archiving status",
    "body": "Use archive settings and archiver statistics to investigate archive progress and failures.",
    "commands": [
      {
        "label": "Check archive mode",
        "code": "SHOW archive_mode;",
        "explanation": "Shows whether WAL archiving is enabled."
      },
      {
        "label": "Check archive command",
        "code": "SHOW archive_command;",
        "explanation": "Shows the configured archive command on self-managed PostgreSQL."
      },
      {
        "label": "Inspect archiver statistics",
        "code": "SELECT archived_count, last_archived_wal, last_archived_time, failed_count, last_failed_wal, last_failed_time, stats_reset FROM pg_stat_archiver;",
        "explanation": "Displays archive success and failure statistics."
      },
      {
        "label": "Inspect archive-related settings",
        "code": "SELECT name, setting, source FROM pg_settings WHERE name LIKE 'archive%' ORDER BY name;",
        "explanation": "Displays active archive-related configuration."
      }
    ],
    "expected_output": "Look for increasing failed_count, old last_archived_time values and archive configuration errors. Compare with the expected WAL generation rate."
  },
  {
    "type": "troubleshooting",
    "title": "10. Diagnose WAL archiving failures",
    "body": "Scenario: PostgreSQL reports that WAL archiving is failing and the WAL directory continues to grow.",
    "diagnostic_steps": [
      "Check pg_stat_archiver for recent failures.",
      "Review PostgreSQL logs for archive command errors.",
      "Confirm archive destination availability.",
      "Check filesystem permissions and ownership.",
      "Verify available destination capacity.",
      "Test the archive process using approved operational procedures.",
      "Confirm that the archive destination contains required WAL files."
    ],
    "possible_root_causes": [
      "Archive destination unavailable.",
      "Incorrect archive command.",
      "Permission or authentication failure.",
      "Archive storage capacity exhausted.",
      "Network connectivity problems.",
      "Archive destination service outage."
    ],
    "resolution": "Restore archive destination connectivity, permissions or capacity and confirm the archive process resumes. Preserve required WAL until recovery requirements are understood.",
    "verification": "Monitor archived_count and last_archived_time, confirm failures stop increasing and validate archive availability."
  },
  {
    "type": "concept",
    "title": "11. Understanding PostgreSQL checkpoints",
    "body": "A checkpoint flushes dirty buffers and establishes a recovery point. Checkpoints reduce the amount of WAL that may need to be replayed after a crash. However, aggressive checkpoint activity can create significant storage write pressure.",
    "key_points": [
      "Timed checkpoints are scheduled through checkpoint_timeout.",
      "WAL volume can trigger requested checkpoints.",
      "max_wal_size influences checkpoint frequency.",
      "checkpoint_completion_target spreads checkpoint writes over time.",
      "Checkpoint activity should be correlated with storage latency.",
      "Checkpoint tuning must account for recovery and storage requirements."
    ]
  },
  {
    "type": "command",
    "title": "12. Inspect checkpoint statistics",
    "body": "PostgreSQL checkpoint statistics vary by major version. Use the appropriate statistics view for the installed release.",
    "commands": [
      {
        "label": "Inspect checkpoint configuration",
        "code": "SELECT name, setting, unit FROM pg_settings WHERE name IN ('checkpoint_timeout', 'max_wal_size', 'min_wal_size', 'checkpoint_completion_target') ORDER BY name;",
        "explanation": "Displays the main checkpoint-related settings."
      },
      {
        "label": "Inspect PostgreSQL 16 and earlier background writer statistics",
        "code": "SELECT checkpoints_timed, checkpoints_req, checkpoint_write_time, checkpoint_sync_time, buffers_checkpoint, stats_reset FROM pg_stat_bgwriter;",
        "explanation": "Use on PostgreSQL versions where checkpoint statistics are exposed in pg_stat_bgwriter."
      },
      {
        "label": "Inspect PostgreSQL 17 and later checkpointer statistics",
        "code": "SELECT num_timed, num_requested, write_time, sync_time, buffers_written, stats_reset FROM pg_stat_checkpointer;",
        "explanation": "Use on versions exposing the dedicated pg_stat_checkpointer view."
      }
    ],
    "warning": "Do not run version-specific statistics queries without confirming your PostgreSQL major version and available columns."
  },
  {
    "type": "troubleshooting",
    "title": "13. Diagnose checkpoint pressure",
    "body": "Scenario: Storage write latency increases during busy periods, and checkpoint activity is unusually frequent.",
    "symptoms": [
      "Frequent requested checkpoints.",
      "Elevated storage write latency.",
      "Application latency increases during heavy write periods.",
      "WAL generation is higher than the normal baseline.",
      "Database storage throughput approaches its service limit."
    ],
    "diagnostic_steps": [
      "Review checkpoint statistics and configuration.",
      "Measure WAL generation rate over time.",
      "Correlate checkpoint activity with storage latency.",
      "Check for large batch transactions and bulk data changes.",
      "Inspect storage throughput and IOPS limits.",
      "Review PostgreSQL logs for checkpoint warnings.",
      "Determine whether checkpoint activity is expected for the workload."
    ],
    "possible_root_causes": [
      "max_wal_size is too small for the workload.",
      "Unexpectedly high WAL generation.",
      "Storage throughput limitations.",
      "Heavy batch operations.",
      "Poorly scheduled maintenance workloads."
    ],
    "resolution": "Review checkpoint and WAL settings against workload, storage performance and recovery objectives. Consider workload scheduling and capacity improvements where supported by evidence.",
    "verification": "Confirm checkpoint behaviour is stable, storage latency improves and WAL retention remains controlled."
  },
  {
    "type": "concept",
    "title": "14. Disk full incidents and immediate operational risks",
    "body": "Disk exhaustion is a high-risk incident because PostgreSQL requires available space for WAL, data files, temporary files and logs. The effects depend on which filesystem or storage volume is full.",
    "key_points": [
      "A full WAL filesystem can prevent normal database progress.",
      "A full data filesystem can cause writes and maintenance to fail.",
      "A full temporary filesystem can break large queries.",
      "A full log filesystem can prevent logging and affect the host.",
      "Database availability does not guarantee that all writes can succeed.",
      "Recovery operations may also require additional free capacity."
    ],
    "warning": "Do not delete PostgreSQL files, relation files, WAL files or unknown temporary files manually to recover disk space."
  },
  {
    "type": "command",
    "title": "15. Investigate disk capacity on Linux",
    "body": "For self-managed Linux installations, operating-system tools help identify which filesystems are under pressure.",
    "commands": [
      {
        "label": "Check filesystem capacity",
        "code": "df -h",
        "explanation": "Displays total, used and available filesystem capacity."
      },
      {
        "label": "Check inode availability",
        "code": "df -i",
        "explanation": "Identifies inode exhaustion, which can occur even when byte capacity remains."
      },
      {
        "label": "Inspect directory sizes",
        "code": "du -xhd1 /var/lib/postgresql",
        "explanation": "Provides an overview of directory consumption. Replace the path with the approved PostgreSQL data location."
      },
      {
        "label": "Inspect filesystem mount points",
        "code": "findmnt",
        "explanation": "Displays mounted filesystems and their mount relationships."
      }
    ],
    "dba_notes": "Use these commands only with authorised operating-system access. Managed database services normally expose storage metrics through the provider console."
  },
  {
    "type": "troubleshooting",
    "title": "16. Production disk full incident response",
    "body": "Scenario: Monitoring reports that the database data volume has reached its critical capacity threshold and application writes are failing.",
    "diagnostic_steps": [
      "Confirm which filesystem or managed storage volume is full.",
      "Determine whether data, WAL, logs or temporary files are responsible.",
      "Check current database and table growth.",
      "Review recent bulk operations and batch workloads.",
      "Inspect replication slot and archive retention where relevant.",
      "Check backup and maintenance activity.",
      "Escalate storage expansion or approved cleanup requirements.",
      "Preserve database recovery and backup requirements."
    ],
    "possible_root_causes": [
      "Unexpected table or index growth.",
      "WAL retention.",
      "Temporary file generation.",
      "Excessive logging.",
      "Backup files stored on the database volume.",
      "Insufficient provisioned storage."
    ],
    "resolution": "Use approved storage expansion or supported cleanup procedures after identifying the responsible files and dependencies. Do not manually delete database-managed files.",
    "verification": "Confirm free capacity has recovered, database writes succeed, monitoring is healthy and growth is being tracked."
  },
  {
    "type": "exercise",
    "title": "17. Hands-on WAL and storage incident simulation",
    "body": "Scenario: A production primary reports rapidly increasing WAL usage. A standby is lagging and the archive destination has recently reported failures.",
    "tasks": [
      "Measure WAL directory usage.",
      "Inspect replication slots and identify inactive consumers.",
      "Review pg_stat_replication for standby progress.",
      "Inspect pg_stat_archiver for archive failures.",
      "Compare WAL generation rate across two samples.",
      "Inspect checkpoint configuration and statistics.",
      "Create a safe recovery plan that protects replication and PITR.",
      "Define the metrics and evidence required to confirm recovery."
    ],
    "success_criteria": "The learner identifies the likely retention cause, understands archive and replication dependencies and avoids unsafe manual WAL removal."
  },
  {
    "type": "interview",
    "title": "18. WAL and storage production interview questions",
    "questions": [
      {
        "question": "What can cause PostgreSQL WAL to grow continuously?",
        "answer": "High write workload, inactive replication slots, lagging standbys, archive failures and retention requirements can all prevent WAL recycling."
      },
      {
        "question": "Why can an inactive replication slot be dangerous?",
        "answer": "It can retain WAL needed by a consumer that is no longer processing data, potentially exhausting the WAL filesystem."
      },
      {
        "question": "What is the relationship between WAL archiving and PITR?",
        "answer": "WAL archiving preserves the log records needed to replay database changes after a base backup and recover to a selected point in time."
      },
      {
        "question": "What is the purpose of a checkpoint?",
        "answer": "A checkpoint flushes dirty buffers and establishes a recovery point, limiting the amount of WAL that must be replayed after a crash."
      },
      {
        "question": "Why should a DBA not manually delete files from pg_wal?",
        "answer": "Those files may be required for crash recovery, replication or point-in-time recovery. Removing them can make the database unrecoverable."
      },
      {
        "question": "What should be checked first during a disk full incident?",
        "answer": "Identify the affected filesystem or volume and determine whether the pressure comes from database files, WAL, logs, temporary files or another workload."
      },
      {
        "question": "How can frequent requested checkpoints affect performance?",
        "answer": "They can create additional write pressure and contribute to storage latency, particularly when storage capacity is insufficient for the workload."
      }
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

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Production Troubleshooting'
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
    'PostgreSQL Replication Lag, Standby Failure and HA Incidents',
    'postgresql-replication-lag-standby-failure-ha-incidents',
    'Diagnose and resolve PostgreSQL replication lag, standby disconnection, WAL receiver failures, replication slot retention, delayed replay and high availability incidents.',
    jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Understanding PostgreSQL Replication Incidents',
            'body', 'PostgreSQL physical streaming replication transfers WAL records from a primary server to one or more standby servers. A replication incident occurs when WAL transmission, reception, writing, flushing or replay is delayed or interrupted. Common symptoms include stale read replicas, growing replication lag, disconnected standbys, retained WAL files and failed failover readiness. First identify whether the problem is on the primary, network, standby or the replication configuration.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Understand the WAL Replication Pipeline',
            'body', 'The primary generates WAL records. A standby walreceiver process receives WAL through the replication connection. WAL is written and flushed on the standby, and the startup process replays records. These stages are different: sent, write, flush and replay positions. A standby may receive WAL successfully but replay it slowly. Identify the stage where progress stops before selecting a remedy.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Check Replication Status on the Primary',
            'body', 'Run the following query on the primary server to inspect connected standbys and their progress.',
            'code', 'SELECT application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication;',
            'explanation', 'Check whether the standby is connected, whether state is streaming and whether LSN positions are advancing. Lag interval columns may be NULL when the standby is caught up or when no recent measurement is available. Do not interpret NULL alone as a failure.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Inspect Replication Progress on the Standby',
            'body', 'Run this query on the standby to check WAL receiver connectivity and replay progress.',
            'code', 'SELECT status, receive_start_lsn, written_lsn, flushed_lsn, received_tli, latest_end_lsn, latest_end_time, slot_name, sender_host, sender_port FROM pg_stat_wal_receiver;',
            'explanation', 'A row normally indicates an active WAL receiver. No rows can mean the standby is not currently receiving WAL. Check PostgreSQL logs and primary-side replication status to identify why.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Measure Replay Delay on the Standby',
            'body', 'Use the following query to inspect the time since the last replayed transaction.',
            'code', 'SELECT now() AS checked_at, pg_last_xact_replay_timestamp() AS last_replay_time, now() - pg_last_xact_replay_timestamp() AS replay_delay;',
            'explanation', 'This is a useful indicator when the primary is generating transactions. During an idle workload, the timestamp can become old even when replication is healthy. Combine it with LSN progress and primary activity.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Identify Network and Connectivity Problems',
            'body', 'Network interruptions, firewall changes, routing failures, DNS problems and overloaded network paths can interrupt WAL streaming. Compare primary and standby logs. Check whether the standby can resolve and reach the primary hostname and whether the configured PostgreSQL replication port is reachable. Avoid changing firewall rules without confirming the approved network path and security requirements.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '7. Incident: Standby Disconnected from Primary',
            'body', 'Symptoms include a missing standby in pg_stat_replication, no active row in pg_stat_wal_receiver and repeated connection errors in PostgreSQL logs. Investigate primary availability, standby connection settings, pg_hba.conf replication access, authentication, DNS, firewall rules and network connectivity. Restore the underlying connection first, then verify that WAL streaming resumes.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Review Replication Configuration',
            'body', 'Check the important replication settings on the primary.',
            'code', 'SELECT name, setting, unit, source, pending_restart FROM pg_settings WHERE name IN (''wal_level'', ''max_wal_senders'', ''max_replication_slots'', ''wal_keep_size'', ''max_slot_wal_keep_size'', ''hot_standby'') ORDER BY name;',
            'explanation', 'Confirm that wal_level supports replication and that sender and slot capacity are sufficient. Some settings require a restart. Review pending_restart and the PostgreSQL version before planning changes.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. Replication Slot Retention and WAL Growth',
            'body', 'A physical replication slot protects WAL required by a standby. If a standby disconnects or stops consuming WAL, the slot can retain WAL on the primary and increase disk usage. Monitor retained WAL and slot activity. Never drop a replication slot simply to free disk space without confirming whether the standby depends on it and whether the required WAL can be recovered.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Inspect Replication Slots',
            'body', 'Run this query on the primary.',
            'code', 'SELECT slot_name, slot_type, active, restart_lsn, confirmed_flush_lsn, wal_status, safe_wal_size FROM pg_replication_slots ORDER BY slot_name;',
            'explanation', 'Physical slots are commonly used by physical standbys. An inactive slot may retain WAL. wal_status and safe_wal_size availability depends on PostgreSQL version. Confirm the server version before relying on every displayed column.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '11. Incident: Replication Lag Keeps Increasing',
            'body', 'Possible causes include slow standby storage, CPU saturation, network congestion, heavy primary WAL generation, long-running standby queries, replay conflicts and insufficient standby resources. Compare sent, write, flush and replay LSN positions. Inspect CPU, disk latency, PostgreSQL logs and standby workload. Determine whether the bottleneck is transport, write, flush or replay.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Check Standby Recovery Conflicts',
            'body', 'On a standby, inspect recovery conflict statistics.',
            'code', 'SELECT datname, confl_tablespace, confl_lock, confl_snapshot, confl_bufferpin, confl_deadlock FROM pg_stat_database_conflicts ORDER BY datname;',
            'explanation', 'Recovery conflicts can cancel standby queries when replay needs to apply changes that conflict with active queries. Investigate long-running read queries and the configured recovery conflict behaviour. Do not increase delay settings without considering replication freshness and recovery requirements.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. Standby Restart and Recovery Problems',
            'body', 'A standby may fail to start or resume recovery because of missing WAL, invalid configuration, storage problems, permission errors or an inconsistent data directory. Review the PostgreSQL startup and recovery logs first. Confirm the correct data directory, ownership, available disk space and replication configuration. Do not initialize or overwrite the standby data directory until its recovery options and backup requirements have been assessed.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '14. Incident: Required WAL Is No Longer Available',
            'body', 'A standby can fail to continue if the WAL it needs has been removed from the primary and is not available from an archive. Check replication slot status, WAL retention settings, archive availability and standby logs. If the required WAL cannot be retrieved, a new standby base backup may be necessary. Plan the rebuild carefully and preserve existing evidence before replacing data.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Failover Readiness and Split-Brain Prevention',
            'body', 'A healthy standby is not automatically safe to promote. Confirm the primary failure, standby recovery state, replication freshness and promotion authority. Prevent two writable primaries by ensuring the former primary is fenced or otherwise prevented from accepting writes before or during controlled promotion. Document application connection changes and the process for rebuilding replication after failover.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '16. Verify Standby Recovery State',
            'body', 'Run this query on the standby.',
            'code', 'SELECT pg_is_in_recovery() AS is_standby, pg_last_wal_receive_lsn() AS receive_lsn, pg_last_wal_replay_lsn() AS replay_lsn, pg_last_xact_replay_timestamp() AS last_replay_time;',
            'explanation', 'pg_is_in_recovery() returns true while the server is in recovery. Compare receive and replay LSNs to understand whether received WAL is waiting to be replayed. Validate results against the primary and your failover runbook.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '17. Hands-On Production Incident Exercise',
            'body', 'Scenario: Your application reports stale data from a read replica. The primary is healthy, but replication delay is increasing. Build an investigation plan using pg_stat_replication on the primary, pg_stat_wal_receiver on the standby, LSN comparisons, pg_stat_database_conflicts, replication slot status, PostgreSQL logs and operating system resource checks. Identify the likely bottleneck and propose a safe corrective action. Include a verification query and a rollback plan.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '18. Senior DBA Interview Questions',
            'body', '1. Explain the difference between sent_lsn, write_lsn, flush_lsn and replay_lsn. 2. How do you identify whether replication lag is caused by network, storage or replay? 3. How can a replication slot cause primary disk exhaustion? 4. What would you investigate if pg_stat_wal_receiver returns no rows? 5. How do recovery conflicts affect read replicas? 6. When would you rebuild a standby using a fresh base backup? 7. How do you prevent split-brain during failover? 8. What checks must pass before declaring replication healthy after an incident?'
        )

    ),
    80,
    'advanced',
    160,
    true
FROM target_module tm
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-replication-lag-standby-failure-ha-incidents'
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Production Troubleshooting'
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
    'PostgreSQL Backup Failures, Restore Incidents and Data Recovery',
    'postgresql-backup-failures-restore-incidents-data-recovery',
    'Investigate PostgreSQL backup failures, corrupted or incomplete backup files, restore errors, WAL archive failures and production data recovery incidents.',
    jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Backup Incident Management Fundamentals',
            'body', 'A successful backup command does not automatically prove recoverability. Backup incidents include failed jobs, incomplete files, missing WAL segments, permission errors, storage exhaustion, incorrect retention and restore failures. Start by identifying the recovery objective, affected database, backup type, last known good recovery point and business impact. Preserve existing backups and logs during investigation.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Understand PostgreSQL Backup Types',
            'body', 'Logical backups use tools such as pg_dump and pg_dumpall. Physical backups copy database cluster files and require compatible WAL for recovery. pg_basebackup creates a physical base backup. Continuous archiving preserves WAL files for point-in-time recovery. Each method has different recovery requirements. Confirm the backup method before selecting restore commands.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Investigate Logical Backup File Integrity',
            'body', 'For a custom-format backup, use pg_restore to inspect its table of contents.',
            'code', 'pg_restore --list /backup/database_backup.dump',
            'explanation', 'A readable table of contents is a useful initial check, but it does not prove every object can be restored. Confirm the file is complete, readable and from the expected database and backup window.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '4. Incident: pg_dump Fails',
            'body', 'Common causes include authentication failures, missing CONNECT or object privileges, network interruptions, insufficient disk space, server disconnections and incompatible client versions. Capture the exact error and exit code. Check database availability, permissions, destination storage and client/server compatibility. Retry only after identifying and correcting the cause.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Verify Backup Process Exit Status',
            'body', 'On Linux or Unix-like systems, check the command exit status immediately after the backup command.',
            'code', 'pg_dump -Fc -d application_db -f /backup/application_db.dump\nbackup_status=$?\nprintf \"Backup exit status: %s\\n\" \"$backup_status\"',
            'explanation', 'An exit status of zero normally indicates successful command completion. Non-zero indicates failure. Production automation should also verify file existence, size, permissions, logging and backup metadata. Avoid treating file existence alone as proof of a valid backup.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Backup Storage and Permission Failures',
            'body', 'Backup jobs can fail when the destination filesystem is full, read-only, disconnected or incorrectly mounted. The backup service account may lack directory write permissions. Check filesystem capacity, inode availability, mount status, ownership and access controls. Ensure backups are stored outside the database data directory where appropriate and follow organizational security requirements.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Check Backup Destination Capacity',
            'body', 'On Linux, inspect filesystem capacity and inode usage.',
            'code', 'df -h /backup\ndf -i /backup\ndu -sh /backup',
            'explanation', 'df -h reports available filesystem space. df -i reports inode usage. du -sh provides an approximate directory size. Investigate filesystem-level problems before rerunning a large backup.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '8. Incident: pg_restore Fails',
            'body', 'Restore failures may be caused by missing roles, missing extensions, insufficient privileges, incompatible object definitions, existing conflicting objects or unavailable target storage. Review the first meaningful error and determine whether later errors are consequences. Restore into an isolated test database where possible before attempting production recovery.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Inspect Backup Contents Before Restore',
            'body', 'List the objects contained in a custom-format backup.',
            'code', 'pg_restore --list /backup/application_db.dump',
            'explanation', 'Review schemas, tables, functions, indexes and other objects. Confirm that the backup corresponds to the intended database and recovery point. The list does not guarantee that all data blocks or restore operations will succeed.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. Restore into an Isolated Database',
            'body', 'When investigating a logical backup, prefer restoring into a separate test database. Create the target database with appropriate ownership and encoding, verify required roles and extensions, and use the restore output to identify missing dependencies. A test restore helps validate recoverability without overwriting production data.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '11. Example Logical Restore Test',
            'body', 'A custom-format backup can be restored into a separately created test database.',
            'code', 'createdb -T template0 restore_test_db\npg_restore --verbose --no-owner --dbname=restore_test_db /backup/application_db.dump',
            'explanation', 'This example assumes the required connection and database creation privileges are available. --no-owner avoids restoring original ownership assignments, but permissions and roles may still need deliberate reconstruction. Never point a test restore at the production database.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. WAL Archive Failure Investigation',
            'body', 'Continuous archiving failures can prevent point-in-time recovery and may cause WAL accumulation on the primary. Check archive_command or archive configuration, destination permissions, network availability, archive storage capacity and PostgreSQL logs. Confirm that the archive process is successfully preserving required WAL segments before considering old WAL safe for removal.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '13. Inspect WAL Archiver Statistics',
            'body', 'Run this query on the PostgreSQL server.',
            'code', 'SELECT archived_count, last_archived_wal, last_archived_time, failed_count, last_failed_wal, last_failed_time, stats_reset FROM pg_stat_archiver;',
            'explanation', 'A growing failed_count indicates archive failures since the statistics reset. Review last_failed_wal and the corresponding PostgreSQL logs. Statistics availability and behaviour should be checked against the installed PostgreSQL version.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '14. Incident: Point-in-Time Recovery Cannot Reach Target Time',
            'body', 'PITR requires a usable base backup and a continuous sequence of required WAL records up to the target recovery point. Missing WAL, incorrect recovery configuration, timeline problems or an incorrect target timestamp can prevent recovery. Validate the backup manifest, archive continuity, timeline history and recovery logs. Do not promote a recovery environment until the recovered state has been verified.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Physical Backup Validation',
            'body', 'A physical backup must be structurally complete and compatible with the intended PostgreSQL version and recovery process. For pg_basebackup, inspect command completion, backup metadata, required WAL availability and backup manifests where applicable. Use pg_verifybackup when supported by the PostgreSQL version and backup format. A validation command is valuable but does not replace an actual restore test.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '16. Validate a Physical Backup',
            'body', 'Where supported, validate a pg_basebackup backup directory using pg_verifybackup.',
            'code', 'pg_verifybackup /backup/basebackup_directory',
            'explanation', 'Run this against a completed physical backup directory using a compatible PostgreSQL tool version. Review every reported error. Validation does not guarantee that external archive storage, infrastructure or the complete disaster recovery procedure is operational.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '17. Hands-On Backup and Recovery Incident',
            'body', 'Scenario: A nightly backup job reports success, but a restore test fails because required roles and an extension are missing. Prepare an investigation plan. Identify backup format, inspect its contents, verify the target PostgreSQL version, check roles and extension availability, restore into an isolated database, capture errors and validate application-critical objects. Document the recovery time and data recovery point achieved.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '18. Senior DBA Interview Questions',
            'body', '1. Why is a successful pg_dump exit code not sufficient proof of recoverability? 2. How do you validate a custom-format backup? 3. What causes pg_restore failures? 4. How do missing roles affect logical restore? 5. What happens when WAL archiving fails? 6. Explain the requirements for PITR. 7. What does pg_verifybackup validate? 8. How would you establish a regular restore-testing strategy? 9. How do you prove that recovery objectives have been met?'
        )

    ),
    80,
    'advanced',
    170,
    true
FROM target_module tm
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-backup-failures-restore-incidents-data-recovery'
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Production Troubleshooting'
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
    'PostgreSQL Autovacuum, Bloat and Transaction ID Wraparound Incidents',
    'postgresql-autovacuum-bloat-transaction-id-wraparound-incidents',
    'Diagnose autovacuum failures, table and index bloat, dead tuple accumulation, long-running transactions, vacuum delays and transaction ID wraparound risks.',
    jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Understanding Vacuum-Related Production Incidents',
            'body', 'PostgreSQL uses MVCC to manage concurrent transactions. Updates and deletes can leave obsolete row versions called dead tuples. VACUUM makes their space reusable and maintains transaction ID safety. Vacuum-related incidents can cause growing tables, poor query performance, storage pressure and transaction ID wraparound risk. Investigate transaction age, vacuum progress, dead tuples and long-running transactions together.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Understand Autovacuum Architecture',
            'body', 'Autovacuum workers are launched by the autovacuum launcher according to configured thresholds and available worker capacity. Workers perform vacuum and analyze operations. A table may not be processed promptly when workers are busy, thresholds are not reached, transactions prevent cleanup or resource constraints slow maintenance. Autovacuum should normally remain enabled.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Inspect Table Vacuum Statistics',
            'body', 'Identify tables with substantial dead tuple estimates and old vacuum timestamps.',
            'code', 'SELECT schemaname, relname, n_live_tup, n_dead_tup, last_vacuum, last_autovacuum, vacuum_count, autovacuum_count FROM pg_stat_user_tables ORDER BY n_dead_tup DESC LIMIT 30;',
            'explanation', 'n_live_tup and n_dead_tup are estimates from statistics, not exact physical row counts. A high dead tuple estimate is an investigation signal, not proof of table bloat.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '4. Incident: Dead Tuples Continue Increasing',
            'body', 'Possible causes include sustained update/delete activity, long-running transactions, prepared transactions, replication feedback, insufficient worker capacity and storage bottlenecks. Check table statistics, transaction age, standby feedback and autovacuum logs. Identify whether vacuum is not starting, is running slowly or cannot remove tuples because an older snapshot still needs them.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Inspect Current Vacuum Activity',
            'body', 'Check active vacuum operations and their progress.',
            'code', 'SELECT pid, datname, relid::regclass AS table_name, phase, heap_blks_total, heap_blks_scanned, heap_blks_vacuumed, index_vacuum_count FROM pg_stat_progress_vacuum;',
            'explanation', 'This view shows currently running vacuum operations. No rows simply means no vacuum operation is currently represented there. It does not prove autovacuum is broken.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '6. Investigate Long-Running Transactions',
            'body', 'Long-running transactions can hold old snapshots and prevent cleanup of dead tuples.',
            'code', 'SELECT pid, usename, application_name, state, xact_start, now() - xact_start AS transaction_age, wait_event_type, wait_event, left(query, 200) AS query_text FROM pg_stat_activity WHERE xact_start IS NOT NULL ORDER BY xact_start;',
            'explanation', 'Look for old transactions, idle-in-transaction sessions and application requests that remain open unexpectedly. Do not terminate sessions without checking business impact and transaction ownership.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. Understand Table and Index Bloat',
            'body', 'Bloat describes storage occupied by obsolete or inefficiently used space. Dead tuples and page layout can increase table size. Indexes can also retain unused space after heavy modifications. PostgreSQL can reuse some space without returning it to the operating system. Distinguish logical dead tuples, reusable internal space and filesystem-level storage growth.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '8. Identify Large Tables and Indexes',
            'body', 'Rank user tables by total and table-only size.',
            'code', 'SELECT schemaname, relname, pg_size_pretty(pg_total_relation_size(relid)) AS total_size, pg_size_pretty(pg_relation_size(relid)) AS table_size, pg_size_pretty(pg_indexes_size(relid)) AS index_size FROM pg_stat_user_tables ORDER BY pg_total_relation_size(relid) DESC LIMIT 30;',
            'explanation', 'Large objects are not automatically bloated. Compare historical growth, workload patterns and dead tuple statistics before choosing a maintenance operation.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '9. Incident: Table Size Grows After Heavy Deletes',
            'body', 'DELETE marks row versions obsolete but normally does not shrink the physical relation file. VACUUM can make space reusable inside the relation. If operating system disk space must be returned, a rewrite operation may be required. Consider pg_repack where approved, or VACUUM FULL with its stronger locking and additional disk-space requirements. Test the impact before production execution.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Review Autovacuum Configuration',
            'body', 'Inspect important vacuum and worker parameters.',
            'code', 'SELECT name, setting, unit, source, pending_restart FROM pg_settings WHERE name LIKE ''autovacuum%'' OR name IN (''vacuum_cost_limit'', ''vacuum_cost_delay'', ''maintenance_work_mem'', ''max_worker_processes'') ORDER BY name;',
            'explanation', 'Review thresholds, scale factors, worker capacity and cost controls. Per-table reloptions may override general behaviour. Some configuration changes require a restart; check pending_restart and PostgreSQL version.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Transaction ID Wraparound Risk',
            'body', 'PostgreSQL transaction IDs are finite. Vacuum freezes old tuples so their transaction IDs do not become ambiguous as transaction IDs advance. If freezing falls too far behind, PostgreSQL takes protective action to prevent wraparound corruption. A database approaching the safety threshold is a high-priority production incident, not ordinary housekeeping.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '12. Check Database Transaction Age',
            'body', 'Rank databases by transaction ID age.',
            'code', 'SELECT datname, age(datfrozenxid) AS xid_age, current_setting(''autovacuum_freeze_max_age'') AS freeze_max_age FROM pg_database ORDER BY age(datfrozenxid) DESC;',
            'explanation', 'Compare xid_age with the configured freeze threshold and your operational warning levels. This query gives database-level visibility. Also investigate individual old tables and their relfrozenxid ages.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '13. Find Tables with Old Frozen Transaction IDs',
            'body', 'Identify tables with high transaction ID age.',
            'code', 'SELECT n.nspname AS schema_name, c.relname AS table_name, age(c.relfrozenxid) AS xid_age, pg_size_pretty(pg_total_relation_size(c.oid)) AS total_size FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE c.relkind IN (''r'', ''m'') AND n.nspname NOT IN (''pg_catalog'', ''information_schema'') ORDER BY age(c.relfrozenxid) DESC LIMIT 50;',
            'explanation', 'Investigate old relations, especially large tables that have not been vacuumed successfully. Include partitioned table children in your review. Age values must be interpreted relative to configured freeze thresholds and workload.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '14. Incident: Database Approaches Wraparound Protection',
            'body', 'Treat rapidly increasing transaction age as urgent. Check database and table XID ages, long-running transactions, vacuum progress, storage availability, worker saturation and PostgreSQL logs. Restore the conditions needed for vacuum to make progress. Do not disable autovacuum or repeatedly kill sessions without understanding their role. Follow PostgreSQL protective actions and escalate according to the incident runbook.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. Safe Vacuum Remediation Strategy',
            'body', 'Start by identifying the affected tables and the reason cleanup is delayed. Confirm free disk space and resource headroom. Consider a targeted VACUUM (VERBOSE, ANALYZE) on a suitable table after assessing workload impact. Ordinary VACUUM allows normal reads and writes, although it consumes resources. VACUUM FULL rewrites the table and requires a strong lock. Never choose a disruptive rewrite as the first response to every bloat alert.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '16. Inspect Table Maintenance Settings',
            'body', 'Review per-table autovacuum settings.',
            'code', 'SELECT schemaname, tablename, reloptions FROM pg_tables WHERE schemaname NOT IN (''pg_catalog'', ''information_schema'') AND reloptions IS NOT NULL ORDER BY schemaname, tablename;',
            'explanation', 'Per-table reloptions can override global autovacuum settings. Investigate unusually high thresholds or disabled maintenance settings and document any intentional exceptions.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '17. Hands-On Vacuum and Wraparound Incident',
            'body', 'Scenario: A production database is growing rapidly, dead tuples are increasing and the oldest database transaction age is approaching the configured freeze threshold. Create a triage plan. Inspect pg_stat_user_tables, pg_stat_progress_vacuum, pg_stat_activity, pg_database and pg_class. Identify long-running transactions, review autovacuum configuration and logs, confirm disk capacity, select safe remediation and define monitoring checks to prove that transaction age is improving.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '18. Senior DBA Interview Questions',
            'body', '1. Why does PostgreSQL need VACUUM? 2. Why can dead tuples remain after vacuum? 3. How do long-running transactions affect cleanup? 4. What is the difference between VACUUM and VACUUM FULL? 5. How do you identify autovacuum progress? 6. Explain transaction ID wraparound. 7. How do you monitor database and table XID age? 8. Why should autovacuum not be disabled in production? 9. How would you safely resolve a wraparound warning?'
        )

    ),
    85,
    'advanced',
    180,
    true
FROM target_module tm
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-autovacuum-bloat-transaction-id-wraparound-incidents'
);

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'Production Troubleshooting'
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
    'PostgreSQL End-to-End Production Incident Simulations and Root Cause Analysis',
    'postgresql-end-to-end-production-incident-simulations-root-cause-analysis',
    'Practise senior PostgreSQL DBA incident management through realistic production scenarios, diagnostic investigation, mitigation, recovery, RCA documentation and prevention planning.',
    jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Production Incident Management Lifecycle',
            'body', 'A production database incident should follow a controlled lifecycle: detection, classification, acknowledgement, impact assessment, investigation, mitigation, recovery, validation, communication and closure. The DBA must distinguish restoring service from permanently resolving the root cause. Record important decisions and timestamps throughout the incident.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Establish Incident Severity and Business Impact',
            'body', 'Severity should reflect business impact rather than just the technical error. Consider affected applications, users, transactions, revenue, data integrity, availability, recovery objectives and regulatory obligations. A database outage affecting all critical transactions may be critical, while a delayed reporting replica may have a lower severity depending on business requirements.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. First Response: Database Health Snapshot',
            'body', 'Start by checking server availability, database connections and active activity.',
            'code', 'SELECT now() AS captured_at, version() AS postgres_version;\nSELECT datname, numbackends, xact_commit, xact_rollback, deadlocks FROM pg_stat_database ORDER BY numbackends DESC;\nSELECT pid, usename, application_name, state, wait_event_type, wait_event, now() - query_start AS query_age, left(query, 150) AS query_text FROM pg_stat_activity WHERE state <> ''idle'' ORDER BY query_start;',
            'explanation', 'Capture a timestamped baseline. These statistics help identify active workload and waits but should be compared with historical values and monitoring data.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '4. Simulation A: Database Connection Exhaustion',
            'body', 'Scenario: Application requests are timing out. Monitoring reports that active connections are close to max_connections. Investigation reveals many idle-in-transaction sessions and a connection pool configuration change. Assess application impact, identify connection sources, inspect session ages and wait events, and coordinate a controlled mitigation. Avoid indiscriminately terminating sessions or increasing max_connections without assessing memory and operating system capacity.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '5. Simulation A: Investigation and Resolution',
            'body', 'Tasks: 1. Identify connection counts by application_name and state. 2. Find old idle-in-transaction sessions. 3. Check application connection pool settings. 4. Review recent deployments. 5. Coordinate safe session cleanup if approved. 6. Verify application connectivity and connection headroom. 7. Document the reason for connection exhaustion and a prevention action such as pool limits and alerts.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Simulation B: Sudden Slowdown and CPU Saturation',
            'body', 'Scenario: A business-critical application becomes slow after a release. CPU utilization rises, and several SQL statements show increased execution time. Investigate workload changes, execution plans, wait events, index usage, query statistics and operating system resource pressure. Compare the current workload with a known healthy baseline. Do not assume that adding indexes is the correct response to every slow query.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Simulation B: Find Expensive SQL Statements',
            'body', 'If pg_stat_statements is installed and configured, inspect cumulative query statistics.',
            'code', 'SELECT queryid, calls, total_exec_time, mean_exec_time, rows, left(query, 250) AS query_text FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 20;',
            'explanation', 'Statistics are cumulative since reset and may require normalization by workload interval. Confirm extension installation, permissions and version-specific column availability. Compare execution plans using representative parameters.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Simulation C: Blocking and Deadlock Incident',
            'body', 'Scenario: Order processing requests are waiting, and application errors report lock timeouts. Investigate blocked sessions, blocking PIDs, transaction age and application transaction boundaries. Determine whether a long-running transaction is holding locks. Coordinate with application owners before cancelling or terminating a session. Review transaction ordering and retry behaviour to prevent recurring deadlocks.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Simulation C: Identify Blocking Sessions',
            'body', 'Use pg_blocking_pids to identify blockers.',
            'code', 'SELECT a.pid AS blocked_pid, a.usename AS blocked_user, a.wait_event_type, a.wait_event, pg_blocking_pids(a.pid) AS blocking_pids, now() - a.query_start AS blocked_duration, left(a.query, 200) AS blocked_query FROM pg_stat_activity a WHERE cardinality(pg_blocking_pids(a.pid)) > 0;',
            'explanation', 'Use the returned PIDs to inspect the blocking sessions in pg_stat_activity. Identify transaction ownership and business impact before choosing a mitigation.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. Simulation D: WAL Growth and Disk Exhaustion',
            'body', 'Scenario: The primary database filesystem is approaching capacity. WAL directories are growing rapidly after a standby disconnected. Investigate replication slots, archiving failures, WAL generation, checkpoint activity and filesystem capacity. Prioritize protecting database availability. Do not manually delete WAL files from pg_wal. Restore archiving or replication consumption where possible and follow an approved emergency storage procedure.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '11. Simulation D: Inspect WAL and Slot Status',
            'body', 'Use the following queries to inspect WAL activity and replication slot retention.',
            'code', 'SELECT pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), ''0/0'')) AS current_wal_position_bytes;\nSELECT slot_name, slot_type, active, restart_lsn, wal_status FROM pg_replication_slots ORDER BY slot_name;\nSELECT archived_count, failed_count, last_failed_wal, last_failed_time FROM pg_stat_archiver;',
            'explanation', 'The first expression displays the numeric WAL position relative to zero, not the amount of disk space occupied by pg_wal. Use filesystem monitoring for actual disk usage. Some replication slot columns depend on PostgreSQL version.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. Simulation E: Standby Replication Failure',
            'body', 'Scenario: A reporting replica is no longer receiving WAL and the business reports stale information. Investigate primary-side pg_stat_replication, standby-side pg_stat_wal_receiver, network connectivity, authentication, WAL retention and standby resource utilization. Determine whether the issue is transmission, storage or replay. Restore replication safely and verify that lag is decreasing.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '13. Simulation E: Restore High Availability',
            'body', 'Tasks: 1. Check primary replication state. 2. Inspect standby receiver status. 3. Compare sent, write, flush and replay LSNs. 4. Review PostgreSQL and infrastructure logs. 5. Check replication slot retention. 6. Restore connectivity or resolve the bottleneck. 7. Verify standby replay and application freshness. 8. Document whether failover readiness was affected.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '14. Simulation F: Failed Backup and Recovery',
            'body', 'Scenario: A production database becomes unavailable after an infrastructure failure. The latest scheduled backup job reported success, but the recovery team has not tested it. Assess backup integrity, WAL availability, recovery point options, restore compatibility, required roles and extensions. Recover into an isolated environment first and validate application-critical data before production cutover.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '15. Simulation F: Recovery Validation Checklist',
            'body', 'Tasks: 1. Identify the latest verified backup. 2. Confirm required WAL continuity. 3. Select the recovery target. 4. Restore in an isolated environment. 5. Check database and object availability. 6. Validate critical records and application queries. 7. Measure recovery time and recovery point. 8. Obtain business acceptance before cutover. 9. Record data loss exposure and remaining risks.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. Root Cause Analysis and Five Whys',
            'body', 'Root cause analysis identifies why an incident occurred and why existing controls did not prevent or detect it. The Five Whys technique repeatedly asks why until contributing system and process weaknesses become clear. Avoid blaming individuals. Separate the trigger, technical cause, contributing factors, detection gap and recovery gap. Recommendations should be measurable, assigned and tracked.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '17. Production RCA Report Structure',
            'body', 'Use this structure for a production database incident report.',
            'code', 'Incident ID:\nSeverity:\nStart time:\nDetection time:\nService restoration time:\nAffected systems:\nBusiness impact:\nSymptoms and evidence:\nIncident timeline:\nTechnical root cause:\nContributing factors:\nImmediate mitigation:\nPermanent corrective actions:\nVerification performed:\nPrevention and monitoring improvements:\nAction owners and due dates:',
            'explanation', 'Use verified timestamps and evidence. Clearly distinguish confirmed root causes from hypotheses. Include corrective actions with owners, deadlines and measurable completion criteria.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '18. Post-Incident Review and Prevention',
            'body', 'A post-incident review should assess detection effectiveness, response coordination, technical diagnosis, communication, recovery and business validation. Improve monitoring thresholds, capacity planning, backup restore testing, failover exercises, change management and runbooks. Track actions to completion and verify that the same failure mode is less likely to recur.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '19. Final Senior DBA Assessment',
            'body', 'Complete a simulated production incident in which an application slowdown is followed by connection exhaustion, blocking sessions and increasing WAL retention. Create a complete incident timeline. Prioritize business impact, collect database and infrastructure evidence, identify dependencies, select safe mitigations, validate recovery, prepare an RCA and propose preventive monitoring. Explain how you would communicate technical risk to a non-technical incident manager.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '20. Senior and Lead DBA Interview Questions',
            'body', '1. How do you prioritize multiple simultaneous database alerts? 2. What is the difference between mitigation and root cause resolution? 3. How do you investigate an incident without losing evidence? 4. How do you coordinate with application and infrastructure teams? 5. How do you prove that service has recovered? 6. What belongs in a high-quality RCA? 7. How do you prevent recurring incidents? 8. How do you communicate RPO and RTO risk during an outage? 9. Describe how you would lead a major PostgreSQL production incident from detection through closure.'
        )

    ),
    90,
    'advanced',
    200,
    true
FROM target_module tm
WHERE NOT EXISTS (
    SELECT 1
    FROM public.lessons existing
    WHERE existing.slug = 'postgresql-end-to-end-production-incident-simulations-root-cause-analysis'
);

