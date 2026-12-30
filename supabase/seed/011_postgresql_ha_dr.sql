
-- DBAverse: PostgreSQL Streaming Replication Fundamentals
-- Part 3G - Chunk 1
-- Run this complete script independently in Supabase SQL Editor.

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'High Availability and Disaster Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Streaming Replication: Architecture and Setup'::text AS title,
        'postgresql-streaming-replication-architecture-setup'::text AS slug,
        'Understand PostgreSQL physical streaming replication, primary and standby architecture, WAL shipping, replication monitoring and production configuration.'::text AS summary,
        60 AS estimated_minutes,
        'intermediate'::text AS difficulty,
        1 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. What is High Availability?',
                'body', 'High Availability (HA) is the design of a database environment to minimize service interruption when infrastructure, software or database components fail. HA commonly uses standby databases, automated monitoring, failover procedures, redundant infrastructure and application reconnection strategies. HA reduces downtime but does not eliminate the need for backups and disaster recovery.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. PostgreSQL primary and standby architecture',
                'body', 'In physical streaming replication, a primary PostgreSQL server processes writes and generates Write-Ahead Log (WAL) records. One or more standby servers receive and replay WAL records to maintain a physical copy of the primary database cluster. A standby can serve read-only queries when configured and supported.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '3. Understanding Write-Ahead Logging',
                'body', 'WAL records describe database changes before corresponding data pages need to be written to their final data files. WAL supports crash recovery and physical replication. Standby servers replay WAL records to reproduce changes made on the primary. WAL generation rate, retention, archiving and storage capacity are important DBA monitoring responsibilities.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '4. Physical versus logical replication',
                'body', 'Physical replication transfers WAL changes to maintain a physical copy of a PostgreSQL cluster. Logical replication transfers data changes for selected publications and subscriptions. Physical replication is commonly used for HA standby servers, while logical replication can support selective data distribution and some migration scenarios. They have different capabilities and operational requirements.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '5. Synchronous and asynchronous replication',
                'body', 'Asynchronous replication allows the primary to commit without waiting for standby confirmation. This can provide lower write latency but may lose recently committed transactions if the primary fails before changes reach the standby. Synchronous replication waits for acknowledgement according to its configured mode, improving durability guarantees but potentially increasing write latency or reducing write availability when synchronous standbys are unavailable.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '6. Replication architecture diagram',
                'body', 'Typical architecture: application writes connect to the primary. The primary generates WAL. WAL is streamed over the network to standby servers. Standbys write and replay WAL locally. Monitoring checks connection state, WAL positions, replay delay and standby health. A failover manager or controlled operational procedure promotes a suitable standby when required.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '7. Important primary configuration parameters',
                'body', 'Common self-managed PostgreSQL parameters include wal_level, max_wal_senders, max_replication_slots, wal_keep_size, archive_mode and archive_command. Exact requirements depend on PostgreSQL version, replication design and backup strategy. Some settings require a restart. Managed database services may expose these settings through provider-specific parameter groups or may manage them automatically.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '8. Inspect replication-related configuration',
                'body', 'Review the effective settings on a PostgreSQL server. This is a read-only diagnostic query.',
                'sql', 'SELECT name, setting, unit, context, pending_restart FROM pg_settings WHERE name IN (''wal_level'', ''max_wal_senders'', ''max_replication_slots'', ''wal_keep_size'', ''archive_mode'', ''hot_standby'', ''synchronous_commit'') ORDER BY name;',
                'expected_result', 'The query displays active values, configuration context and whether a restart is pending. Some parameters or values may vary by PostgreSQL version and hosting provider.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '9. Replication role and authentication',
                'body', 'A physical standby generally connects to the primary using a role with the REPLICATION privilege. Network access, pg_hba.conf rules, secure authentication and TLS should be configured appropriately. Use a dedicated least-privilege replication role rather than application superuser credentials. Protect passwords and certificates.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '10. Example replication role creation',
                'body', 'This is an illustrative command for a self-managed PostgreSQL lab. Run it only as an authorized administrator and replace the password placeholder using a secure secret-management method. Never commit real credentials to GitHub.',
                'sql', 'CREATE ROLE replicator WITH LOGIN REPLICATION PASSWORD ''REPLACE_WITH_A_SECURE_SECRET'';',
                'expected_result', 'A dedicated login role is created with the REPLICATION attribute. Production authentication should use an approved secure method and password rotation policy.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '11. Monitor connected standby servers',
                'body', 'On the primary, pg_stat_replication provides information about connected WAL receivers.',
                'sql', 'SELECT pid, usename, application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication;',
                'expected_result', 'Connected standby sessions are displayed. An empty result can mean there is no connected standby, or that the current environment does not expose physical replication monitoring.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '12. Check whether the server is in recovery',
                'body', 'The pg_is_in_recovery() function helps identify whether the connected PostgreSQL instance is operating as a standby in recovery mode.',
                'sql', 'SELECT pg_is_in_recovery() AS is_standby;',
                'expected_result', 'true indicates the instance is in recovery, typically as a standby. false indicates it is not currently in recovery.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '13. Monitor WAL receiver status on a standby',
                'body', 'On a standby server, pg_stat_wal_receiver provides information about its upstream WAL connection.',
                'sql', 'SELECT status, receive_start_lsn, written_lsn, flushed_lsn, received_tli, last_msg_send_time, last_msg_receipt_time, latest_end_lsn, latest_end_time, sender_host, sender_port FROM pg_stat_wal_receiver;',
                'expected_result', 'A connected WAL receiver normally reports streaming status and upstream connection information. An empty result can indicate no active WAL receiver or an environment where the view is unavailable.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '14. Production issue: standby is disconnected',
                'body', 'Check network connectivity, DNS, firewall rules, primary availability, replication authentication, pg_hba.conf, replication role privileges, WAL sender capacity and standby logs. Confirm that required WAL is still available. Avoid rebuilding the standby before determining whether the issue is connectivity, configuration or missing WAL.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '15. Production issue: standby is falling behind',
                'body', 'Investigate WAL generation rate, network throughput, standby storage performance, replay workload, long-running queries on hot standbys and resource saturation. Compare received, flushed and replayed WAL positions. A standby can receive WAL successfully but still lag in replay.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Hands-on DBA exercise',
                'body', 'In a self-managed test environment with two PostgreSQL instances, document the primary and standby roles, replication authentication, required configuration and WAL flow. Run the monitoring queries on the appropriate servers. Record the standby connection state and replay progress. Do not attempt replication setup on a shared production database without an approved implementation plan.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '17. PostgreSQL streaming replication interview questions',
                'questions', jsonb_build_array(
                    'Explain PostgreSQL streaming replication architecture.',
                    'What is the role of WAL in physical replication?',
                    'What is the difference between physical and logical replication?',
                    'Compare synchronous and asynchronous replication.',
                    'What does pg_stat_replication show?',
                    'How do you identify whether an instance is a standby?',
                    'What is the purpose of a replication role?',
                    'What could cause a standby to disconnect?',
                    'Why can a standby receive WAL but still have replay lag?',
                    'Does replication replace database backups?'
                )
            )

        ) AS content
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
WHERE l.slug = 'postgresql-streaming-replication-architecture-setup';


-- DBAverse: PostgreSQL Replication Slots, WAL Retention and Replication Lag
-- Part 3G - Chunk 2
-- Run this complete script independently in Supabase SQL Editor.

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
      ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'High Availability and Disaster Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Replication Slots, WAL Retention and Replication Lag'::text AS title,
        'postgresql-replication-slots-wal-retention-lag'::text AS slug,
        'Understand physical and logical replication slots, WAL retention risks, replication lag monitoring and production troubleshooting.'::text AS summary,
        60 AS estimated_minutes,
        'advanced'::text AS difficulty,
        2 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'concept',
                'title', '1. What is a replication slot?',
                'body', 'A PostgreSQL replication slot is a mechanism that tracks how much WAL a consumer may still need. Slots help prevent required WAL from being removed before a standby or logical replication consumer has received it. A slot can preserve WAL even when its consumer is disconnected, so unused slots can create serious storage risks.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '2. Physical replication slots',
                'body', 'Physical replication slots retain WAL required by a physical standby. They are commonly used to prevent a standby from losing required WAL during temporary disconnection. If a standby remains offline for too long, retained WAL can consume significant disk space.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '3. Logical replication slots',
                'body', 'Logical replication slots retain WAL needed by logical decoding consumers. They are used by logical replication subscriptions and other logical decoding applications. A stalled consumer can prevent WAL cleanup and cause storage growth. Logical slots may also retain catalog information depending on their configuration and activity.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '4. Inspect replication slots',
                'body', 'Use pg_replication_slots to inspect available slots, their type, activity and retained WAL information.',
                'sql', 'SELECT slot_name, slot_type, database, active, active_pid, restart_lsn, confirmed_flush_lsn, wal_status, safe_wal_size FROM pg_replication_slots ORDER BY slot_name;',
                'expected_result', 'The query lists available replication slots and relevant retention information. Some columns depend on PostgreSQL version. If a column is unavailable, inspect the view definition for your version.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '5. Understanding restart_lsn',
                'body', 'restart_lsn represents the oldest WAL position that may still be required by a replication slot. PostgreSQL must retain WAL from that point as needed. A slot with an old restart_lsn can contribute to substantial WAL retention. Interpret this value together with current WAL position, slot activity and server storage.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '6. Estimate retained WAL per slot',
                'body', 'On versions that support the relevant fields, compare each slot restart position with the current WAL position.',
                'sql', 'SELECT slot_name, slot_type, active, restart_lsn, pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)::bigint) AS estimated_retained_wal FROM pg_replication_slots WHERE restart_lsn IS NOT NULL ORDER BY pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn) DESC;',
                'expected_result', 'Slots with the largest estimated WAL retention appear first. This is an estimate based on WAL positions, not a direct measurement of disk space occupied by each slot.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '7. WAL retention and max_slot_wal_keep_size',
                'body', 'max_slot_wal_keep_size can limit the amount of WAL retained for replication slots when checkpoint processing evaluates retention. If a consumer falls too far behind, required WAL may become unavailable and the consumer may need to be reinitialized or resynchronized. A finite limit trades unlimited retention risk for possible replication interruption. A value of -1 means no configured size limit.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '8. Review WAL retention configuration',
                'body', 'Inspect selected WAL and replication slot settings on a self-managed PostgreSQL instance.',
                'sql', 'SELECT name, setting, unit, context, pending_restart FROM pg_settings WHERE name IN (''max_slot_wal_keep_size'', ''wal_keep_size'', ''max_wal_senders'', ''max_replication_slots'', ''max_wal_size'', ''min_wal_size'') ORDER BY name;',
                'expected_result', 'The query shows effective values and restart requirements. Available parameters and configuration controls can vary by PostgreSQL version and managed provider.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '9. What is replication lag?',
                'body', 'Replication lag describes how far a standby or replication consumer is behind the primary. It can be measured using WAL positions, timestamps or provider-specific metrics. Lag can occur during WAL generation spikes, network interruptions, standby resource pressure or slow replay. Distinguish transport lag from replay lag.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '10. Compare sent, written, flushed and replayed WAL',
                'body', 'On the primary, inspect the WAL positions reported by connected physical standbys.',
                'sql', 'SELECT application_name, state, sent_lsn, write_lsn, flush_lsn, replay_lsn, pg_size_pretty(pg_wal_lsn_diff(sent_lsn, write_lsn)::bigint) AS send_to_write_bytes, pg_size_pretty(pg_wal_lsn_diff(write_lsn, flush_lsn)::bigint) AS write_to_flush_bytes, pg_size_pretty(pg_wal_lsn_diff(flush_lsn, replay_lsn)::bigint) AS flush_to_replay_bytes FROM pg_stat_replication;',
                'expected_result', 'The differences help identify whether WAL is waiting to be written, flushed or replayed. Interpret the results with timestamps and workload conditions.'
            ),

            jsonb_build_object(
                'type', 'command',
                'title', '11. Check standby replay progress',
                'body', 'On a standby, compare received and replayed WAL positions.',
                'sql', 'SELECT pg_last_wal_receive_lsn() AS received_lsn, pg_last_wal_replay_lsn() AS replayed_lsn, pg_last_xact_replay_timestamp() AS last_replayed_transaction_time;',
                'expected_result', 'The query displays the latest receive and replay positions and timestamp. A NULL timestamp can occur when no transaction has yet been replayed or after a period without replayable transactions.'
            ),

            jsonb_build_object(
                'type', 'concept',
                'title', '12. Why timestamp-based lag can mislead',
                'body', 'A timestamp difference based on the last replayed transaction is not always the same as current replication delay. When the primary is idle, the timestamp can become old even when the standby is fully caught up. Prefer WAL position comparisons and provider monitoring alongside timestamps.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '13. Production incident: WAL directory keeps growing',
                'body', 'Check pg_replication_slots for inactive slots and old restart_lsn values. Review standby connectivity, logical consumers, replication lag, WAL generation rate and disk capacity. Confirm whether archiving is failing. Do not drop a slot simply because it is inactive; identify its owner and dependencies first. Removing a required slot can break replication or logical decoding.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '14. Production incident: standby reports missing WAL',
                'body', 'The standby may have fallen behind beyond the available WAL retention window. Review primary logs, standby logs, slot status, archive availability and WAL retention settings. If required WAL is no longer available, the standby may need to be rebuilt from a fresh base backup or recovered through an appropriate archive-based procedure.'
            ),

            jsonb_build_object(
                'type', 'troubleshooting',
                'title', '15. Production incident: replication lag increases suddenly',
                'body', 'Check whether WAL is being generated unusually quickly, network throughput has declined, the standby disk is slow, replay is blocked by standby workload or the standby is resource constrained. Compare sent, written, flushed and replayed positions. Correlate database metrics with infrastructure and application monitoring before changing configuration.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '16. Hands-on DBA exercise',
                'body', 'In a suitable test environment, inspect replication slots and record their activity and restart_lsn. Compare primary and standby WAL positions. Simulate a controlled standby interruption only in a disposable lab, then observe slot retention and catch-up behavior. Monitor disk space throughout. Never create an unbounded WAL retention scenario on a production server.'
            ),

            jsonb_build_object(
                'type', 'interview',
                'title', '17. Replication slots and WAL interview questions',
                'questions', jsonb_build_array(
                    'What is a PostgreSQL replication slot?',
                    'Compare physical and logical replication slots.',
                    'What does restart_lsn represent?',
                    'How can an inactive replication slot fill disk space?',
                    'What is max_slot_wal_keep_size?',
                    'What happens when a standby needs WAL that is no longer available?',
                    'How do you identify whether lag is caused by transport or replay?',
                    'Why can last replayed transaction timestamps be misleading?',
                    'When is it safe to remove an unused replication slot?',
                    'How would you investigate sudden WAL directory growth?'
                )
            )

        ) AS content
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
WHERE l.slug = 'postgresql-replication-slots-wal-retention-lag';


-- DBAverse: PostgreSQL Synchronous Replication, Quorum and Commit Guarantees
-- Part 3G - Chunk 3 - Corrected
-- Run this complete script independently.

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'High Availability and Disaster Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Synchronous Replication, Quorum and Commit Guarantees'::text AS title,
        'postgresql-synchronous-replication-quorum-commit-guarantees'::text AS slug,
        'Understand synchronous replication modes, quorum-based acknowledgement, commit guarantees and production availability trade-offs.'::text AS summary,
        60 AS estimated_minutes,
        'advanced'::text AS difficulty,
        3 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. Why synchronous replication matters',
                'body','Asynchronous replication allows the primary to commit without waiting for standby acknowledgement. Synchronous replication can make transactions wait for one or more standby acknowledgements. This improves configured durability guarantees but adds network and standby latency.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. Understanding synchronous_commit',
                'body','synchronous_commit controls how much WAL acknowledgement a transaction waits for. Modes include remote_write, on, remote_apply, local and off. Each mode provides different acknowledgement guarantees and can be configured at session, role or database level.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. Synchronous commit acknowledgement modes',
                'body','remote_write waits for the standby to report WAL written to its operating system. on waits for standby WAL flush to durable storage. remote_apply waits for replay on the standby. local waits for local WAL flush without standby acknowledgement. off does not wait for local WAL flush before reporting success and can risk losing recently acknowledged transactions after a crash.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','4. Understanding synchronous_standby_names',
                'body','synchronous_standby_names identifies standby servers participating in synchronous acknowledgement. It supports priority-based FIRST and quorum-based ANY configurations. Standby application_name values must match the configured names.'
            ),

            jsonb_build_object(
                'type','command',
                'title','5. Inspect synchronous replication configuration',
                'body','Review the current synchronous replication settings on a self-managed PostgreSQL server.',
                'sql','SELECT name, setting, context, pending_restart FROM pg_settings WHERE name IN (''synchronous_commit'', ''synchronous_standby_names'') ORDER BY name;',
                'expected_result','Displays active values and restart requirements where applicable.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','6. Priority-based synchronous replication',
                'body','FIRST selects a required number of synchronous standbys according to priority order. If a selected standby becomes unavailable, another eligible standby may be selected.'
            ),

            jsonb_build_object(
                'type','command',
                'title','7. Example priority-based configuration',
                'body','Illustrative configuration for a self-managed PostgreSQL environment. Standby application names must match actual connections.',
                'sql','synchronous_standby_names = ''FIRST 1 (standby_a, standby_b)''',
                'expected_result','PostgreSQL requests synchronous acknowledgement from one eligible standby according to priority.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','8. Quorum-based synchronous replication',
                'body','ANY followed by a number configures quorum acknowledgement. A transaction waits for acknowledgement from the required number of eligible standbys, regardless of which specific standbys respond.'
            ),

            jsonb_build_object(
                'type','command',
                'title','9. Example quorum configuration',
                'body','Illustrative configuration requesting acknowledgement from any two eligible standby servers.',
                'sql','synchronous_standby_names = ''ANY 2 (standby_a, standby_b, standby_c)''',
                'expected_result','The primary requires acknowledgements from two eligible synchronous standbys.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','10. Quorum and availability trade-offs',
                'body','A higher acknowledgement requirement can improve the number of standby copies confirming a transaction but may reduce write availability when standbys are unavailable. A lower requirement allows writes with fewer acknowledgements but offers a different protection level. Consider latency, failure domains, RPO and RTO.'
            ),

            jsonb_build_object(
                'type','command',
                'title','11. Monitor synchronous standby state',
                'body','Inspect connected standby acknowledgement state on the primary.',
                'sql','SELECT application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication ORDER BY application_name;',
                'expected_result','Displays standby state and synchronization status where connections exist.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','12. Synchronous replication and read visibility',
                'body','remote_apply waits until WAL has been replayed on the synchronous standby. This can support read-after-write visibility there. Other acknowledgement modes can confirm WAL durability before it is replayed.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','13. Production issue: application commits are waiting',
                'body','Check synchronous replication configuration, connected standby availability, pg_stat_replication sync_state, wait events in pg_stat_activity, network latency, standby storage performance and server logs. Identify whether the primary waits for write, flush or replay acknowledgement. Assess durability before changing settings.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','14. Production issue: synchronous standby unavailable',
                'body','Verify connectivity, application_name, replication authentication, network paths and standby health. Check whether another eligible standby can satisfy the configured priority or quorum. Evaluate any temporary policy change with the incident owner. Disabling synchronous acknowledgement changes durability guarantees.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','15. Hands-on DBA exercise',
                'body','In a disposable self-managed PostgreSQL lab, configure one synchronous standby and inspect pg_stat_replication. Compare commit behavior under local, on and remote_apply modes. Record latency and acknowledgement differences. Test a controlled standby interruption and observe write availability. Never run this experiment on production.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','16. Synchronous replication interview questions',
                'questions',jsonb_build_array(
                    'What is the difference between synchronous and asynchronous replication?',
                    'Explain synchronous_commit modes.',
                    'Compare remote_write, on and remote_apply.',
                    'What does synchronous_standby_names control?',
                    'Compare FIRST and ANY configurations.',
                    'What is quorum-based synchronous replication?',
                    'How can synchronous replication affect write availability?',
                    'How do you identify a synchronous standby?',
                    'Why might application commits wait during a standby outage?',
                    'Does synchronous replication eliminate backups?'
                )
            ),

            jsonb_build_object(
                'type','concept',
                'title','17. Production design checklist',
                'body','Document RPO, RTO, acknowledgement mode, standby selection policy, network latency, failure domains, storage durability, monitoring thresholds and failover procedures. Test normal and failure scenarios on the exact PostgreSQL version and hosting platform.'
            )

        ) AS content
    FROM target_module tm
)
INSERT INTO public.lessons (
    module_id, title, slug, summary, content,
    estimated_minutes, difficulty, sort_order, is_published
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

-- Corrected verification: learning_paths joins through learning_modules.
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
WHERE l.slug = 'postgresql-synchronous-replication-quorum-commit-guarantees';


-- DBAverse: PostgreSQL Failover, Standby Promotion and Split-Brain Prevention
-- Part 3G - Chunk 4
-- Run this complete script independently in Supabase SQL Editor.

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'High Availability and Disaster Recovery'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'PostgreSQL Failover, Standby Promotion and Split-Brain Prevention'::text AS title,
        'postgresql-failover-standby-promotion-split-brain-prevention'::text AS slug,
        'Learn controlled and automated failover, standby promotion, fencing, split-brain prevention, recovery validation and production failover planning.'::text AS summary,
        65 AS estimated_minutes,
        'advanced'::text AS difficulty,
        4 AS sort_order,
        jsonb_build_array(

            jsonb_build_object(
                'type','concept',
                'title','1. What is database failover?',
                'body','Failover is the process of moving database service from a failed or unhealthy primary to a standby or replacement instance. It can be manual or automated. A successful failover requires more than promoting a standby: client connectivity, application behavior, write safety, monitoring and recovery procedures must also be addressed.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','2. Planned switchover versus unplanned failover',
                'body','A planned switchover is performed when the primary is healthy and the DBA can coordinate roles safely, ideally ensuring the target standby has received and replayed all required WAL. An unplanned failover occurs after an unexpected failure and may involve transaction loss depending on replication mode and the standby recovery position.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','3. Understanding standby promotion',
                'body','Promotion changes a standby into a writable primary. PostgreSQL provides pg_promote() and the pg_ctl promote command for appropriate self-managed environments. Promotion should only occur after the DBA or failover manager has established that the old primary cannot continue accepting writes.'
            ),

            jsonb_build_object(
                'type','command',
                'title','4. Check whether an instance is in recovery',
                'body','Before considering promotion, establish the current server role using this read-only query.',
                'sql','SELECT pg_is_in_recovery() AS is_standby;',
                'expected_result','true indicates the instance is in recovery, typically as a standby. false indicates that it is not currently in recovery.'
            ),

            jsonb_build_object(
                'type','command',
                'title','5. Inspect standby replay position',
                'body','Check the latest received and replayed WAL positions on a standby before a planned promotion.',
                'sql','SELECT pg_last_wal_receive_lsn() AS received_lsn, pg_last_wal_replay_lsn() AS replayed_lsn, pg_last_xact_replay_timestamp() AS last_replayed_transaction_time;',
                'expected_result','The result helps establish standby replay progress. A NULL value or an old timestamp must be interpreted with workload activity and replication state.'
            ),

            jsonb_build_object(
                'type','command',
                'title','6. Example manual promotion',
                'body','In a disposable self-managed lab, an authorized administrator can promote a standby using the following SQL function. Do not execute this against a production server without an approved failover decision and confirmation that the former primary is fenced.',
                'sql','SELECT pg_promote(wait => true, wait_seconds => 60);',
                'expected_result','Returns true if promotion completes within the requested wait period. Function availability and behavior depend on PostgreSQL version and privileges.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','7. What is split-brain?',
                'body','Split-brain occurs when two database servers independently accept writes while both are treated as the authoritative primary. This can produce divergent data histories and difficult recovery. It is a serious HA design failure, not merely a monitoring problem.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','8. Fencing the former primary',
                'body','Fencing ensures the former primary cannot continue accepting writes after a new primary is promoted. Methods can include power fencing, infrastructure isolation, storage fencing or controlled network and service isolation. A failover process must establish effective fencing before allowing the new primary to serve writes.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','9. Why a network partition is dangerous',
                'body','A network partition can make the primary unreachable to monitoring or applications while the primary itself remains operational. A standby may appear eligible for promotion even though the original primary can still accept writes. Failover decisions must distinguish server failure from communication failure and use quorum or fencing mechanisms where appropriate.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','10. Understanding RPO during failover',
                'body','Recovery Point Objective (RPO) defines the acceptable amount of data loss measured in time. Asynchronous replication can leave recently committed transactions absent from the promoted standby. Synchronous replication can reduce this risk according to its acknowledgement guarantees, but does not remove every possible infrastructure or operational failure scenario.'
            ),

            jsonb_build_object(
                'type','concept',
                'title','11. Understanding RTO during failover',
                'body','Recovery Time Objective (RTO) defines the target time to restore service. Failover time includes detection, decision-making, fencing, promotion, routing changes, application reconnection and validation. Automated failover may reduce decision time but requires careful testing and safeguards.'
            ),

            jsonb_build_object(
                'type','command',
                'title','12. Validate the promoted primary',
                'body','After a controlled lab promotion, confirm the server is no longer in recovery and inspect its readiness.',
                'sql','SELECT pg_is_in_recovery() AS is_standby, current_timestamp AS validation_time, current_database() AS connected_database;',
                'expected_result','After successful promotion, pg_is_in_recovery() should return false. Also validate application connectivity, write behavior and monitoring outside this query.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','13. Production incident: primary is unreachable',
                'body','Check infrastructure health, database process status, storage availability, network paths, DNS and monitoring signals. Determine whether the primary is actually stopped or only unreachable from one network location. Check standby health and replay progress. Do not promote solely because a monitoring probe failed.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','14. Production incident: old primary returns after failover',
                'body','Keep the former primary isolated from application writes. Determine its WAL history and relationship to the promoted primary. Do not simply reconnect it as a writable server. Rejoin it using a supported recovery procedure, commonly involving pg_rewind when prerequisites are satisfied or rebuilding it from a fresh base backup. Validate timeline and replication configuration.'
            ),

            jsonb_build_object(
                'type','troubleshooting',
                'title','15. Production incident: applications cannot connect after promotion',
                'body','Check database endpoint or DNS routing, connection pools, firewall rules, TLS, credentials, application retry behavior and role permissions. Confirm clients have stopped using the old primary endpoint. Validate that the promoted server accepts writes and that monitoring identifies the correct primary.'
            ),

            jsonb_build_object(
                'type','exercise',
                'title','16. Hands-on failover exercise',
                'body','In a disposable two-node PostgreSQL lab, document the primary and standby roles, establish replication, measure standby replay position and prepare a failover checklist. Perform a planned promotion only after confirming the primary is safely stopped or fenced. Validate the promoted primary, application connectivity and recovery of the former primary. Record actual RPO and RTO.'
            ),

            jsonb_build_object(
                'type','interview',
                'title','17. Failover and split-brain interview questions',
                'questions',jsonb_build_array(
                    'What is the difference between failover and switchover?',
                    'How do you promote a PostgreSQL standby?',
                    'What is split-brain?',
                    'Why is fencing important?',
                    'How can a network partition cause split-brain?',
                    'What is the difference between RPO and RTO?',
                    'Can asynchronous replication lose committed transactions during failover?',
                    'How do you validate a promoted primary?',
                    'How would you safely rejoin an old primary?',
                    'Why should a failed monitoring probe not automatically trigger promotion?'
                )
            )

        ) AS content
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
WHERE l.slug = 'postgresql-failover-standby-promotion-split-brain-prevention';


-- DBAverse
-- Part 3G: PostgreSQL High Availability and Disaster Recovery
-- Chunk 5: Backup-Based Disaster Recovery and PITR in Production

WITH target_module AS (
    SELECT
        lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp
        ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'High Availability and Disaster Recovery'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Backup-Based Disaster Recovery',
            'body', 'Backup-based disaster recovery restores a PostgreSQL database after data loss, corruption, infrastructure failure or a regional outage. A production DR strategy combines a valid base backup, archived WAL, documented recovery procedures and tested restoration. A backup is not proven usable until a restore has been completed and validated.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. Logical vs Physical Backups',
            'body', 'Logical backups export database objects and data using tools such as pg_dump and pg_dumpall. They are useful for selective object recovery, migrations and portability. Physical backups copy the PostgreSQL cluster files and are used with WAL to support point-in-time recovery. Choose the method according to recovery requirements, database size, portability and acceptable restore time.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '3. Review Backup and WAL Configuration',
            'body', 'Inspect the configuration relevant to physical backup and WAL archiving.',
            'commands', 'SHOW archive_mode;\nSHOW archive_command;\nSHOW wal_level;\nSHOW max_wal_senders;\nSHOW wal_keep_size;\nSELECT pg_current_wal_lsn();',
            'explanation', 'archive_mode controls whether WAL archiving is enabled. archive_command defines how completed WAL files are archived. wal_level must be appropriate for the replication and backup design. Configuration availability and change requirements depend on the PostgreSQL version and hosting environment.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '4. Base Backups and Recovery Requirements',
            'body', 'A physical base backup captures a consistent copy of the PostgreSQL cluster. For point-in-time recovery, the backup must be accompanied by the required continuous WAL sequence up to the intended recovery target. Store backups and WAL archives independently from the primary database infrastructure. A base backup without the required WAL may not support the intended recovery point.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '5. Create a Physical Base Backup',
            'body', 'Example command for a controlled backup host with network access and an appropriately authorized replication connection.',
            'commands', 'pg_basebackup -h DB_HOST -p 5432 -U backup_user -D /backup/base_$(date +%Y%m%d) -Fp -Xs -P',
            'explanation', 'This example uses a plain-format physical backup and streams WAL during the backup. Replace DB_HOST and backup_user with approved values. Confirm permissions, available disk space, PostgreSQL version compatibility and backup retention before use. Do not run an untested backup command against production.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. WAL Archiving and Continuity',
            'body', 'Write-Ahead Logging records database changes before modified data pages are written. WAL archiving preserves completed WAL segments outside the active database cluster. PITR depends on an unbroken sequence of WAL from the selected base backup through the desired recovery target. Monitor archive failures, archive backlog, missing segments and storage capacity.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Monitor WAL Archiving',
            'body', 'Use PostgreSQL statistics to inspect archiving activity.',
            'commands', 'SELECT archived_count, last_archived_wal, last_archived_time, failed_count, last_failed_wal, last_failed_time, stats_reset FROM pg_stat_archiver;',
            'explanation', 'A rising failed_count or an old last_archived_time may indicate an archive problem. Interpret these values alongside workload, WAL generation and archive destination health. Statistics reset after certain administrative events, so retain external monitoring history as well.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. What Is Point-in-Time Recovery?',
            'body', 'Point-in-time recovery restores a physical backup and replays WAL until a specified recovery target. The target can be a timestamp, transaction ID, named restore point or other supported recovery target. PITR is useful when an accidental change or logical error must be reversed to a point before the incident.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Configure a Recovery Target',
            'body', 'Illustrative recovery configuration for a dedicated recovery environment. Exact configuration differs between PostgreSQL major versions.',
            'commands', 'recovery_target_time = ''2026-12-29 10:30:00+00''\nrecovery_target_action = ''pause''\nrestore_command = ''cp /archive/%f %p''',
            'explanation', 'The timestamp is an example only. The restore_command must retrieve the requested WAL file from the actual archive. In supported PostgreSQL versions, recovery settings are configured through the appropriate recovery configuration mechanism, commonly postgresql.conf or postgresql.auto.conf, with a standby.signal or recovery.signal file as applicable. Verify the documentation for your major version before restoring.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '10. Recovery Target Actions',
            'body', 'A recovery target action determines what PostgreSQL does when the target is reached. Common choices include pause, promote and shutdown, subject to PostgreSQL version support. Pause allows an administrator to inspect the recovered database before deciding whether to continue or promote. Select the action deliberately and document the approval process.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '11. WAL File Missing During Recovery',
            'symptoms', 'Recovery stops because PostgreSQL cannot retrieve a required WAL segment.',
            'checks', 'Check PostgreSQL recovery logs, the restore_command, archive destination availability, file naming and permissions. Confirm that the required WAL segment exists and that the archive covers the entire required sequence.',
            'resolution', 'Restore the missing segment from a verified archive or backup source. If the WAL is genuinely unavailable, reassess the latest recoverable point and recovery strategy. Never fabricate a WAL file or assume that skipping a required segment is safe.',
            'prevention', 'Monitor archive success, retention, storage capacity and WAL continuity. Perform regular recovery tests.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '12. Recovery Fails Because of Version or Configuration Mismatch',
            'symptoms', 'The restored cluster fails to start or reports incompatible data files, invalid configuration or missing required files.',
            'checks', 'Check the PostgreSQL major version, backup provenance, data directory ownership, configuration paths, extension compatibility and recovery logs.',
            'resolution', 'Use a compatible PostgreSQL major version and the correct recovery configuration. Restore missing required files from trusted sources. Do not attempt to start a physical backup using an incompatible major version.',
            'prevention', 'Record PostgreSQL version, extensions, configuration and backup metadata with every backup.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. Recovery Validation Before Returning to Service',
            'body', 'After recovery, verify that PostgreSQL starts cleanly, the expected database and schemas exist, critical tables contain expected records, application queries work and constraints are valid. Confirm the actual recovered timestamp or recovery target. Review logs and extension health. Keep the recovered environment isolated until data validation and business approval are complete.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '14. Post-Recovery Validation Queries',
            'body', 'Run read-only checks against the recovered environment.',
            'commands', 'SELECT version();\nSELECT pg_is_in_recovery();\nSELECT current_database(), current_timestamp;\nSELECT datname, pg_size_pretty(pg_database_size(datname)) AS database_size FROM pg_database WHERE datistemplate = false ORDER BY datname;',
            'explanation', 'pg_is_in_recovery() helps identify whether the instance is still in recovery. Compare database names, sizes and application-level record checks against expected recovery evidence. Database size alone does not prove data correctness.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '15. RPO, RTO and Backup Retention',
            'body', 'Recovery Point Objective (RPO) is the maximum acceptable data loss measured in time. Recovery Time Objective (RTO) is the maximum acceptable time to restore service. Backup frequency, WAL archive frequency, backup transfer speed, restore throughput and validation steps all affect these objectives. Retention must preserve the base backups and WAL required for the recovery window.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '16. Hands-On Production DR Exercise',
            'body', 'Design a recovery exercise for a fictional PostgreSQL application. Assume the business requires an RPO of 15 minutes and an RTO of 2 hours. Document the latest verified base backup, WAL archive continuity, recovery target selection, restore environment, validation queries, application checks and approval to return to service. Perform the exercise only in an isolated test environment using approved backup copies.',
            'tasks', '1. Identify the selected base backup and its timestamp.\n2. Verify that the required WAL sequence is available.\n3. Estimate restore time using measured test results.\n4. Select a recovery target before the simulated incident.\n5. Restore in an isolated environment.\n6. Validate database and application data.\n7. Record actual RPO and RTO achieved.\n8. Document gaps and corrective actions.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '17. Production DR Interview Questions',
            'body', '1. What is the difference between a logical backup and a physical backup?\n2. What is required for PostgreSQL PITR?\n3. Why must WAL archives be continuous?\n4. How do you investigate a failed WAL archive?\n5. What is the purpose of recovery_target_time?\n6. Why should recovery be tested on an isolated server?\n7. How do RPO and RTO influence backup design?\n8. How do you validate a recovered database before application cutover?\n9. What would you do if a required WAL segment is missing?\n10. Why is a successful backup job not sufficient proof of recoverability?'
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
    'PostgreSQL Backup-Based Disaster Recovery and Point-in-Time Recovery in Production',
    'postgresql-backup-based-disaster-recovery-pitr-production',
    'Learn how PostgreSQL physical backups, WAL archiving and point-in-time recovery support production disaster recovery. Covers backup continuity, recovery targets, troubleshooting, RPO, RTO and recovery validation.',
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
    WHERE existing.slug = 'postgresql-backup-based-disaster-recovery-pitr-production'
);

-- Verify the lesson was inserted.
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
WHERE l.slug = 'postgresql-backup-based-disaster-recovery-pitr-production';


-- DBAverse
-- Part 3G: PostgreSQL High Availability and Disaster Recovery
-- Chunk 6: Failover Management Tools and Automated HA

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'High Availability and Disaster Recovery'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Why PostgreSQL Needs an HA Manager',
            'body', 'Streaming replication transfers database changes from a primary to one or more standby servers, but replication alone does not provide complete automated high availability. An HA manager monitors node health, coordinates leader election or promotion, manages cluster membership and helps prevent multiple nodes from acting as primary. A production design also needs fencing, reliable connectivity, monitoring and application connection routing.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. What Is Patroni?',
            'body', 'Patroni is an open-source PostgreSQL high-availability solution. It manages PostgreSQL clusters using a distributed configuration store such as etcd, Consul, ZooKeeper or Kubernetes API. Patroni monitors PostgreSQL nodes, coordinates leader ownership and can promote a suitable standby when the primary becomes unavailable. Its correctness depends on a properly designed distributed configuration store, cluster configuration and fencing strategy.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '3. Patroni Architecture',
            'body', 'A typical Patroni architecture includes PostgreSQL nodes running Patroni, a distributed configuration store (DCS), and an application routing layer such as HAProxy or a managed load balancer. The DCS stores cluster coordination information and leader ownership. Applications should connect through a controlled endpoint that routes writes to the current primary. The load balancer must check node roles rather than merely checking whether a TCP port is open.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '4. Inspect Patroni Cluster Status',
            'body', 'On a host where Patroni is installed and configured, use its control utility to inspect cluster membership.',
            'commands', 'patronictl -c /etc/patroni/patroni.yml list',
            'explanation', 'The configuration path is an example and varies by installation. The output normally includes cluster members, roles, state and replication information. Review the actual configuration and command options for the installed Patroni version.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. Patroni Failover and Leader Election',
            'body', 'When Patroni detects that the leader is unhealthy or its leadership lease cannot be maintained, cluster coordination determines whether a new leader can be selected. A suitable standby may be promoted according to cluster configuration and eligibility. Timeouts, synchronous mode, maximum lag and DCS availability affect failover behavior. Never assume that a node outage automatically means a safe promotion is possible.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. What Is repmgr?',
            'body', 'repmgr is an open-source toolset for managing and monitoring PostgreSQL replication and standby servers. It provides utilities for registering nodes, checking cluster status, monitoring replication and performing controlled standby promotion or switchover. repmgr can help automate selected operations, but it does not remove the need for a sound failure-detection, fencing and application-routing design.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '7. Inspect a repmgr Cluster',
            'body', 'On a configured repmgr installation, inspect the registered cluster nodes.',
            'commands', 'repmgr -f /etc/repmgr.conf cluster show',
            'explanation', 'The configuration file path is illustrative. The output provides node identity, role, status and connection information. Confirm that metadata is current and that all nodes are reachable before planning any switchover or failover.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Controlled Switchover with repmgr',
            'body', 'A planned switchover moves the primary role to a selected standby while the existing primary is still available for coordination. repmgr supports controlled switchover workflows. Before using them, verify standby health, replication catch-up, application impact, connection routing and the ability to prevent the former primary from accepting writes. Practice the workflow in a test cluster first.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '9. What Is pg_auto_failover?',
            'body', 'pg_auto_failover is an open-source PostgreSQL high-availability solution that uses a monitor service to coordinate node roles and failover decisions. PostgreSQL nodes communicate with the monitor, which tracks their state and guides transitions. The design aims to simplify automated failover while retaining explicit state management. Review supported PostgreSQL versions, deployment requirements and operational limitations before selecting it.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Inspect pg_auto_failover State',
            'body', 'On a configured pg_auto_failover installation, inspect the monitor view of a formation.',
            'commands', 'pg_autoctl show state',
            'explanation', 'Run this using the appropriate pg_autoctl configuration and environment. The state output helps identify node roles and transitions. A node may be in a transitional or unhealthy state, so do not treat a single command output as sufficient approval for manual promotion.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Compare Patroni, repmgr and pg_auto_failover',
            'body', 'Patroni provides flexible HA orchestration and commonly relies on a distributed configuration store. repmgr focuses on replication management, monitoring and controlled administration. pg_auto_failover uses a monitor service to coordinate node state transitions. Selection depends on infrastructure, operational skills, supported versions, automation requirements, failure-domain design and maintenance capabilities. No tool can compensate for missing backups or an unsafe network and fencing design.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. Managed Cloud PostgreSQL High Availability',
            'body', 'Managed PostgreSQL services may provide built-in standby management, automated failover, backups and monitoring. Examples include Amazon RDS for PostgreSQL Multi-AZ deployments, Azure Database for PostgreSQL Flexible Server HA and Google Cloud SQL for PostgreSQL HA. These services abstract much of the underlying infrastructure. Their failover behavior, availability guarantees, replication model, configuration access and recovery limitations differ by provider and deployment option.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. Application Connection Routing',
            'body', 'After failover, applications must connect to the new primary. Common approaches include provider-managed endpoints, DNS-based routing, HAProxy, PgBouncer combined with an appropriate routing layer, or Kubernetes service endpoints. Connection pools may retain stale connections after promotion. Applications should retry transient connection failures safely and use transaction-aware retry logic to avoid duplicate business operations.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '14. Automated Failover Does Not Occur',
            'symptoms', 'The primary is unavailable but no standby becomes primary.',
            'checks', 'Inspect the HA manager status, distributed configuration store or monitor health, node connectivity, standby replay position, failover eligibility and cluster logs. Check whether a quorum or fencing requirement is preventing promotion.',
            'resolution', 'Restore the coordination service or network when possible. Follow the documented recovery procedure and verify that the old primary cannot accept writes before any manual promotion. Do not force a new leader while the previous leader may still be active.',
            'prevention', 'Monitor the HA manager, coordination service, replication lag and node health. Test failure scenarios regularly.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '15. Failover Occurs but Applications Remain Disconnected',
            'symptoms', 'The standby has been promoted but application connections continue failing or reach the wrong node.',
            'checks', 'Inspect the routing endpoint, DNS resolution, proxy health checks, connection pool state, TLS configuration and PostgreSQL connection limits.',
            'resolution', 'Correct routing so write traffic reaches the new primary. Refresh stale connections using the application or pooler recovery procedure. Verify read and write operations against the intended endpoints.',
            'prevention', 'Test application reconnection behavior and endpoint changes during planned failover exercises.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '16. HA Manager Architecture Exercise',
            'body', 'Design a three-node PostgreSQL HA cluster for a business application. Compare Patroni, repmgr and pg_auto_failover. Select a coordination approach, define node failure detection, fencing, standby eligibility, application routing and backup strategy. Explain how the system behaves if the primary fails, the coordination service becomes unavailable or the network partitions the cluster.',
            'tasks', '1. Draw the primary and standby topology.\n2. Identify the HA manager and coordination components.\n3. Define how a failed primary is fenced.\n4. Explain how a standby becomes eligible for promotion.\n5. Design the application write endpoint.\n6. Define monitoring and alerting requirements.\n7. Document manual recovery if automation fails.\n8. Test the design in an isolated environment.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '17. PostgreSQL Automated HA Interview Questions',
            'body', '1. Why is streaming replication alone not a complete HA solution?\n2. What is Patroni and what is its DCS?\n3. What role does etcd play in a Patroni deployment?\n4. What is the difference between Patroni and repmgr?\n5. How does pg_auto_failover coordinate node transitions?\n6. Why is fencing important?\n7. What is split-brain and how can it be prevented?\n8. Why can applications remain disconnected after successful failover?\n9. How do managed PostgreSQL services simplify HA?\n10. What would you monitor in a production HA cluster?'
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
    'PostgreSQL Failover Management Tools and Automated High Availability',
    'postgresql-failover-management-tools-automated-ha',
    'Learn PostgreSQL automated HA using Patroni, repmgr and pg_auto_failover. Covers cluster coordination, failover, managed cloud PostgreSQL, application routing and production troubleshooting.',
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
    WHERE existing.slug = 'postgresql-failover-management-tools-automated-ha'
);

-- Verify the lesson.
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
WHERE l.slug = 'postgresql-failover-management-tools-automated-ha';


-- DBAverse
-- Part 3G: PostgreSQL High Availability and Disaster Recovery
-- Chunk 7: HA/DR Architecture Design, RPO/RTO and DR Testing

WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'postgresql-dba'
      AND lm.title = 'High Availability and Disaster Recovery'
    LIMIT 1
),
lesson_content AS (
    SELECT jsonb_build_array(

        jsonb_build_object(
            'type', 'concept',
            'title', '1. Designing a Production PostgreSQL HA/DR Architecture',
            'body', 'A production PostgreSQL architecture must protect against database process failure, server failure, storage failure, network outage, availability-zone failure, regional disaster and logical data corruption. High availability reduces service interruption during component failures. Disaster recovery restores service after a larger failure. A complete design combines replication, backups, WAL archiving, monitoring, application routing, security and tested operational procedures.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '2. High Availability vs Disaster Recovery',
            'body', 'High availability focuses on maintaining service through redundancy and failover. Disaster recovery focuses on restoring operations after a disruptive event, potentially using another site or region. Replication can quickly provide a replacement server, but it can also replicate accidental deletion or corruption. Independent backups and point-in-time recovery remain essential even in a highly available environment.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '3. Understand Recovery Point Objective (RPO)',
            'body', 'RPO defines the maximum acceptable amount of data loss, expressed as time. For example, an RPO of five minutes means the organization aims to recover to a point no more than five minutes before the incident. Synchronous replication may reduce data loss for certain failure scenarios, while asynchronous replication can have replication lag. Backup and WAL archive frequency also influence recoverability.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '4. Understand Recovery Time Objective (RTO)',
            'body', 'RTO defines the maximum acceptable time to restore a service after an outage. It includes failure detection, decision-making, promotion or restoration, endpoint changes, application reconnection, validation and business approval. A technically fast database promotion does not guarantee that the application service will meet its RTO.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '5. RPO and RTO Design Example',
            'body', 'Consider an application with an RPO of five minutes and an RTO of thirty minutes. The architecture must provide a recovery method that can meet those objectives under the relevant failure scenarios. Measure replication lag, backup restore time, WAL availability, endpoint switching and application recovery. Validate actual results through controlled exercises rather than relying only on architecture diagrams or vendor estimates.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '6. Availability Zones and Regional Disaster Recovery',
            'body', 'An availability-zone architecture distributes database infrastructure across independent failure domains within a region. Regional DR places recovery infrastructure in a separate geographic region. Cross-region replication and backup copying can reduce regional recovery time, but introduce network latency, cost, data transfer requirements and operational complexity. Verify the provider-specific behavior and supported PostgreSQL features.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '7. Synchronous and Asynchronous Replication in Architecture Design',
            'body', 'Synchronous replication waits for acknowledgement from configured standby servers according to the selected synchronous_commit mode and synchronous_standby_names policy. It can improve durability for acknowledged transactions but may increase commit latency or reduce write availability if required standbys are unavailable. Asynchronous replication usually reduces primary commit latency but may lose transactions that were not received or replayed before a failure.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '8. Backup Architecture and Independent Recovery Copies',
            'body', 'A reliable architecture maintains scheduled base backups and the WAL required for recovery. Backup copies should be protected from primary infrastructure failures, unauthorized modification and accidental deletion. Use separate access controls, encryption, retention policies and appropriate off-site or cross-region storage. Define backup ownership, restore permissions and the process for validating backup integrity.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '9. Monitor Replication Health',
            'body', 'On a PostgreSQL primary, inspect connected standby information.',
            'commands', 'SELECT application_name, client_addr, state, sync_state, sent_lsn, write_lsn, flush_lsn, replay_lsn, write_lag, flush_lag, replay_lag FROM pg_stat_replication;',
            'explanation', 'This view reports connected WAL sender processes. An empty result may mean there are no connected physical or logical standbys visible through this view. Lag columns can be NULL or behave differently depending on workload and version. Interpret positions and timestamps together.'
        ),

        jsonb_build_object(
            'type', 'command',
            'title', '10. Monitor Database Recovery State',
            'body', 'Check whether the connected PostgreSQL instance is in recovery.',
            'commands', 'SELECT pg_is_in_recovery();\nSELECT pg_last_wal_receive_lsn();\nSELECT pg_last_wal_replay_lsn();\nSELECT pg_last_xact_replay_timestamp();',
            'explanation', 'These functions provide useful context on a standby. On a primary, standby-specific receive and replay information may be NULL. A replay timestamp can appear old on an idle system even when there is no meaningful replication problem. Evaluate the result alongside workload and WAL activity.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '11. Monitoring and Alerting Requirements',
            'body', 'Monitor primary availability, standby availability, replication lag, WAL generation, replication slot retention, archive failures, disk capacity, backup completion, restore-test results and application connectivity. Alert thresholds should reflect business RPO and RTO. Monitoring must cover the HA manager and its coordination service as well as PostgreSQL itself.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '12. DR Runbooks and Operational Ownership',
            'body', 'A DR runbook documents incident classification, escalation contacts, decision authority, failure verification, promotion or restore procedure, endpoint changes, validation and business communication. Assign clear owners for database operations, infrastructure, networking, application teams and business approval. Keep procedures version-controlled and review them after infrastructure changes.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '13. Disaster Recovery Testing Strategies',
            'body', 'DR tests can include backup restoration, WAL recovery, standby promotion, simulated node loss, application reconnection and regional recovery exercises. Start with isolated restore tests and progressively test more complex scenarios. Record start and end times, data recovery point, failures, manual steps and actual service restoration time. Never begin a production failover exercise without an approved change and rollback plan.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '14. DR Test Misses the Required RTO',
            'symptoms', 'A restore or failover completes successfully but application service returns after the business recovery deadline.',
            'checks', 'Break down elapsed time into detection, approval, infrastructure provisioning, database recovery, validation, endpoint updates and application reconnection.',
            'resolution', 'Identify the slowest stages and improve automation, capacity, network readiness, restore throughput and ownership handoffs. Repeat the test to measure improvement.',
            'prevention', 'Track actual RTO for every exercise and maintain a remediation plan for delays.'
        ),

        jsonb_build_object(
            'type', 'troubleshooting',
            'title', '15. DR Test Recovers an Older-Than-Expected Data Point',
            'symptoms', 'The restored database is valid but the recovered data is older than the required RPO.',
            'checks', 'Inspect base backup timestamps, WAL archive continuity, archive failures, replication lag, recovery target and retention gaps.',
            'resolution', 'Use the latest verified recovery chain available and communicate the actual recovery point. Investigate missing WAL or replication failures before declaring the recovery successful.',
            'prevention', 'Monitor archive freshness and continuity. Perform recurring restore tests and compare actual recovery points with business RPO.'
        ),

        jsonb_build_object(
            'type', 'concept',
            'title', '16. PostgreSQL HA/DR on Managed Cloud Services',
            'body', 'Managed database platforms may provide zone redundancy, automated backups, point-in-time restore, standby replicas and regional recovery capabilities. Their configuration and limitations differ. A DBA must understand failover endpoint behavior, backup retention, replication options, maintenance windows, supported extensions, recovery restrictions and service-level commitments. Managed services reduce infrastructure administration but do not eliminate the need for application-level recovery testing.'
        ),

        jsonb_build_object(
            'type', 'exercise',
            'title', '17. Complete Production HA/DR Architecture Exercise',
            'body', 'Design a PostgreSQL architecture for a fictional payment application. It requires an RPO of five minutes and an RTO of thirty minutes. Include a primary, standby infrastructure, independent backups, WAL retention, monitoring, fencing, application routing and a regional DR strategy. Explain the behavior during primary failure, availability-zone outage, accidental data deletion and regional outage. State assumptions and identify which objectives require additional validation.',
            'tasks', '1. Draw the primary and standby topology.\n2. Define synchronous or asynchronous replication and justify the choice.\n3. Document fencing and split-brain prevention.\n4. Design backup and WAL retention.\n5. Define monitoring and escalation thresholds.\n6. Document regional recovery steps.\n7. Create a recovery validation checklist.\n8. Measure actual RPO and RTO in a controlled exercise.\n9. Identify security and access-control requirements.\n10. Record risks, assumptions and improvement actions.'
        ),

        jsonb_build_object(
            'type', 'interview',
            'title', '18. PostgreSQL HA/DR Architecture Interview Questions',
            'body', '1. What is the difference between HA and DR?\n2. Explain RPO and RTO with an example.\n3. Why are backups necessary when streaming replication exists?\n4. How do synchronous and asynchronous replication affect data loss?\n5. How would you design PostgreSQL DR across regions?\n6. What metrics would you monitor to protect RPO?\n7. How would you troubleshoot a DR test that exceeds RTO?\n8. What is the purpose of fencing?\n9. How do you validate a restored database?\n10. How frequently should DR tests be performed?\n11. What limitations should a DBA understand in managed PostgreSQL services?\n12. How do you prove that a DR strategy meets business requirements?'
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
    'PostgreSQL HA/DR Architecture Design, RPO/RTO and Disaster Recovery Testing',
    'postgresql-ha-dr-architecture-rpo-rto-disaster-recovery-testing',
    'Design production PostgreSQL high availability and disaster recovery architectures. Covers RPO, RTO, replication, backup strategy, regional recovery, monitoring, runbooks and DR testing.',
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
    WHERE existing.slug = 'postgresql-ha-dr-architecture-rpo-rto-disaster-recovery-testing'
);

-- Verify the lesson.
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
WHERE l.slug = 'postgresql-ha-dr-architecture-rpo-rto-disaster-recovery-testing';

