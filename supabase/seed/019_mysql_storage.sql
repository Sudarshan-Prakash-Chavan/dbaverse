WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Databases, Tables, Schemas and Data Dictionary'::text AS title,
        'mysql-databases-tables-schemas-data-dictionary'::text AS slug,
        'Understand MySQL databases, schemas, tables, columns, constraints, metadata, data dictionary architecture and production database object management.'::text AS summary,
        'beginner'::text AS difficulty,
        50 AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object('type','concept','title','1. MySQL database architecture and logical organization','body','MySQL organizes application data into databases containing tables, views, routines and other objects. Tables contain rows and columns. Understanding this logical structure is essential for database design, access management, storage planning and troubleshooting.'),
            jsonb_build_object('type','concept','title','2. Databases and schemas in MySQL','body','In MySQL, the terms database and schema are generally synonymous. A database provides a logical namespace for objects such as tables, views and stored routines. This differs from systems such as PostgreSQL, where a database can contain multiple schemas.'),
            jsonb_build_object('type','command','title','3. List available databases','body','SHOW DATABASES;','note','The result is restricted by the privileges of the connected account.'),
            jsonb_build_object('type','concept','title','4. Creating databases safely','body','CREATE DATABASE creates a logical database. Production DBAs should define its default character set and collation deliberately. Naming standards, ownership, application requirements and compatibility should be reviewed before creation.'),
            jsonb_build_object('type','command','title','5. Create a database with explicit defaults','body','CREATE DATABASE application_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;','note','The example collation is suitable for supported MySQL 8.0 versions. Verify collation availability and application requirements for your version.'),
            jsonb_build_object('type','concept','title','6. Tables, rows and columns','body','A table represents a logical collection of related records. Columns define attributes and their data types, while rows store individual records. Table design influences storage consumption, indexing, query performance and data integrity.'),
            jsonb_build_object('type','command','title','7. Create a sample application table','body','CREATE TABLE application_db.customers (customer_id BIGINT NOT NULL AUTO_INCREMENT, customer_name VARCHAR(150) NOT NULL, email VARCHAR(255), created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY (customer_id)) ENGINE=InnoDB;','note','This is an illustrative table definition. Review naming, constraints, data types and application requirements before using a production design.'),
            jsonb_build_object('type','concept','title','8. MySQL data types','body','MySQL supports numeric, string, date/time, binary, JSON and spatial data types. Choose types based on the valid data range, precision, storage requirements and application semantics. Avoid selecting unnecessarily large types without a capacity or compatibility reason.'),
            jsonb_build_object('type','concept','title','9. Primary keys and unique constraints','body','A primary key uniquely identifies each row and cannot contain NULL values. A table has one primary key, which can consist of multiple columns. Unique constraints enforce uniqueness for other candidate keys and help protect data integrity.'),
            jsonb_build_object('type','command','title','10. Inspect table structure','body','DESCRIBE application_db.customers; SHOW CREATE TABLE application_db.customers;','note','SHOW CREATE TABLE provides a useful view of the effective table definition, including indexes and storage engine details.'),
            jsonb_build_object('type','concept','title','11. Foreign keys and referential integrity','body','InnoDB supports foreign key constraints to enforce relationships between tables. A foreign key can prevent invalid references and define supported update or delete behavior. Parent and child columns must have compatible definitions and appropriate indexes.'),
            jsonb_build_object('type','concept','title','12. Views and logical abstraction','body','A view is a stored query that presents data from one or more underlying tables. Views can simplify reporting and provide controlled access to selected columns or rows. A view is not necessarily a separately stored copy of its query result.'),
            jsonb_build_object('type','command','title','13. Inspect database objects','body','SHOW FULL TABLES FROM application_db; SELECT TABLE_SCHEMA, TABLE_NAME, TABLE_TYPE FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = ''application_db'' ORDER BY TABLE_NAME;','note','INFORMATION_SCHEMA visibility is subject to account privileges.'),
            jsonb_build_object('type','concept','title','14. MySQL data dictionary','body','Modern MySQL versions use a transactional data dictionary to store metadata about database objects. The dictionary is integrated with the server and InnoDB architecture. Administrators should use supported SQL metadata interfaces rather than attempting to edit internal dictionary files or tables directly.'),
            jsonb_build_object('type','command','title','15. Query metadata using INFORMATION_SCHEMA','body','SELECT TABLE_SCHEMA, TABLE_NAME, ENGINE, TABLE_ROWS, DATA_LENGTH, INDEX_LENGTH FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = ''application_db'' ORDER BY TABLE_NAME;','note','TABLE_ROWS can be an estimate for InnoDB tables. Do not treat it as an exact row count without checking the table.'),
            jsonb_build_object('type','troubleshooting','title','16. Database object is missing or inaccessible','symptoms','An application reports that a database or table does not exist, or a DBA cannot see an expected object.','diagnosis','Verify the current database, object name, letter case, server endpoint, account privileges and INFORMATION_SCHEMA visibility. Confirm that the object exists on the intended MySQL instance.','resolution','Connect to the correct instance, correct the object reference or grant the required least-privilege access. Avoid recreating an object until its existence and data location have been confirmed.'),
            jsonb_build_object('type','exercise','title','17. Exercise: build and inspect a database structure','body','Create a sample database with two related InnoDB tables. Define appropriate data types, primary keys and a foreign key. Inspect the table definitions using SHOW CREATE TABLE and query INFORMATION_SCHEMA to produce a basic database object inventory.'),
            jsonb_build_object('type','interview','title','18. DBA interview questions','body','1. What is the difference between a database and schema in MySQL? 2. What is the purpose of a primary key? 3. How do foreign keys protect data integrity? 4. What is the MySQL data dictionary? 5. How do SHOW CREATE TABLE and INFORMATION_SCHEMA differ? 6. Why can INFORMATION_SCHEMA.TABLES row counts be estimates?')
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL InnoDB Storage Engine Architecture: Pages, Extents, Segments and Tablespaces'::text AS title,
        'mysql-innodb-pages-extents-segments-tablespaces'::text AS slug,
        'Understand how InnoDB organizes persistent data through pages, extents, segments, and tablespaces.'::text AS summary,
        'intermediate'::text AS difficulty,
        65::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type','text',
                'title','1. InnoDB storage architecture overview',
                'body','InnoDB is the default transactional storage engine in MySQL. It manages table data, indexes, transactions, and crash recovery. Its storage architecture is built around pages, extents, segments, and tablespaces. Understanding these layers helps DBAs investigate storage growth, fragmentation, I/O behavior, and capacity issues.'
            ),
            jsonb_build_object(
                'type','text',
                'title','2. The InnoDB page',
                'body','A page is the fundamental unit of InnoDB data organization and I/O. The commonly used default page size is 16 KiB, although innodb_page_size is selected when the instance is initialized and has supported alternative values. A page contains a header, records or index entries, free space, and trailer information. Page size affects storage layout and cannot normally be changed for an existing initialized instance.'
            ),
            jsonb_build_object(
                'type','code',
                'title','3. Inspect the configured InnoDB page size',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_page_size'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','4. Page types and their purpose',
                'body','InnoDB uses different page types for different internal purposes. Common examples include index pages, undo log pages, inode pages, allocation bitmap pages, and system pages. Index pages hold clustered or secondary index records. Allocation metadata helps InnoDB track which pages and extents are available or assigned.'
            ),
            jsonb_build_object(
                'type','text',
                'title','5. Page organization and record layout',
                'body','An InnoDB index page contains a page header, infimum and supremum system records, user records, a page directory, and a page trailer. Records are linked in key order within the page. The page directory helps locate records efficiently. Page splits can occur when inserts require additional space in a full index page.'
            ),
            jsonb_build_object(
                'type','text',
                'title','6. Understanding extents',
                'body','An extent is a group of consecutive pages allocated as a unit. In the common 16 KiB page-size configuration, an extent contains 64 pages and represents 1 MiB. Extents help InnoDB allocate storage efficiently rather than managing every page independently. The number of pages per extent depends on the configured page size.'
            ),
            jsonb_build_object(
                'type','code',
                'title','7. Inspect tablespace metadata',
                'language','sql',
                'code','SELECT SPACE, NAME, SPACE_TYPE, FILE_SIZE, ALLOCATED_SIZE FROM INFORMATION_SCHEMA.INNODB_TABLESPACES ORDER BY NAME;'
            ),
            jsonb_build_object(
                'type','text',
                'title','8. Segments and allocation',
                'body','A segment is a logical allocation structure used by InnoDB for index and other storage purposes. An index commonly uses separate segments for its B-tree structure, including leaf and non-leaf pages. Segments obtain pages and extents from tablespace allocation structures. This design allows related index pages to be managed together.'
            ),
            jsonb_build_object(
                'type','text',
                'title','9. Tablespaces explained',
                'body','A tablespace is a logical storage container for InnoDB data. Important types include the system tablespace, file-per-table tablespaces, general tablespaces, undo tablespaces, and temporary tablespace. Each type has different ownership, lifecycle, and operational characteristics. DBAs should identify the tablespace type before planning relocation, reclaiming space, or troubleshooting capacity.'
            ),
            jsonb_build_object(
                'type','text',
                'title','10. System tablespace',
                'body','The system tablespace commonly stores the InnoDB data dictionary and internal structures, and may contain user data depending on configuration and history. It is often represented by one or more files such as ibdata files. Its size and growth behavior should be monitored carefully because space allocated to the system tablespace is not generally returned to the operating system simply by deleting rows.'
            ),
            jsonb_build_object(
                'type','code',
                'title','11. Inspect system tablespace configuration',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_data_file_path'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','12. File-per-table tablespaces',
                'body','When innodb_file_per_table is enabled, newly created InnoDB tables normally use individual .ibd tablespace files. This improves operational flexibility because a table can have its own file and may be moved or rebuilt independently using supported procedures. Dropping a file-per-table table can release its tablespace file to the filesystem, subject to operational and filesystem behavior.'
            ),
            jsonb_build_object(
                'type','code',
                'title','13. Check file-per-table configuration',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_file_per_table'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','14. General tablespaces',
                'body','General tablespaces allow multiple tables to share a named InnoDB tablespace. They can provide deliberate storage grouping and placement. A table can be created in a general tablespace using the TABLESPACE clause. DBAs must understand that dropping one table does not necessarily remove the shared tablespace file because other objects may still use it.'
            ),
            jsonb_build_object(
                'type','text',
                'title','15. Temporary and undo tablespaces',
                'body','Temporary tablespaces support internal temporary operations and user-created temporary objects. Undo tablespaces store undo records required for transaction rollback and consistent reads. Undo retention and purge behavior can affect storage consumption. Monitor long-running transactions because they can prevent old row versions from being purged and contribute to undo growth.'
            ),
            jsonb_build_object(
                'type','code',
                'title','16. Inspect undo and temporary tablespace settings',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_undo%''; SHOW VARIABLES LIKE ''innodb_temp_data_file_path'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','17. Storage troubleshooting and DBA investigation',
                'body','When InnoDB storage grows unexpectedly, check table and index sizes, tablespace allocation, long-running transactions, undo history, temporary workloads, and filesystem capacity. Compare allocated size with actual data estimates. Avoid deleting InnoDB files manually. Use supported SQL operations and documented recovery procedures. A tablespace file remaining large after deleting rows does not automatically indicate corruption.'
            ),
            jsonb_build_object(
                'type','exercise',
                'title','18. Practical DBA exercise',
                'body','On a non-production MySQL instance, inspect innodb_page_size, innodb_file_per_table, and innodb_data_file_path. Query INFORMATION_SCHEMA.INNODB_TABLESPACES and identify the system, file-per-table, undo, and temporary tablespaces where available. Explain the difference between a page, extent, segment, and tablespace. Finally, describe why deleting rows may not immediately reduce the filesystem size of a tablespace.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL InnoDB Clustered and Secondary Index Storage Internals'::text AS title,
        'mysql-innodb-clustered-secondary-index-storage-internals'::text AS slug,
        'Learn how InnoDB stores table rows in clustered indexes and maintains secondary indexes, index records, and B-tree structures.'::text AS summary,
        'intermediate'::text AS difficulty,
        70::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type','text',
                'title','1. Introduction to InnoDB index storage',
                'body','InnoDB stores table data using index structures. Unlike storage engines that keep table rows separately from indexes, InnoDB organizes the table around a clustered index. Understanding clustered and secondary indexes is essential for diagnosing query performance, storage growth, index fragmentation, and unexpected I/O.'
            ),
            jsonb_build_object(
                'type','text',
                'title','2. What is a clustered index?',
                'body','A clustered index determines the physical organization of InnoDB table records within its B-tree structure. The leaf pages of the clustered index contain the complete row data. In most tables, the primary key defines the clustered index. This means primary-key selection influences how records are organized and how secondary indexes reference rows.'
            ),
            jsonb_build_object(
                'type','text',
                'title','3. Primary key and clustered index selection',
                'body','When a primary key exists, InnoDB uses it as the clustered index. If no primary key exists, InnoDB selects the first suitable UNIQUE index whose columns are all NOT NULL. If neither is available, InnoDB creates a hidden row identifier and uses it as the clustered index. DBAs should define an intentional primary key rather than relying on the hidden identifier.'
            ),
            jsonb_build_object(
                'type','code',
                'title','4. Inspect table indexes',
                'language','sql',
                'code','SHOW INDEX FROM your_database.your_table;'
            ),
            jsonb_build_object(
                'type','text',
                'title','5. Clustered index leaf pages',
                'body','Clustered index leaf pages contain complete records, including the table columns. The B-tree internal pages contain key values and child-page references used to navigate to the correct leaf page. Searching by primary key can therefore locate the complete row through the clustered index without requiring another lookup into a separate row-storage structure.'
            ),
            jsonb_build_object(
                'type','text',
                'title','6. Secondary index architecture',
                'body','A secondary index is a separate B-tree containing its indexed columns and the corresponding clustered-index key. InnoDB uses the primary-key value stored in a secondary index to locate the full row in the clustered index when additional columns are needed. This process is commonly called a secondary-index lookup followed by a clustered-index lookup.'
            ),
            jsonb_build_object(
                'type','code',
                'title','7. Create a sample table and indexes',
                'language','sql',
                'code','CREATE TABLE employee_demo (employee_id BIGINT NOT NULL, email VARCHAR(255) NOT NULL, department_id INT NOT NULL, employee_name VARCHAR(150) NOT NULL, PRIMARY KEY (employee_id), UNIQUE KEY uk_employee_email (email), KEY idx_department (department_id));'
            ),
            jsonb_build_object(
                'type','text',
                'title','8. How secondary indexes locate rows',
                'body','Suppose a query searches an employee by department_id. The secondary index idx_department identifies matching department entries and their employee_id values. If the query also needs employee_name, InnoDB may use employee_id to retrieve the complete clustered record. The optimizer can choose another access path when it estimates that doing so is cheaper.'
            ),
            jsonb_build_object(
                'type','text',
                'title','9. Covering indexes',
                'body','A covering index contains all columns required by a query. When a secondary index covers the requested columns, InnoDB may return the result directly from that index without fetching the full clustered row. Covering indexes can reduce random I/O, but wider indexes consume more storage and increase the cost of inserts, updates, and deletes.'
            ),
            jsonb_build_object(
                'type','code',
                'title','10. Inspect a covering-index query plan',
                'language','sql',
                'code','EXPLAIN SELECT employee_id, department_id FROM employee_demo WHERE department_id = 10;'
            ),
            jsonb_build_object(
                'type','text',
                'title','11. Composite index column order',
                'body','A composite index contains multiple columns in a defined order. MySQL can generally use the leftmost prefix of a composite B-tree index. For an index on (department_id, employee_name), predicates using department_id can use the leading index column. A predicate using only employee_name generally cannot use the same index as efficiently for direct lookup.'
            ),
            jsonb_build_object(
                'type','code',
                'title','12. Create and test a composite index',
                'language','sql',
                'code','CREATE INDEX idx_department_employee ON employee_demo (department_id, employee_name); EXPLAIN SELECT employee_id, employee_name FROM employee_demo WHERE department_id = 10 AND employee_name = ''Asha'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','13. Index record size and primary-key width',
                'body','Secondary index records include the primary-key columns needed to identify the clustered row. A very wide primary key therefore increases the storage footprint of every secondary index. Large primary keys also increase memory usage and may reduce the number of index entries that fit in each page. Compact, stable primary keys are often beneficial for large transactional tables.'
            ),
            jsonb_build_object(
                'type','text',
                'title','14. B-tree page splits and fragmentation',
                'body','When a B-tree page does not have sufficient free space for an inserted record, InnoDB may split the page and redistribute records. Random insert patterns can cause more page splits than inserts that follow an increasing key pattern. Updates that change indexed values can also require index maintenance. These behaviors affect write amplification, page utilization, and storage consumption.'
            ),
            jsonb_build_object(
                'type','text',
                'title','15. Index selectivity and cardinality',
                'body','Selectivity describes how effectively an index narrows the number of matching rows. An index on a column with many distinct values may be useful for selective searches. An index on a low-cardinality column may be less useful for some queries, although it can still help depending on data distribution and query shape. Optimizer statistics influence cardinality estimates and access-path decisions.'
            ),
            jsonb_build_object(
                'type','code',
                'title','16. Inspect index statistics',
                'language','sql',
                'code','SHOW INDEX FROM employee_demo; SELECT TABLE_SCHEMA, TABLE_NAME, INDEX_NAME, STAT_NAME, STAT_VALUE FROM mysql.innodb_index_stats WHERE TABLE_NAME = ''employee_demo'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','17. DBA troubleshooting and index design',
                'body','When an indexed query performs poorly, inspect its execution plan, predicates, index column order, estimated rows, actual workload, and table statistics. Check whether the index is selective and whether the query needs columns absent from the secondary index. Avoid adding indexes without measuring their benefit because each additional index increases storage and write-maintenance overhead.'
            ),
            jsonb_build_object(
                'type','exercise',
                'title','18. Practical DBA exercise',
                'body','Create the employee_demo table in a non-production MySQL environment. Inspect its primary and secondary indexes using SHOW INDEX. Compare EXPLAIN output for queries filtering by department_id, email, and employee_name. Add a composite index and compare the plans. Explain why a wide primary key increases secondary-index storage and why a covering index can reduce clustered-index lookups.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL InnoDB Undo, Redo and Doublewrite Storage Internals'::text AS title,
        'mysql-innodb-undo-redo-doublewrite-storage-internals'::text AS slug,
        'Understand how InnoDB uses undo logs, redo logs, checkpoints and the doublewrite mechanism to protect transactional data.'::text AS summary,
        'advanced'::text AS difficulty,
        75::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type','text',
                'title','1. InnoDB transactional storage architecture',
                'body','InnoDB must preserve transaction consistency while supporting concurrent changes and recovering from unexpected shutdowns. It uses several complementary storage structures. Undo records support rollback and consistent reads. Redo records support crash recovery. Data pages hold table and index contents. The doublewrite mechanism protects against certain partial-page write failures.'
            ),
            jsonb_build_object(
                'type','text',
                'title','2. Understanding undo logs',
                'body','Undo logs contain information needed to reverse changes made by transactions and to reconstruct older row versions for consistent reads. When a transaction updates or deletes a row, InnoDB records the necessary previous-version information. Undo records are associated with transaction processing and are managed through undo tablespaces and internal structures.'
            ),
            jsonb_build_object(
                'type','text',
                'title','3. Undo and multi-version concurrency control',
                'body','InnoDB uses multi-version concurrency control, commonly called MVCC, to provide consistent reads. A transaction can read a version of a row that existed before another transaction committed its changes. Undo information helps reconstruct the required older version. This reduces read-write blocking under supported isolation-level behavior.'
            ),
            jsonb_build_object(
                'type','text',
                'title','4. Undo retention and purge',
                'body','Undo records cannot always be discarded immediately after a transaction commits. Other active transactions may still need older row versions. InnoDB purge processes remove obsolete undo records when they are no longer required. Long-running transactions and old read views can delay purge, allowing history and undo-related storage consumption to grow.'
            ),
            jsonb_build_object(
                'type','code',
                'title','5. Inspect InnoDB transaction information',
                'language','sql',
                'code','SELECT * FROM INFORMATION_SCHEMA.INNODB_TRX;'
            ),
            jsonb_build_object(
                'type','text',
                'title','6. Undo tablespaces',
                'body','Undo tablespaces store undo segments separately from ordinary table data. MySQL installations may use multiple undo tablespaces depending on version and configuration. Their lifecycle and management capabilities are version-dependent. DBAs should inspect the active configuration and documentation before attempting undo tablespace truncation, replacement, or removal.'
            ),
            jsonb_build_object(
                'type','code',
                'title','7. Inspect undo configuration',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_undo%'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','8. Redo logs and their purpose',
                'body','Redo logs record information about changes that must be recoverable after a crash. InnoDB uses redo to bring data pages forward to a consistent state during crash recovery. Redo logging allows modified data pages to be written to their final locations later while preserving durability requirements.'
            ),
            jsonb_build_object(
                'type','text',
                'title','9. Write-ahead logging principle',
                'body','InnoDB follows the write-ahead logging principle. Relevant redo records must be safely written according to the transaction durability requirements before corresponding dirty data pages can be relied upon for recovery. This reduces the need to synchronously write every modified data page at commit time. Redo therefore plays a central role in transactional durability.'
            ),
            jsonb_build_object(
                'type','code',
                'title','10. Inspect redo-related configuration',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_redo_log_capacity''; SHOW VARIABLES LIKE ''innodb_log_buffer_size''; SHOW VARIABLES LIKE ''innodb_flush_log_at_trx_commit'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','11. Redo log buffer and disk persistence',
                'body','The redo log buffer is an in-memory area that temporarily holds redo records before they are written to redo log files. The innodb_log_buffer_size setting controls its configured size. Large transactions may generate substantial redo. The server periodically flushes redo based on transaction activity and configuration. The durability behavior also depends on operating-system and storage-device guarantees.'
            ),
            jsonb_build_object(
                'type','text',
                'title','12. innodb_flush_log_at_trx_commit',
                'body','The innodb_flush_log_at_trx_commit setting controls redo flushing behavior at transaction commit. A value of 1 requests a write and flush at each commit, providing the strongest normal InnoDB durability behavior. A value of 2 writes at commit but flushes approximately once per second. A value of 0 writes and flushes approximately once per second. The latter settings can lose recently committed transactions after an operating-system or power failure.'
            ),
            jsonb_build_object(
                'type','text',
                'title','13. Checkpoints and dirty pages',
                'body','A dirty page is a buffer-pool page modified in memory but not yet written to its data file. Checkpointing advances the recovery position by ensuring older modifications have been persisted to data pages. Checkpoint activity helps control how much redo must be processed during crash recovery. Checkpoint pressure can increase when redo generation is high or data-page flushing cannot keep up.'
            ),
            jsonb_build_object(
                'type','text',
                'title','14. Doublewrite mechanism',
                'body','The doublewrite mechanism protects against partial-page writes, also called torn pages. InnoDB writes page contents to a doublewrite area before writing them to their final data-file locations. If a crash leaves a page partially written, recovery can use a valid copy from the doublewrite area when available. Exact implementation details and configuration options depend on the MySQL version.'
            ),
            jsonb_build_object(
                'type','code',
                'title','15. Inspect doublewrite configuration',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_doublewrite'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','16. Crash recovery sequence',
                'body','After an unexpected shutdown, InnoDB performs crash recovery during startup. It examines redo information and reapplies required changes to data pages. Transaction state and undo information help determine which incomplete transactions must be rolled back. Recovery duration depends on workload, redo volume, storage performance, and the amount of work required to restore a consistent state.'
            ),
            jsonb_build_object(
                'type','text',
                'title','17. Production DBA troubleshooting',
                'body','When investigating redo growth, check transaction volume, redo capacity, checkpoint progress, storage latency, and long-running transactions. When undo history grows, investigate old transactions and purge progress. For durability concerns, review innodb_flush_log_at_trx_commit and storage guarantees. Do not manually delete redo, undo, or doublewrite files. Use supported MySQL procedures and tested recovery plans.'
            ),
            jsonb_build_object(
                'type','exercise',
                'title','18. Practical DBA exercise',
                'body','On a non-production MySQL instance, inspect innodb_undo configuration, innodb_redo_log_capacity, innodb_log_buffer_size, innodb_flush_log_at_trx_commit, and innodb_doublewrite. Open a transaction, modify a test row, and observe its presence in INFORMATION_SCHEMA.INNODB_TRX. Explain how undo supports rollback and MVCC, how redo supports crash recovery, and how doublewrite protects against torn pages. Never simulate a crash on a production database.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL InnoDB Buffer Pool, Page Flushing and Storage I/O Management'::text AS title,
        'mysql-innodb-buffer-pool-page-flushing-storage-io-management'::text AS slug,
        'Understand buffer pool organization, page caching, dirty-page flushing, I/O capacity and storage performance management.'::text AS summary,
        'advanced'::text AS difficulty,
        75::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type','text',
                'title','1. InnoDB buffer pool architecture',
                'body','The InnoDB buffer pool is a memory area that caches table and index pages. Instead of reading every requested page from disk, InnoDB can serve frequently accessed pages from memory. The buffer pool is one of the most important components affecting MySQL read performance. Its size, workload characteristics and memory pressure must be considered together.'
            ),
            jsonb_build_object(
                'type','text',
                'title','2. Buffer pool pages and frames',
                'body','The buffer pool is divided into page-sized frames. When InnoDB reads a data or index page from storage, it places the page into a buffer pool frame. Subsequent requests can reuse the cached page. The buffer pool contains clean pages and dirty pages. Clean pages match their persisted storage contents, while dirty pages contain changes not yet flushed to disk.'
            ),
            jsonb_build_object(
                'type','code',
                'title','3. Inspect buffer pool configuration',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_buffer_pool_size''; SHOW VARIABLES LIKE ''innodb_buffer_pool_instances''; SHOW VARIABLES LIKE ''innodb_page_size'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','4. Buffer pool size planning',
                'body','The innodb_buffer_pool_size setting controls the total buffer pool size. A larger buffer pool can reduce physical reads when the working dataset fits in memory, but it must leave sufficient memory for connections, temporary operations, performance instrumentation, the operating system and other processes. Avoid sizing the buffer pool using a fixed percentage without workload and host-memory analysis.'
            ),
            jsonb_build_object(
                'type','text',
                'title','5. Buffer pool LRU management',
                'body','InnoDB uses an LRU-based page management strategy to decide which cached pages should be retained or evicted. Frequently accessed pages should remain available while less useful pages can be removed. InnoDB uses additional mechanisms to reduce the risk that one-time scans displace valuable working-set pages. This helps maintain cache efficiency.'
            ),
            jsonb_build_object(
                'type','text',
                'title','6. Buffer pool read operations',
                'body','When a requested page is already cached, InnoDB can access it from memory. When the page is absent, InnoDB performs a storage read and loads it into the buffer pool. Read-ahead mechanisms may also load pages expected to be accessed soon. Excessive physical reads can indicate an insufficient working-set cache, inefficient queries, or storage pressure.'
            ),
            jsonb_build_object(
                'type','code',
                'title','7. Inspect buffer pool activity',
                'language','sql',
                'code','SHOW GLOBAL STATUS LIKE ''Innodb_buffer_pool_read%''; SHOW GLOBAL STATUS LIKE ''Innodb_buffer_pool_pages%'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','8. Buffer pool hit ratio',
                'body','A commonly used approximate buffer pool hit ratio is calculated from logical read requests and physical reads. A high hit ratio can indicate effective caching, but it does not prove that the database is healthy. A workload may still suffer from poor query plans, lock contention, CPU saturation or excessive I/O. Evaluate counter deltas over a meaningful time interval rather than relying on lifetime totals.'
            ),
            jsonb_build_object(
                'type','text',
                'title','9. Dirty pages and flushing',
                'body','When transactions modify cached pages, those pages become dirty. InnoDB must eventually write dirty pages to their data files. Page flushing is performed by background processes and coordinated with checkpointing. If dirty pages accumulate faster than they can be flushed, the system may experience increased write pressure and reduced workload throughput.'
            ),
            jsonb_build_object(
                'type','code',
                'title','10. Inspect dirty page metrics',
                'language','sql',
                'code','SHOW GLOBAL STATUS LIKE ''Innodb_buffer_pool_pages_dirty''; SHOW GLOBAL STATUS LIKE ''Innodb_buffer_pool_pages_flushed'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','11. Page cleaner threads',
                'body','InnoDB page cleaner threads perform background flushing of dirty buffer pool pages. Their work is influenced by checkpoint age, dirty-page thresholds, I/O capacity settings and workload activity. If storage cannot keep up with page writes, flushing may become a bottleneck. Increasing background flushing activity without understanding storage limits can worsen contention.'
            ),
            jsonb_build_object(
                'type','text',
                'title','12. InnoDB I/O capacity',
                'body','The innodb_io_capacity and innodb_io_capacity_max settings influence the background I/O work InnoDB may perform for flushing and related tasks. Values should reflect measured storage capabilities rather than arbitrary large numbers. Excessive settings can generate unnecessary I/O, while values that are too low can allow dirty pages and checkpoint pressure to accumulate.'
            ),
            jsonb_build_object(
                'type','code',
                'title','13. Inspect I/O capacity settings',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_io_capacity''; SHOW VARIABLES LIKE ''innodb_io_capacity_max''; SHOW VARIABLES LIKE ''innodb_page_cleaners'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','14. Read-ahead and storage access patterns',
                'body','Read-ahead attempts to load pages before they are explicitly requested. Linear read-ahead recognizes sequential access patterns, while random read-ahead can respond to certain access patterns within extents. Read-ahead can improve large scans but may also perform unnecessary reads when predictions are inaccurate. Monitor workload behavior before changing related settings.'
            ),
            jsonb_build_object(
                'type','text',
                'title','15. Buffer pool resizing and warm-up',
                'body','Supported MySQL versions allow online buffer pool resizing within documented constraints. Resizing can affect memory usage and workload behavior, so monitor the operation. Buffer pool dump and load features can help preserve useful page-loading information across restarts. A cold buffer pool after restart may temporarily increase physical reads until the working set is cached again.'
            ),
            jsonb_build_object(
                'type','code',
                'title','16. Inspect buffer pool dump and load settings',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_buffer_pool_dump%''; SHOW VARIABLES LIKE ''innodb_buffer_pool_load%'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','17. Production I/O troubleshooting',
                'body','When investigating storage latency, compare physical read and write activity, dirty-page counts, buffer pool size, checkpoint pressure, query patterns and operating-system storage metrics. Identify whether the bottleneck is random reads, sequential scans, write saturation or inefficient SQL. Do not increase I/O capacity blindly. Validate changes using before-and-after workload measurements and monitor latency as well as throughput.'
            ),
            jsonb_build_object(
                'type','exercise',
                'title','18. Practical DBA exercise',
                'body','On a non-production MySQL instance, record buffer pool size, page size, read counters, dirty-page count and I/O capacity settings. Run a representative read workload and compare counter deltas. Perform a controlled write workload and observe dirty pages and flushed-page counters. Explain the difference between logical reads and physical reads, why dirty pages need flushing, and how storage capability should influence I/O capacity configuration.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Partitioning, Partition Pruning and Partition Maintenance'::text AS title,
        'mysql-partitioning-pruning-maintenance'::text AS slug,
        'Learn MySQL table partitioning, partition strategies, pruning, operational limitations and production maintenance.'::text AS summary,
        'advanced'::text AS difficulty,
        75::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type','text',
                'title','1. Introduction to MySQL partitioning',
                'body','Partitioning divides one logical table into multiple physical partitions managed by MySQL. Applications continue querying the table using its logical name. Partitioning can help manage large datasets, improve some query patterns and simplify lifecycle operations such as removing expired data. It is not a replacement for suitable indexes or good query design.'
            ),
            jsonb_build_object(
                'type','text',
                'title','2. Partitioning architecture',
                'body','A partitioned table has a partitioning expression and a set of partitions. Each row is assigned to a partition according to the partitioning rule. In MySQL, partitioning is handled by the server layer and supported storage engine. Partition definitions are part of the table metadata and should be maintained as part of the database schema.'
            ),
            jsonb_build_object(
                'type','text',
                'title','3. RANGE partitioning',
                'body','RANGE partitioning assigns rows to partitions based on ranges of values. It is frequently used for date-based lifecycle management, such as separating historical data by month or year. A MAXVALUE partition can act as a final catch-all range where supported by the chosen definition. DBAs must plan future partitions to avoid unexpected insert failures.'
            ),
            jsonb_build_object(
                'type','code',
                'title','4. Example RANGE partitioning',
                'language','sql',
                'code','CREATE TABLE sales_range (sale_id BIGINT NOT NULL, sale_date DATE NOT NULL, amount DECIMAL(12,2), PRIMARY KEY (sale_id, sale_date)) PARTITION BY RANGE (YEAR(sale_date)) (PARTITION p_before_2025 VALUES LESS THAN (2025), PARTITION p_2025 VALUES LESS THAN (2026), PARTITION p_2026 VALUES LESS THAN (2027), PARTITION p_future VALUES LESS THAN MAXVALUE);'
            ),
            jsonb_build_object(
                'type','text',
                'title','5. LIST partitioning',
                'body','LIST partitioning assigns rows to partitions according to discrete values. It can be useful for controlled categories such as region identifiers or business units. The partitioning expression and values must be designed carefully. A new category that does not match an existing partition may cause an insert failure unless a suitable default or catch-all strategy is available for the selected partitioning method.'
            ),
            jsonb_build_object(
                'type','code',
                'title','6. Example LIST partitioning',
                'language','sql',
                'code','CREATE TABLE customer_region (customer_id BIGINT NOT NULL, region_id INT NOT NULL, customer_name VARCHAR(150), PRIMARY KEY (customer_id, region_id)) PARTITION BY LIST (region_id) (PARTITION p_north VALUES IN (1,2), PARTITION p_south VALUES IN (3,4), PARTITION p_west VALUES IN (5,6));'
            ),
            jsonb_build_object(
                'type','text',
                'title','7. HASH and KEY partitioning',
                'body','HASH partitioning distributes rows using a hash expression, while KEY partitioning uses a MySQL-managed hashing mechanism based on selected columns. These methods can distribute data across partitions without manually defining business ranges. They are not automatically faster than an unpartitioned table. Their value depends on access patterns, partition count and maintenance requirements.'
            ),
            jsonb_build_object(
                'type','code',
                'title','8. Example HASH partitioning',
                'language','sql',
                'code','CREATE TABLE transaction_hash (transaction_id BIGINT NOT NULL, customer_id BIGINT NOT NULL, amount DECIMAL(12,2), PRIMARY KEY (transaction_id, customer_id)) PARTITION BY HASH (customer_id) PARTITIONS 8;'
            ),
            jsonb_build_object(
                'type','text',
                'title','9. Partition key and unique-key restrictions',
                'body','MySQL partitioning has important key restrictions. Every unique key, including the primary key, must include all columns used in the partitioning expression. This requirement can influence schema design and application-generated identifiers. Review the exact MySQL version documentation before implementing partitioning in an existing production schema.'
            ),
            jsonb_build_object(
                'type','text',
                'title','10. Partition pruning',
                'body','Partition pruning allows the optimizer to eliminate partitions that cannot contain rows matching a query. For example, a date-range predicate may allow MySQL to scan only the relevant date partitions. Pruning reduces unnecessary partition access, but it depends on the partition expression and query predicates. Expressions or implicit conversions that prevent effective matching can reduce pruning opportunities.'
            ),
            jsonb_build_object(
                'type','code',
                'title','11. Examine partition pruning',
                'language','sql',
                'code','EXPLAIN SELECT sale_id, sale_date, amount FROM sales_range WHERE sale_date >= ''2025-01-01'' AND sale_date < ''2026-01-01'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','12. Inspect partition metadata',
                'body','INFORMATION_SCHEMA.PARTITIONS exposes partition metadata such as partition names, partition methods, partition expressions, estimated rows and data or index length information. These values help DBAs inspect partition layout and estimate storage distribution. Some statistics are estimates, so compare them with workload measurements and other operational evidence.'
            ),
            jsonb_build_object(
                'type','code',
                'title','13. Query partition metadata',
                'language','sql',
                'code','SELECT TABLE_SCHEMA, TABLE_NAME, PARTITION_NAME, PARTITION_METHOD, PARTITION_EXPRESSION, TABLE_ROWS, DATA_LENGTH, INDEX_LENGTH FROM INFORMATION_SCHEMA.PARTITIONS WHERE TABLE_SCHEMA = DATABASE() AND PARTITION_NAME IS NOT NULL ORDER BY TABLE_NAME, PARTITION_ORDINAL_POSITION;'
            ),
            jsonb_build_object(
                'type','text',
                'title','14. Partition maintenance operations',
                'body','Partition maintenance includes adding future partitions, reorganizing ranges, exchanging partitions with compatible tables, truncating selected partitions and dropping expired partitions. Operations must be planned around data retention, foreign-key restrictions, locking behavior and metadata changes. Always validate the target partition and backup or recovery strategy before destructive maintenance.'
            ),
            jsonb_build_object(
                'type','code',
                'title','15. Add a future RANGE partition',
                'language','sql',
                'code','ALTER TABLE sales_range ADD PARTITION (PARTITION p_2027 VALUES LESS THAN (2028));'
            ),
            jsonb_build_object(
                'type','text',
                'title','16. Partition lifecycle and data retention',
                'body','For large historical tables, partitioning can simplify retention when data is organized by time. Dropping an expired partition can be faster than deleting millions of individual rows, but it permanently removes the partition data. Validate the retention boundary, archive requirements, application dependencies and recovery options before executing the operation.'
            ),
            jsonb_build_object(
                'type','text',
                'title','17. Production troubleshooting and design mistakes',
                'body','Common partitioning problems include missing future partitions, poor partition-key selection, queries that do not benefit from pruning, uneven partition distribution and excessive partition counts. Partitioning may also introduce operational complexity and does not guarantee improved performance. Compare execution plans and representative workload measurements before and after implementation.'
            ),
            jsonb_build_object(
                'type','exercise',
                'title','18. Practical DBA exercise',
                'body','Create the sales_range example in a non-production MySQL environment. Insert test records across different years. Run EXPLAIN for a query restricted to one year and inspect the selected partitions. Query INFORMATION_SCHEMA.PARTITIONS and review partition sizes. Add a future partition, then document a safe monthly maintenance and retention procedure. Do not drop production partitions without verified retention and recovery approval.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL InnoDB Compression, Page Compression and Storage Optimization'::text AS title,
        'mysql-innodb-compression-page-compression-storage-optimization'::text AS slug,
        'Understand InnoDB table compression, page compression, storage trade-offs and production storage optimization.'::text AS summary,
        'advanced'::text AS difficulty,
        75::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type','text',
                'title','1. Introduction to MySQL storage compression',
                'body','Database compression reduces the amount of physical storage required for data. In MySQL, InnoDB supports table and page compression mechanisms. Compression can reduce storage consumption and sometimes I/O volume, but it introduces CPU overhead and may affect write behavior. DBAs must measure the benefits using representative workloads rather than enabling compression without testing.'
            ),
            jsonb_build_object(
                'type','text',
                'title','2. InnoDB table compression',
                'body','InnoDB table compression uses compressed page representations for eligible tables. It is commonly configured through ROW_FORMAT=COMPRESSED and KEY_BLOCK_SIZE when supported by the MySQL version and storage configuration. The compressed page size is smaller than the normal logical page size. Compression effectiveness depends on the data characteristics.'
            ),
            jsonb_build_object(
                'type','code',
                'title','3. Create a compressed table',
                'language','sql',
                'code','CREATE TABLE compressed_demo (id BIGINT NOT NULL, description VARCHAR(500), created_at DATETIME NOT NULL, PRIMARY KEY (id)) ENGINE=InnoDB ROW_FORMAT=COMPRESSED KEY_BLOCK_SIZE=8;'
            ),
            jsonb_build_object(
                'type','text',
                'title','4. Compression and page size',
                'body','The InnoDB logical page size is selected through innodb_page_size during instance initialization. Compression settings must be compatible with the configured page size and supported compression block sizes. A smaller compressed representation can reduce disk consumption, but the database must still manage the logical page contents and associated compression operations.'
            ),
            jsonb_build_object(
                'type','text',
                'title','5. Compression dictionaries and data characteristics',
                'body','Compression works by identifying repeated patterns in data. Text columns with repeated values may compress effectively, while already compressed or high-entropy data may offer little benefit. Large JSON, binary and image-like payloads can have very different compression characteristics. Test representative data distributions before selecting a compression strategy.'
            ),
            jsonb_build_object(
                'type','text',
                'title','6. Page compression',
                'body','InnoDB page compression attempts to reduce the physical storage footprint of pages using filesystem capabilities such as hole punching where supported. It is distinct from traditional compressed row format. Filesystem, operating system and storage-device support are important. If the environment does not support the required behavior, expected storage savings may not be achieved.'
            ),
            jsonb_build_object(
                'type','code',
                'title','7. Example page compression configuration',
                'language','sql',
                'code','CREATE TABLE page_compression_demo (id BIGINT NOT NULL, payload TEXT, PRIMARY KEY (id)) ENGINE=InnoDB COMPRESSION=''zlib'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','8. Compression algorithms and compatibility',
                'body','Available compression algorithms and their behavior depend on the MySQL version, build and storage environment. The COMPRESSION table option must be checked against the documentation for the target release. Do not assume that an algorithm supported by one server version is available or behaves identically in another environment.'
            ),
            jsonb_build_object(
                'type','text',
                'title','9. Compression and CPU overhead',
                'body','Compressed pages require CPU work for compression and decompression. A storage-bound workload may benefit from reduced physical I/O, while a CPU-bound workload may become slower. Monitor CPU utilization, query latency, throughput and storage activity together. Compression should be evaluated using both read-heavy and write-heavy workload tests.'
            ),
            jsonb_build_object(
                'type','text',
                'title','10. Compression and write amplification',
                'body','Updates to compressed data can require page recompression and additional internal work. Depending on data changes and page layout, compression may be less effective for frequently modified tables. A workload with frequent updates to large records can behave differently from a mostly read-only historical dataset.'
            ),
            jsonb_build_object(
                'type','code',
                'title','11. Inspect table row format and storage size',
                'language','sql',
                'code','SELECT TABLE_SCHEMA, TABLE_NAME, ENGINE, ROW_FORMAT, DATA_LENGTH, INDEX_LENGTH, DATA_FREE FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = DATABASE() ORDER BY DATA_LENGTH DESC;'
            ),
            jsonb_build_object(
                'type','text',
                'title','12. Measuring compression effectiveness',
                'body','Compare the logical data volume with the physical tablespace allocation before and after compression. Record table size, index size, filesystem usage, CPU consumption, read latency and write throughput. Use the same dataset and workload profile for meaningful comparisons. INFORMATION_SCHEMA size values may be estimates and should be interpreted alongside filesystem and engine-level measurements.'
            ),
            jsonb_build_object(
                'type','text',
                'title','13. Index compression considerations',
                'body','InnoDB secondary indexes consume storage independently of the clustered index. Compression behavior can affect index pages as well as table data pages, depending on the chosen method. Reducing unnecessary indexes may provide storage savings without introducing compression overhead. Review index usage, query plans and write costs before changing index design.'
            ),
            jsonb_build_object(
                'type','text',
                'title','14. Tablespace and filesystem considerations',
                'body','Compression benefits depend on how the tablespace is stored by the filesystem and storage layer. Page compression may rely on sparse-file or hole-punching support. Filesystem reporting tools can show allocated blocks differently from apparent file size. Monitor both logical file size and actual allocated storage when evaluating savings.'
            ),
            jsonb_build_object(
                'type','text',
                'title','15. Changing compression on existing tables',
                'body','Changing a table storage format may require an ALTER TABLE operation that rebuilds or reorganizes the table. Such operations can consume temporary disk space, generate substantial I/O and affect availability depending on the operation and MySQL version. Test the exact DDL on a production-like environment and plan capacity before execution.'
            ),
            jsonb_build_object(
                'type','code',
                'title','16. Inspect table creation definitions',
                'language','sql',
                'code','SHOW CREATE TABLE compressed_demo; SHOW CREATE TABLE page_compression_demo;'
            ),
            jsonb_build_object(
                'type','text',
                'title','17. Production storage optimization strategy',
                'body','A practical storage optimization review should identify the largest tables and indexes, unused indexes, retention opportunities, redundant data, compression candidates and oversized data types. Review backup size, restore duration, replication impact and CPU capacity. Preserve a rollback strategy and compare measured outcomes after each controlled change.'
            ),
            jsonb_build_object(
                'type','exercise',
                'title','18. Practical DBA exercise',
                'body','In a non-production environment, create an ordinary InnoDB table and a compression-enabled test table with representative data. Compare DATA_LENGTH and INDEX_LENGTH, inspect the table definitions and measure CPU and query latency during read and write tests. Document the filesystem requirements for page compression. Explain why storage savings alone are not sufficient to approve compression for a production workload.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Data Dictionary, INFORMATION_SCHEMA and Performance Schema Storage Metadata'::text AS title,
        'mysql-data-dictionary-information-schema-performance-schema-storage-metadata'::text AS slug,
        'Master MySQL metadata architecture, dictionary views, storage metadata and production DBA investigation techniques.'::text AS summary,
        'advanced'::text AS difficulty,
        75::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type','text',
                'title','1. Introduction to MySQL metadata architecture',
                'body','MySQL maintains metadata describing databases, tables, columns, indexes, partitions, privileges and storage objects. DBAs use this information to understand schema structure, investigate storage consumption and validate database changes. Modern MySQL versions use a transactional data dictionary integrated with InnoDB rather than relying on the older collection of file-based metadata structures.'
            ),
            jsonb_build_object(
                'type','text',
                'title','2. Transactional data dictionary',
                'body','MySQL 8.0 introduced a transactional data dictionary that stores metadata in InnoDB-backed internal tables. This provides improved consistency and crash safety for metadata operations. Internal dictionary tables are implementation details and should not be modified directly. DBAs should use supported SQL statements and metadata interfaces.'
            ),
            jsonb_build_object(
                'type','text',
                'title','3. Metadata interfaces',
                'body','MySQL exposes metadata through INFORMATION_SCHEMA, SHOW statements, data dictionary-backed views and Performance Schema. These interfaces serve different purposes. INFORMATION_SCHEMA describes database objects, SHOW statements provide convenient administrative output, and Performance Schema provides runtime instrumentation and operational measurements.'
            ),
            jsonb_build_object(
                'type','code',
                'title','4. List databases and tables',
                'language','sql',
                'code','SHOW DATABASES; SHOW TABLES FROM your_database;'
            ),
            jsonb_build_object(
                'type','text',
                'title','5. INFORMATION_SCHEMA architecture',
                'body','INFORMATION_SCHEMA provides standardized metadata views describing database objects. Important views include TABLES, COLUMNS, STATISTICS, SCHEMATA, TABLE_CONSTRAINTS and PARTITIONS. These views help DBAs automate schema inventory, identify object definitions and inspect table or index metadata without querying internal dictionary tables directly.'
            ),
            jsonb_build_object(
                'type','code',
                'title','6. Inspect table metadata',
                'language','sql',
                'code','SELECT TABLE_SCHEMA, TABLE_NAME, ENGINE, ROW_FORMAT, TABLE_ROWS, DATA_LENGTH, INDEX_LENGTH FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = ''your_database'' ORDER BY DATA_LENGTH DESC;'
            ),
            jsonb_build_object(
                'type','text',
                'title','7. Inspect column definitions',
                'body','INFORMATION_SCHEMA.COLUMNS provides column names, data types, nullability, default values, ordinal positions and other metadata. This is useful for schema comparisons, data-quality investigations and deployment validation. Be careful when comparing types because character sets, collations, precision and scale can influence compatibility.'
            ),
            jsonb_build_object(
                'type','code',
                'title','8. Query column metadata',
                'language','sql',
                'code','SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = ''your_database'' ORDER BY TABLE_NAME, ORDINAL_POSITION;'
            ),
            jsonb_build_object(
                'type','text',
                'title','9. Index metadata and statistics',
                'body','INFORMATION_SCHEMA.STATISTICS describes index names, indexed columns, sequence positions, uniqueness and cardinality estimates. DBAs can use it to identify indexes and inspect composite-index column order. Cardinality is an estimate rather than a guaranteed exact count. Combine metadata inspection with execution plans and actual workload measurements.'
            ),
            jsonb_build_object(
                'type','code',
                'title','10. Query index metadata',
                'language','sql',
                'code','SELECT TABLE_NAME, INDEX_NAME, NON_UNIQUE, SEQ_IN_INDEX, COLUMN_NAME, CARDINALITY, INDEX_TYPE FROM INFORMATION_SCHEMA.STATISTICS WHERE TABLE_SCHEMA = ''your_database'' ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;'
            ),
            jsonb_build_object(
                'type','text',
                'title','11. Performance Schema overview',
                'body','Performance Schema provides instrumentation for MySQL server execution. It captures information about waits, statements, stages, transactions, memory and other runtime activities. It is particularly useful for production troubleshooting because it helps identify where database time is being spent. Instrumentation availability and collection settings depend on the server configuration and version.'
            ),
            jsonb_build_object(
                'type','code',
                'title','12. Inspect Performance Schema instruments',
                'language','sql',
                'code','SELECT NAME, ENABLED, TIMED FROM performance_schema.setup_instruments WHERE NAME LIKE ''wait/io/file/%'' LIMIT 50;'
            ),
            jsonb_build_object(
                'type','text',
                'title','13. File I/O instrumentation',
                'body','Performance Schema file I/O summaries expose read, write and miscellaneous operation counts and timing information for instrumented files. These measurements can help identify database files generating significant I/O activity. They should be interpreted over an appropriate observation period because cumulative counters can reflect historical activity.'
            ),
            jsonb_build_object(
                'type','code',
                'title','14. Inspect file I/O summaries',
                'language','sql',
                'code','SELECT FILE_NAME, COUNT_READ, COUNT_WRITE, SUM_NUMBER_OF_BYTES_READ, SUM_NUMBER_OF_BYTES_WRITE FROM performance_schema.file_summary_by_instance ORDER BY SUM_NUMBER_OF_BYTES_READ + SUM_NUMBER_OF_BYTES_WRITE DESC LIMIT 20;'
            ),
            jsonb_build_object(
                'type','text',
                'title','15. Metadata locks and DDL troubleshooting',
                'body','Metadata locks protect database object definitions while statements use those objects. Long-running transactions can retain metadata locks and block DDL operations such as ALTER TABLE. Performance Schema metadata_locks helps investigate granted and pending metadata locks. DBAs should correlate lock information with active sessions and transaction age before terminating a session.'
            ),
            jsonb_build_object(
                'type','code',
                'title','16. Inspect metadata locks',
                'language','sql',
                'code','SELECT OBJECT_TYPE, OBJECT_SCHEMA, OBJECT_NAME, LOCK_TYPE, LOCK_DURATION, LOCK_STATUS FROM performance_schema.metadata_locks WHERE LOCK_STATUS = ''PENDING'' OR LOCK_STATUS = ''GRANTED'' LIMIT 100;'
            ),
            jsonb_build_object(
                'type','text',
                'title','17. Metadata-driven DBA automation',
                'body','DBAs can build safe inventory and validation scripts using INFORMATION_SCHEMA and Performance Schema. Typical tasks include finding oversized tables, detecting missing indexes, validating schema deployments, reviewing partition layouts and investigating file I/O. Use least-privilege accounts, bounded result sets and version-aware queries. Avoid direct modification of internal dictionary tables.'
            ),
            jsonb_build_object(
                'type','exercise',
                'title','18. Practical DBA exercise',
                'body','On a non-production MySQL instance, query INFORMATION_SCHEMA.TABLES, COLUMNS, STATISTICS and PARTITIONS. Identify the largest tables and inspect their index definitions. Query Performance Schema file_summary_by_instance and metadata_locks. Explain the difference between object metadata and runtime instrumentation. Document a safe metadata-based inventory query suitable for recurring DBA operations.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Tablespace Management, Datafile Relocation and Storage Expansion'::text AS title,
        'mysql-tablespace-management-datafile-relocation-storage-expansion'::text AS slug,
        'Learn how to manage InnoDB tablespaces, inspect datafiles, plan storage expansion and safely troubleshoot tablespace capacity.'::text AS summary,
        'advanced'::text AS difficulty,
        80::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'type','text',
                'title','1. Tablespace management overview',
                'body','Tablespaces are logical storage containers used by InnoDB to organize persistent database objects. Effective tablespace management helps DBAs control capacity, understand datafile growth, plan storage expansion and investigate disk consumption. The main storage types include system, file-per-table, general, undo and temporary tablespaces.'
            ),
            jsonb_build_object(
                'type','text',
                'title','2. System tablespace architecture',
                'body','The InnoDB system tablespace commonly stores internal structures and may contain user data depending on configuration and history. It is often represented by ibdata files. The system tablespace can contain multiple datafiles, and its growth behavior depends on innodb_data_file_path and the configured autoextend behavior.'
            ),
            jsonb_build_object(
                'type','code',
                'title','3. Inspect system tablespace settings',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''innodb_data_file_path''; SHOW VARIABLES LIKE ''innodb_data_home_dir'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','4. File-per-table tablespaces',
                'body','With innodb_file_per_table enabled, newly created InnoDB tables normally receive individual tablespace files with an .ibd extension. This makes table-level storage management more flexible. Dropping or rebuilding a table can affect its individual tablespace file, but deleting rows does not necessarily reduce the file size immediately.'
            ),
            jsonb_build_object(
                'type','text',
                'title','5. General tablespaces',
                'body','General tablespaces allow multiple InnoDB tables to share a named tablespace. They can support deliberate storage grouping and placement. Before moving or dropping a general tablespace, identify every table that uses it. Shared storage means that removing one table does not necessarily make the underlying tablespace file eligible for removal.'
            ),
            jsonb_build_object(
                'type','code',
                'title','6. Inspect InnoDB tablespace metadata',
                'language','sql',
                'code','SELECT SPACE, NAME, SPACE_TYPE, FILE_SIZE, ALLOCATED_SIZE FROM INFORMATION_SCHEMA.INNODB_TABLESPACES ORDER BY NAME;'
            ),
            jsonb_build_object(
                'type','text',
                'title','7. Tablespace datafile allocation',
                'body','Tablespace files contain allocated storage for InnoDB pages and internal structures. The apparent filesystem file size and the amount of useful table data are not always equal. Free pages within a tablespace may be reused by InnoDB without the file shrinking. DBAs should distinguish logical data volume, allocated tablespace space and filesystem consumption.'
            ),
            jsonb_build_object(
                'type','text',
                'title','8. Autoextend datafiles',
                'body','The innodb_data_file_path setting defines system tablespace datafiles and may include autoextend behavior. Autoextension allows a datafile to grow when more space is needed. The filesystem must have sufficient free capacity. DBAs should monitor growth and ensure that database storage cannot unexpectedly exhaust the underlying volume.'
            ),
            jsonb_build_object(
                'type','code',
                'title','9. Inspect storage-related configuration',
                'language','sql',
                'code','SHOW VARIABLES LIKE ''datadir''; SHOW VARIABLES LIKE ''innodb_data_file_path''; SHOW VARIABLES LIKE ''innodb_file_per_table'';'
            ),
            jsonb_build_object(
                'type','text',
                'title','10. Tablespace storage expansion planning',
                'body','Storage expansion planning should begin with current filesystem capacity, tablespace allocation, historical growth rate, workload forecasts and operational headroom. Include temporary space required by table rebuilds, index creation, backups and maintenance. Expansion should be planned before the filesystem reaches a critical threshold.'
            ),
            jsonb_build_object(
                'type','text',
                'title','11. Moving file-per-table tablespaces',
                'body','A file-per-table tablespace can be relocated using supported MySQL procedures, such as an appropriate transportable tablespace workflow or a controlled table rebuild strategy. The exact procedure depends on version, encryption, foreign keys, partitioning and table characteristics. Never move or rename active InnoDB files manually while the server is using them.'
            ),
            jsonb_build_object(
                'type','text',
                'title','12. Transportable tablespaces',
                'body','Transportable tablespaces allow supported InnoDB tablespaces to be exported and imported between compatible MySQL environments. A typical workflow involves preparing the table, exporting metadata and tablespace files, transferring files, preparing the destination table and importing the tablespace. Compatibility requirements and restrictions must be checked carefully before using this method.'
            ),
            jsonb_build_object(
                'type','code',
                'title','13. Example transportable tablespace preparation',
                'language','sql',
                'code','FLUSH TABLES your_database.your_table FOR EXPORT;'
            ),
            jsonb_build_object(
                'type','text',
                'title','14. Tablespace relocation safety',
                'body','A relocation procedure must account for active transactions, file permissions, encryption keys, file ownership, metadata compatibility and recovery planning. The export lock must be handled according to the documented procedure. Validate the destination tablespace before allowing application traffic. Keep a verified backup and a tested rollback procedure.'
            ),
            jsonb_build_object(
                'type','text',
                'title','15. Monitoring tablespace growth',
                'body','Monitor tablespace file size, allocated size, table and index size estimates, filesystem utilization and growth rate. INFORMATION_SCHEMA.INNODB_TABLESPACES provides useful metadata for InnoDB tablespaces. Compare these values with operating-system metrics because database metadata alone may not explain all filesystem consumption.'
            ),
            jsonb_build_object(
                'type','code',
                'title','16. Identify large tables and indexes',
                'language','sql',
                'code','SELECT TABLE_SCHEMA, TABLE_NAME, DATA_LENGTH, INDEX_LENGTH, DATA_FREE, DATA_LENGTH + INDEX_LENGTH AS total_bytes FROM INFORMATION_SCHEMA.TABLES WHERE ENGINE = ''InnoDB'' ORDER BY total_bytes DESC LIMIT 30;'
            ),
            jsonb_build_object(
                'type','text',
                'title','17. Production troubleshooting and capacity incidents',
                'body','When a tablespace cannot grow, investigate filesystem free space, quotas, permissions, datafile limits, storage latency and recent workload growth. When disk usage remains high after deleting data, determine whether free pages are reusable internally or whether a supported rebuild or tablespace operation is appropriate. Do not delete ibdata, .ibd, undo or redo files manually. Preserve recovery options throughout the investigation.'
            ),
            jsonb_build_object(
                'type','exercise',
                'title','18. Practical DBA exercise',
                'body','On a non-production MySQL instance, inspect datadir, innodb_data_file_path and innodb_file_per_table. Query INFORMATION_SCHEMA.INNODB_TABLESPACES and INFORMATION_SCHEMA.TABLES. Identify the largest tablespaces and compare file size with allocated size. Prepare a storage expansion plan with capacity headroom, maintenance requirements, backup validation and rollback steps. Document a safe relocation approach for an individual file-per-table object.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL InnoDB Data Integrity, CHECKSUM, Page Corruption and Validation'::text AS title,
        'mysql-innodb-data-integrity-checksum-page-corruption-validation'::text AS slug,
        'Understand how MySQL DBAs validate storage integrity, investigate suspected page corruption, use checksums and diagnostic tools, and build safe production recovery procedures.'::text AS summary,
        85 AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'text',
                'title', '1. Understanding MySQL data integrity',
                'body', 'Data integrity means that database information remains accurate, consistent, readable and recoverable throughout its lifecycle. In MySQL, integrity depends on several layers: SQL constraints, InnoDB transaction processing, redo and undo logging, storage checksums, filesystem reliability, operating-system behavior and underlying hardware. A DBA must distinguish logical inconsistency from physical corruption. A query returning an unexpected value may indicate an application defect, incorrect transaction logic or a missing constraint rather than damaged storage pages. Physical corruption is a different class of problem and requires careful investigation before attempting repair.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '2. Logical integrity versus physical integrity',
                'body', 'Logical integrity concerns whether stored information follows business and relational rules. Examples include invalid foreign-key relationships, duplicate business identifiers and incorrect application updates. Physical integrity concerns whether database pages and files can be read and interpreted correctly. InnoDB protects physical structures through mechanisms such as page checksums, redo logging and crash recovery. These protections reduce risk but do not guarantee that every storage, memory, filesystem or hardware failure is automatically recoverable. DBAs should identify which integrity layer is affected before selecting diagnostic or recovery actions.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '3. InnoDB page checksums',
                'body', 'InnoDB stores checksum information in database pages to help detect certain forms of page corruption. When pages are read, InnoDB can validate checksum information and report failures. The innodb_checksum_algorithm variable controls the checksum algorithm behavior, depending on the MySQL version and supported options. A checksum mismatch is evidence that page contents do not match the expected checksum. It does not independently identify the root cause. Possible causes include storage faults, memory problems, interrupted writes, filesystem issues or damaged database files.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '4. Inspect checksum configuration',
                'language', 'sql',
                'code', 'SHOW VARIABLES LIKE ''innodb_checksum_algorithm'';\nSHOW VARIABLES LIKE ''innodb_page_size'';\nSHOW VARIABLES LIKE ''innodb_file_per_table'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '5. Understanding checksum algorithms',
                'body', 'MySQL versions may support checksum modes such as crc32, strict_crc32, innodb, strict_innodb and none, depending on release and configuration. The exact available values must be checked on the running server. Strict modes can enforce stricter checksum expectations and may affect compatibility when opening older tablespaces. A DBA should never change checksum settings casually on a production instance. Validate the current version, existing tablespace formats, upgrade requirements and recovery compatibility before making configuration changes.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '6. Recognizing symptoms of page corruption',
                'body', 'Potential corruption symptoms include InnoDB checksum mismatch messages, page read failures, assertion failures, tablespace errors, unexpected server crashes and queries failing when accessing particular records. Error messages may include a tablespace identifier, page number or file reference. Repeated errors involving the same page or tablespace deserve immediate investigation. However, a single failed query does not prove physical corruption. Review the complete error log, identify the affected object and correlate the event with operating-system, storage and application logs.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '7. Inspect the MySQL error log',
                'language', 'sql',
                'code', 'SHOW VARIABLES LIKE ''log_error'';\nSHOW VARIABLES LIKE ''log_error_verbosity'';\nSHOW ENGINE INNODB STATUS;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '8. Interpreting InnoDB diagnostic output',
                'body', 'SHOW ENGINE INNODB STATUS provides diagnostic information about transactions, locks, deadlocks, I/O activity and other InnoDB internal state. It is useful during investigation but is not a complete physical integrity scanner. Review the latest detected deadlock, transaction activity, pending I/O and error-related information. For page corruption, correlate the output with the MySQL error log and the operating-system logs. Access to some diagnostic information may require additional privileges such as PROCESS.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '9. Using CHECK TABLE appropriately',
                'body', 'CHECK TABLE can inspect supported table structures and report certain problems. Its behavior and effectiveness depend on the storage engine and MySQL version. It is not a universal replacement for InnoDB page-level validation, and it does not guarantee that every form of corruption will be detected. Run checks with awareness of production workload, table size and operational impact. For large critical tables, plan the operation during an approved maintenance window and ensure that a verified backup exists.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '10. Basic table integrity inspection',
                'language', 'sql',
                'code', 'CHECK TABLE your_database.your_table;\n\nSHOW TABLE STATUS FROM your_database LIKE ''your_table'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '11. Understanding mysqlcheck',
                'body', 'mysqlcheck is a command-line utility that provides table checking and maintenance operations. It connects to MySQL and executes supported operations against selected databases and tables. It can be useful for scheduled integrity checks, but its behavior is storage-engine and version dependent. It should not be treated as a guaranteed InnoDB corruption repair utility. Before using it, understand the selected options, affected objects, locking implications and whether the operation is suitable for a live production environment.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '12. mysqlcheck examples',
                'language', 'bash',
                'code', 'mysqlcheck -u admin -p --check your_database\n\nmysqlcheck -u admin -p --check your_database your_table\n\nmysqlcheck -u admin -p --all-databases --check'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '13. Identifying affected tables and tablespaces',
                'body', 'When an error identifies a tablespace ID or page number, the DBA should correlate the information with InnoDB metadata and the relevant data files. INFORMATION_SCHEMA.INNODB_TABLES and INFORMATION_SCHEMA.INNODB_TABLESPACES provide useful metadata in supported MySQL versions. The relationship between logical table names, tablespace identifiers and physical files depends on the storage configuration. General tablespaces, file-per-table tablespaces and system tablespaces have different layouts. Avoid assuming that a table name maps directly to a particular file without validating the metadata.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '14. Inspect InnoDB tablespace metadata',
                'language', 'sql',
                'code', 'SELECT\n    NAME,\n    SPACE,\n    SPACE_TYPE\nFROM INFORMATION_SCHEMA.INNODB_TABLES\nORDER BY NAME;\n\nSELECT\n    SPACE,\n    NAME,\n    SPACE_TYPE,\n    FILE_SIZE,\n    ALLOCATED_SIZE\nFROM INFORMATION_SCHEMA.INNODB_TABLESPACES\nORDER BY SPACE;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '15. Understanding innodb_force_recovery',
                'body', 'innodb_force_recovery is an emergency diagnostic and data-extraction setting used when InnoDB cannot start normally. It has levels from 1 through 6, with progressively more restrictive recovery behavior. Higher levels disable additional InnoDB operations and can expose data to further risk. It is not a repair mechanism and must not be used as a routine production setting. A DBA should first preserve the original data files and backup evidence, then follow a controlled recovery plan. Use the lowest level necessary and prioritize extracting recoverable data into a separate clean instance.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '16. Safe recovery and restoration strategy',
                'body', 'When physical corruption is suspected, first protect the evidence and avoid unnecessary restarts or file modifications. Record the exact error messages, affected objects, MySQL version, recent changes and storage events. Confirm the latest usable backup and binary log availability. Where possible, restore into an isolated instance and validate the restored data before replacing production. If the instance cannot start, a specialist recovery procedure may be necessary. Never delete or manually edit InnoDB data files as an improvised repair. Preserve the original copy until recovery has been validated.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '17. Production integrity investigation checklist',
                'language', 'text',
                'code', '1. Capture the complete MySQL error log.\n2. Record the first occurrence and affected tablespace or page.\n3. Check filesystem, disk and operating-system health.\n4. Review recent database and infrastructure changes.\n5. Confirm backup and binary log availability.\n6. Preserve a copy of affected database files where appropriate.\n7. Validate recovery in an isolated environment.\n8. Compare restored data with business expectations.\n9. Document root cause and corrective actions.\n10. Monitor the production instance after recovery.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Practical DBA scenario: checksum mismatch',
                'body', 'Scenario: A production MySQL server reports an InnoDB checksum mismatch involving a specific tablespace page. Some queries against the affected table fail, while unrelated tables remain accessible. Your task is to build an investigation and recovery plan. Identify the first diagnostic evidence you would collect, explain how you would map the affected tablespace to its logical table, describe how you would validate backup availability, and outline how you would test restoration in an isolated environment. Explain why immediately deleting the affected tablespace or repeatedly restarting MySQL would be unsafe. Your final plan must include recovery validation, application verification and preventive monitoring.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL Storage Capacity Troubleshooting, Space Reclamation and Fragmentation'::text AS title,
        'mysql-storage-capacity-troubleshooting-space-reclamation-fragmentation'::text AS slug,
        'Learn how MySQL DBAs diagnose storage growth, investigate fragmentation, reclaim space safely, manage filesystem capacity and prevent production storage exhaustion.'::text AS summary,
        85 AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'text',
                'title', '1. MySQL storage capacity management',
                'body', 'Storage capacity management is a continuous DBA responsibility. MySQL databases consume space through table data, indexes, undo tablespaces, redo logs, binary logs, temporary files, general tablespaces and system metadata. Storage growth can be caused by normal business activity, unexpected data loads, application defects, inefficient queries or retention policies that are not being enforced. A DBA should monitor both logical database allocation and physical filesystem utilization. A database reporting available tablespace space does not necessarily mean the underlying filesystem has sufficient free capacity.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '2. Logical allocation versus physical disk usage',
                'body', 'Logical allocation describes space assigned to database structures. Physical disk usage describes the actual storage consumed by files on the operating system or storage platform. InnoDB may retain allocated pages even after rows are deleted. Consequently, deleting records does not always reduce the size of the database files. File-per-table tablespaces may return space to the filesystem after an appropriate rebuild, while shared tablespaces generally retain allocated space for reuse. Understand the tablespace architecture before estimating reclaimable capacity.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '3. Inspect database and table sizes',
                'language', 'sql',
                'code', 'SELECT\n    table_schema,\n    ROUND(SUM(data_length) / 1024 / 1024, 2) AS data_mb,\n    ROUND(SUM(index_length) / 1024 / 1024, 2) AS index_mb,\n    ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS total_mb\nFROM information_schema.tables\nWHERE table_schema NOT IN (''information_schema'', ''performance_schema'', ''mysql'', ''sys'')\nGROUP BY table_schema\nORDER BY SUM(data_length + index_length) DESC;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '4. Finding the largest tables',
                'body', 'Large tables should be identified before investigating storage growth. INFORMATION_SCHEMA.TABLES provides approximate data and index allocation statistics. The values may not represent exact live row sizes, and estimates can vary depending on the storage engine and metadata statistics. Sort tables by combined data and index allocation, then compare current sizes with previous monitoring snapshots. Investigate sudden increases in individual tables, especially when application traffic or batch-processing patterns have not changed.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '5. Top 20 largest tables',
                'language', 'sql',
                'code', 'SELECT\n    table_schema,\n    table_name,\n    engine,\n    table_rows,\n    ROUND(data_length / 1024 / 1024, 2) AS data_mb,\n    ROUND(index_length / 1024 / 1024, 2) AS index_mb,\n    ROUND(data_free / 1024 / 1024, 2) AS reported_free_mb\nFROM information_schema.tables\nWHERE table_schema = ''your_database''\nORDER BY data_length + index_length DESC\nLIMIT 20;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '6. Understanding InnoDB fragmentation',
                'body', 'InnoDB fragmentation can occur when records are inserted, updated and deleted over time. Pages may contain unused space, and data can become distributed across pages in ways that are not optimal for particular workloads. The DATA_FREE value in INFORMATION_SCHEMA.TABLES is an estimate of unused space in certain tablespace contexts, not a precise measurement of reclaimable filesystem capacity for every table. For shared tablespaces, the value may represent free space at the tablespace level rather than free space belonging exclusively to one table.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '7. Causes of unexpected storage growth',
                'body', 'Common causes include high-volume inserts, large indexes, oversized BLOB and TEXT values, long-running transactions retaining undo history, excessive binary log retention, temporary table growth, audit data accumulation and application-generated duplicate records. Partitioned tables may also retain large historical partitions when retention jobs fail. Investigate growth by comparing table statistics, binary log inventory, undo activity, filesystem utilization and application workload. Do not assume that the largest table is always the source of the latest disk increase.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '8. Inspect binary log configuration',
                'language', 'sql',
                'code', 'SHOW VARIABLES LIKE ''log_bin'';\nSHOW VARIABLES LIKE ''binlog_expire_logs_seconds'';\nSHOW BINARY LOGS;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '9. Binary log storage management',
                'body', 'Binary logs support replication and point-in-time recovery. Their storage consumption depends on write activity, retention settings and the needs of replicas and backup procedures. Never remove binary logs manually from the filesystem. Use supported MySQL binary log expiration and purge mechanisms after confirming that required replicas and recovery procedures no longer depend on the files. Coordinate retention changes with backup administrators and replication owners. MySQL 8.4 and other releases may use different operational commands, so check the installed version documentation.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '10. Understanding undo tablespace growth',
                'body', 'Undo tablespaces contain undo records required for transaction rollback and consistent reads. Long-running transactions can prevent older undo information from being discarded. This can contribute to storage growth and history-list accumulation. Monitor transaction age and identify sessions that remain open for unusually long periods. Do not delete undo tablespace files manually. Undo truncation and tablespace management depend on configuration, MySQL version and transaction state.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '11. Inspect active InnoDB transactions',
                'language', 'sql',
                'code', 'SELECT\n    trx_id,\n    trx_state,\n    trx_started,\n    trx_mysql_thread_id,\n    trx_query\nFROM information_schema.innodb_trx\nORDER BY trx_started;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '12. Reclaiming space through table rebuilds',
                'body', 'A table rebuild can reorganize InnoDB pages and may return unused space to the filesystem when the table uses a file-per-table tablespace. ALTER TABLE operations can rebuild a table depending on the operation, MySQL version and algorithm. Rebuilds require temporary disk capacity and can consume significant I/O, CPU and replication bandwidth. Some operations may block writes or require metadata locks. Estimate the required space, evaluate online DDL support and test the operation before scheduling it on a critical production table.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '13. Example table rebuild operation',
                'language', 'sql',
                'code', 'ALTER TABLE your_database.your_table ENGINE = InnoDB;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '14. OPTIMIZE TABLE considerations',
                'body', 'OPTIMIZE TABLE may reorganize table storage and reclaim space for supported storage configurations. For InnoDB, the operation commonly involves rebuilding the table. Its impact depends on MySQL version, table size, available disk capacity, DDL algorithm and workload. It is not an automatic solution for every storage issue. Before running it, check free disk space, replica lag, backup status and maintenance requirements. Avoid launching multiple large rebuilds simultaneously on an already constrained production server.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '15. Example table optimization',
                'language', 'sql',
                'code', 'OPTIMIZE TABLE your_database.your_table;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '16. Filesystem monitoring and emergency response',
                'body', 'Filesystem capacity should be monitored independently of MySQL metadata. Operating-system monitoring should track total capacity, available capacity, inode availability, disk latency and filesystem errors. When a filesystem approaches exhaustion, identify the largest files and determine whether they belong to data files, binary logs, backups, temporary files or application logs. Do not delete database files to create emergency space. If capacity is critically low, follow an approved expansion or cleanup procedure that preserves database consistency and recovery requirements.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '17. Capacity planning and prevention',
                'body', 'Build storage forecasts using historical growth rates, business projections, index growth, binary log volume, backup requirements and expected maintenance overhead. Maintain operational headroom for table rebuilds, temporary files and recovery operations. Establish alerts at multiple thresholds rather than waiting until the filesystem is nearly full. Review data-retention policies, archive obsolete records through approved application processes and periodically validate storage forecasts against actual consumption. Document ownership and escalation paths for database and infrastructure capacity.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Practical DBA scenario: filesystem nearly full',
                'body', 'Scenario: A production MySQL server reports that its data filesystem is 92 percent utilized. A large InnoDB table has grown rapidly, binary logs consume additional space, and an application transaction has remained open for several hours. Create a step-by-step investigation plan. Identify the queries needed to measure table and index sizes, explain how you would inspect active transactions and binary log retention, and describe the risks of running OPTIMIZE TABLE immediately. Propose a safe short-term capacity response and a long-term prevention plan. Include backup validation, replica impact assessment, monitoring thresholds and post-change verification.'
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
      AND lm.title = 'Storage and Database Structures'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL Storage Performance Diagnostics and Production Best Practices'::text AS title,
        'mysql-storage-performance-diagnostics-production-best-practices'::text AS slug,
        'Master MySQL storage performance investigation, I/O diagnostics, index and page behavior, production monitoring and systematic storage optimization.'::text AS summary,
        90 AS estimated_minutes,
        'advanced'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'text',
                'title', '1. Storage performance from a DBA perspective',
                'body', 'Storage performance directly affects MySQL query response times, transaction throughput and overall database stability. A DBA must understand how SQL statements generate logical reads and writes, how InnoDB manages pages in memory, and when physical storage I/O becomes necessary. Slow storage can increase query latency, transaction duration and lock contention. Storage performance investigation should combine database metrics, execution plans, operating-system statistics and infrastructure monitoring rather than relying on a single metric.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '2. Logical reads and physical reads',
                'body', 'A logical read is a request to access a database page through the database buffer pool. A physical read occurs when the required page must be fetched from storage rather than already being available in memory. A workload with frequent logical reads can still perform well when the buffer pool serves most requests. Physical reads are more dependent on storage latency and throughput. DBAs should evaluate read patterns together with buffer pool hit behavior, working-set size, query design and storage performance.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '3. Inspect buffer pool statistics',
                'language', 'sql',
                'code', 'SHOW GLOBAL STATUS LIKE ''Innodb_buffer_pool_read%'';\nSHOW GLOBAL STATUS LIKE ''Innodb_buffer_pool_pages%'';\nSHOW VARIABLES LIKE ''innodb_buffer_pool_size'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '4. Interpreting buffer pool metrics',
                'body', 'Innodb_buffer_pool_reads counts requests that required a read from disk, while Innodb_buffer_pool_read_requests represents logical read requests. Compare metric changes over a consistent measurement interval rather than interpreting lifetime totals in isolation. A high physical-read rate may indicate a working set larger than available memory, inefficient access patterns, insufficient buffer pool allocation or a workload that naturally scans large amounts of data. Increasing buffer pool size without checking operating-system memory pressure can create additional problems.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '5. Understanding InnoDB I/O operations',
                'body', 'InnoDB performs reads, writes, flushing and background maintenance. Dirty pages are modified in memory and must eventually be written to storage. Background flushing helps maintain an appropriate balance between transaction activity and durable page writes. Storage bottlenecks can occur when the workload generates more I/O than the underlying platform can sustain. Investigate read latency, write latency, IOPS, throughput, queue depth and burst-credit behavior where applicable.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '6. Inspect InnoDB I/O status',
                'language', 'sql',
                'code', 'SHOW GLOBAL STATUS LIKE ''Innodb_data_reads'';\nSHOW GLOBAL STATUS LIKE ''Innodb_data_writes'';\nSHOW GLOBAL STATUS LIKE ''Innodb_data_read'';\nSHOW GLOBAL STATUS LIKE ''Innodb_data_written'';\nSHOW GLOBAL STATUS LIKE ''Innodb_buffer_pool_wait_free'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '7. Diagnosing excessive page flushing',
                'body', 'When InnoDB cannot flush dirty pages quickly enough, checkpoint pressure and page-cleaner activity may affect transaction performance. Investigate dirty-page percentage, redo generation rate, storage write latency and checkpoint age. Review innodb_io_capacity and innodb_io_capacity_max in relation to actual storage capabilities. Increasing these settings blindly can overload storage, while values that are too low can allow dirty pages to accumulate. Tune using measured workload behavior and controlled testing.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '8. Inspect flushing-related settings',
                'language', 'sql',
                'code', 'SHOW VARIABLES LIKE ''innodb_io_capacity'';\nSHOW VARIABLES LIKE ''innodb_io_capacity_max'';\nSHOW VARIABLES LIKE ''innodb_max_dirty_pages_pct'';\nSHOW VARIABLES LIKE ''innodb_flush_method'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '9. Storage latency and query performance',
                'body', 'Storage latency is the time required to complete an I/O operation. High latency can affect queries that need uncached pages, transaction commits and background flushing. A database may show acceptable average latency while experiencing periodic spikes that cause user-visible delays. Monitor percentile latency, not only averages. Correlate database slow-query records with infrastructure metrics to determine whether the problem originates in SQL execution, memory pressure, storage saturation or another system component.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '10. Index design and storage overhead',
                'body', 'Indexes improve lookup performance but consume disk space, buffer pool memory and write resources. Every additional secondary index creates maintenance work during INSERT, UPDATE and DELETE operations. Poorly designed indexes can increase storage consumption without providing meaningful query improvements. Review index usage, query patterns, cardinality and execution plans before adding or removing indexes. An index that appears unused in a short observation window may still support an important periodic report or maintenance job.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '11. Inspect index metadata',
                'language', 'sql',
                'code', 'SELECT\n    table_schema,\n    table_name,\n    index_name,\n    non_unique,\n    seq_in_index,\n    column_name,\n    cardinality\nFROM information_schema.statistics\nWHERE table_schema = ''your_database''\nORDER BY table_name, index_name, seq_in_index;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '12. Using Performance Schema for I/O analysis',
                'body', 'Performance Schema exposes instrumented database activity, including file I/O summaries. These summaries help identify files associated with high read or write activity. The exact available instruments and summary tables depend on the MySQL version and instrumentation configuration. Review file-level metrics alongside storage platform metrics. High I/O activity alone does not prove that a file is the root cause; correlate it with query workload, transaction patterns and latency.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '13. Inspect file I/O summaries',
                'language', 'sql',
                'code', 'SELECT\n    FILE_NAME,\n    COUNT_READ,\n    SUM_NUMBER_OF_BYTES_READ,\n    COUNT_WRITE,\n    SUM_NUMBER_OF_BYTES_WRITE\nFROM performance_schema.file_summary_by_instance\nORDER BY SUM_NUMBER_OF_BYTES_READ + SUM_NUMBER_OF_BYTES_WRITE DESC\nLIMIT 20;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '14. Temporary tables and storage pressure',
                'body', 'Complex queries, sorting, grouping and intermediate result processing may create internal temporary tables. Depending on the MySQL version, configuration and operation, temporary data may be held in memory or written to temporary files. Large temporary operations can increase disk usage and I/O latency. Investigate query execution plans, temporary table counters and workload patterns. Do not assume that every temporary table is written to disk. Optimize expensive queries and ensure that temporary storage has appropriate capacity and monitoring.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '15. Inspect temporary table counters',
                'language', 'sql',
                'code', 'SHOW GLOBAL STATUS LIKE ''Created_tmp%'';\nSHOW VARIABLES LIKE ''tmpdir'';\nSHOW VARIABLES LIKE ''temptable_max_ram'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '16. Production storage monitoring strategy',
                'body', 'A reliable monitoring strategy should include filesystem utilization, database data growth, index growth, binary log usage, undo activity, buffer pool behavior, read and write latency, IOPS, throughput and storage errors. Collect measurements at consistent intervals and maintain historical trends. Configure alerts for sustained capacity pressure and sudden growth rather than isolated metric changes. Include replica storage and backup storage in the same operational capacity review. Define clear ownership and escalation procedures for infrastructure and database teams.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '17. Storage optimization and change management',
                'body', 'Before implementing a storage optimization, document the observed problem, baseline measurements, expected benefit and operational risks. Test changes against a representative workload and verify compatibility with the installed MySQL version. Evaluate the impact on replicas, backups, recovery time and application availability. Schedule disruptive operations through approved change management. After implementation, compare performance and capacity measurements with the baseline and retain a rollback or recovery plan.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Practical DBA scenario: storage I/O bottleneck',
                'body', 'Scenario: A production MySQL application experiences intermittent slow queries. Monitoring shows increased physical reads, elevated write latency and growing dirty-page activity. Your task is to prepare a complete diagnostic plan. Identify the MySQL metrics and Performance Schema views you would inspect, explain how you would correlate database I/O with infrastructure metrics, and describe how you would investigate buffer pool sizing and flushing configuration. Propose safe optimization steps, define validation metrics and document how you would prevent recurrence. Do not recommend increasing configuration values until you have established the actual bottleneck.'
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
