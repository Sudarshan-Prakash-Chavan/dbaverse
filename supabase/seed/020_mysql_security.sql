WITH target_module AS (
    SELECT lm.id AS module_id
    FROM public.learning_modules lm
    JOIN public.learning_paths lp ON lp.id = lm.path_id
    WHERE lp.code = 'mysql-dba'
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL User Account Management and Authentication Architecture'::text AS title,
        'mysql-user-account-management-authentication-architecture'::text AS slug,
        'Learn MySQL account architecture, user creation, authentication plugins, account lifecycle management, secure login policies and production DBA responsibilities.'::text AS summary,
        65 AS estimated_minutes,
        'beginner'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'text',
                'title', '1. Introduction to MySQL security architecture',
                'body', 'MySQL security controls who can connect to the server and what each connected account is allowed to do. The security architecture includes user accounts, authentication plugins, privileges, roles, connection restrictions, encrypted communication and auditing capabilities. A DBA must protect both the database server and the information stored inside it. Security should follow the principle of least privilege: each account receives only the permissions required to perform its assigned responsibilities.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '2. Understanding MySQL user accounts',
                'body', 'A MySQL account is identified by a username and a host component. The account format is user@host. For example, app_user@localhost and app_user@10.10.10.20 are distinct accounts. The host component determines which client hosts can match an account. MySQL account matching rules are important when diagnosing authentication failures. A username alone does not fully identify an account. DBAs should explicitly define the intended connection origin instead of using unrestricted host patterns.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '3. Create a basic MySQL user',
                'language', 'sql',
                'code', 'CREATE USER ''app_user''@''localhost''\nIDENTIFIED BY ''Replace-With-A-Strong-Unique-Password'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '4. Understanding the mysql system database',
                'body', 'The mysql system database contains internal tables used for account management, privileges and other server metadata. Modern MySQL versions use an internal data dictionary and supported SQL account-management statements to manage security information. DBAs should not directly modify internal privilege tables with manual UPDATE or INSERT statements. Use CREATE USER, ALTER USER, DROP USER, GRANT and REVOKE so MySQL can maintain security metadata correctly.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '5. List configured MySQL accounts',
                'language', 'sql',
                'code', 'SELECT\n    User,\n    Host,\n    plugin,\n    account_locked,\n    password_expired\nFROM mysql.user\nORDER BY User, Host;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '6. MySQL authentication architecture',
                'body', 'Authentication verifies the identity of a client attempting to connect. MySQL supports authentication plugins that determine how credentials are validated. The authentication process can depend on the account configuration, client capabilities, server version and connection method. Successful authentication does not automatically grant access to every database object. After login, MySQL evaluates the account privileges to determine which operations are permitted.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '7. Understanding authentication plugins',
                'body', 'MySQL authentication plugins include caching_sha2_password and mysql_native_password, with availability and default behavior varying by MySQL release. caching_sha2_password is the default authentication plugin in MySQL 8.0 and later supported configurations. mysql_native_password is deprecated in MySQL 8.0.34 and is disabled by default in MySQL 8.4. New deployments should use a supported modern authentication method and verify compatibility with their application drivers. Never change authentication plugins without testing application connectivity.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '8. Inspect available authentication plugins',
                'language', 'sql',
                'code', 'SHOW PLUGINS;\n\nSHOW VARIABLES LIKE ''default_authentication_plugin'';\n\nSELECT\n    User,\n    Host,\n    plugin\nFROM mysql.user\nORDER BY User, Host;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '9. Configure an authentication method',
                'body', 'Authentication can be specified when creating or altering an account, provided the selected plugin is installed and supported by the server version. For example, caching_sha2_password can be explicitly selected where available. Client libraries must support the configured authentication method. Secure transport should be used when credentials or authentication exchanges require protection. Avoid copying authentication configuration examples from older MySQL releases without checking current documentation.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '10. Create a user with an explicit authentication plugin',
                'language', 'sql',
                'code', 'CREATE USER ''report_user''@''10.10.10.%''\nIDENTIFIED WITH caching_sha2_password\nBY ''Replace-With-A-Strong-Unique-Password'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '11. Password management and account policies',
                'body', 'MySQL provides account-management features for password expiration, password reuse restrictions, failed-login handling and account locking, depending on version and configuration. Password policies should be designed around organizational security requirements. Applications should use unique credentials rather than sharing administrative accounts. Credentials should be stored in approved secret-management systems and rotated through controlled procedures. Avoid placing real production passwords in scripts, source repositories, screenshots or application logs.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '12. Configure account password expiration',
                'language', 'sql',
                'code', 'CREATE USER ''temporary_user''@''localhost''\nIDENTIFIED BY ''Replace-With-A-Strong-Unique-Password''\nPASSWORD EXPIRE INTERVAL 90 DAY;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '13. Alter existing MySQL accounts',
                'body', 'ALTER USER modifies an existing account configuration. DBAs can use it to change authentication settings, update passwords, manage account locking and adjust supported password policies. Before changing an account used by an application, identify its consumers and plan a coordinated credential update. A password change can immediately affect connection pools, scheduled jobs, replication-related accounts and monitoring tools that still use the previous credentials.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '14. Account modification examples',
                'language', 'sql',
                'code', 'ALTER USER ''app_user''@''localhost''\nIDENTIFIED BY ''Replace-With-A-New-Strong-Password'';\n\nALTER USER ''app_user''@''localhost'' ACCOUNT LOCK;\n\nALTER USER ''app_user''@''localhost'' ACCOUNT UNLOCK;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '15. Account deletion and lifecycle management',
                'body', 'DROP USER removes a MySQL account and its associated account privileges. Before removing an account, verify whether applications, scheduled tasks, monitoring systems or operational procedures still depend on it. Account lifecycle management should include creation approval, ownership assignment, periodic access reviews, credential rotation, temporary access expiration and controlled decommissioning. Remove obsolete accounts only after validating their dependencies and business ownership.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '16. Remove an obsolete MySQL account',
                'language', 'sql',
                'code', 'DROP USER ''temporary_user''@''localhost'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '17. Production DBA security best practices',
                'body', 'Use separate accounts for applications, administrators, monitoring and reporting. Restrict host access to approved networks. Avoid using root for routine application operations. Prefer modern supported authentication plugins, strong unique credentials and encrypted connections. Review accounts regularly, remove obsolete access and monitor failed login attempts. Never expose credentials in GitHub repositories. Maintain documented emergency access procedures and periodically test account recovery and credential rotation workflows.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Practical DBA scenario: application authentication failure',
                'body', 'Scenario: After a MySQL upgrade, an application cannot authenticate using its existing database account. Other administrative accounts can connect successfully. Your task is to investigate the issue. Explain how you would inspect the account username and host combination, authentication plugin, account lock status and password expiration state. Describe how you would verify client-driver compatibility, test a controlled authentication change and coordinate credential updates. Include a rollback plan, security validation and documentation of the final configuration.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL Privilege System, GRANT, REVOKE and Access Control'::text AS title,
        'mysql-privilege-system-grant-revoke-access-control'::text AS slug,
        'Understand MySQL privilege architecture, privilege scopes, GRANT and REVOKE statements, access verification and least-privilege security design.'::text AS summary,
        70 AS estimated_minutes,
        'beginner'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'text',
                'title', '1. Understanding the MySQL privilege system',
                'body', 'MySQL privileges determine which database operations an authenticated account can perform. Authentication verifies identity, while authorization evaluates privileges. Privileges can allow users to connect, read tables, insert records, update information, create objects, execute routines or administer server functionality. A secure MySQL environment separates account creation from privilege assignment and grants only the access required by each account’s responsibilities.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '2. Privilege scope levels',
                'body', 'MySQL supports privileges at several scopes. Global privileges apply across the server, database privileges apply to objects within a database, table privileges apply to an individual table, and column privileges apply to selected columns. Routine and proxy-related privileges have additional rules. Choosing the narrowest practical scope reduces accidental access. For example, an application that only needs to read one database should not receive global SELECT privileges.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '3. Common MySQL privileges',
                'body', 'Common data privileges include SELECT, INSERT, UPDATE and DELETE. Object-management privileges include CREATE, ALTER, DROP and INDEX. Routine privileges include EXECUTE. Administrative privileges include capabilities such as PROCESS, RELOAD, REPLICATION CLIENT and other server-level permissions. Some privileges have significant operational or security implications. DBAs should understand each privilege before granting it, particularly administrative privileges that affect the entire instance.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '4. Grant database-level privileges',
                'language', 'sql',
                'code', 'GRANT SELECT, INSERT, UPDATE, DELETE\nON application_db.*\nTO ''app_user''@''localhost'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '5. Understanding the GRANT statement',
                'body', 'GRANT assigns one or more privileges to an existing account or role. The ON clause defines the privilege scope, while TO identifies the target account or role. The privilege list should reflect the application or administrative task. For example, a reporting account may require SELECT only, while an application account may need SELECT, INSERT and UPDATE on specific application tables. Avoid granting privileges merely because a user requests unrestricted access.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '6. Grant table-level access',
                'language', 'sql',
                'code', 'GRANT SELECT, UPDATE\nON application_db.customer_orders\nTO ''report_user''@''10.10.10.%'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '7. Column-level privileges',
                'body', 'Column-level privileges allow an account to access selected columns rather than every column in a table. This is useful when an application needs limited access to a table containing sensitive information. For example, a user may be permitted to read customer names and email addresses without receiving access to other columns. Column-level access should be tested carefully with the application because queries that reference restricted columns will fail.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '8. Grant column-level privileges',
                'language', 'sql',
                'code', 'GRANT SELECT (customer_id, customer_name, email)\nON application_db.customers\nTO ''support_user''@''localhost'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '9. Understanding REVOKE',
                'body', 'REVOKE removes privileges that were previously granted to an account or role. It is an important part of access reviews, employee transfers and application decommissioning. Removing privileges should be coordinated with the account owner because active applications may depend on them. A privilege can also be inherited through a role, so investigating only direct account grants may not explain the complete effective access.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '10. Revoke database privileges',
                'language', 'sql',
                'code', 'REVOKE INSERT, UPDATE, DELETE\nON application_db.*\nFROM ''app_user''@''localhost'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '11. Inspect account privileges',
                'body', 'SHOW GRANTS displays privileges assigned directly to an account and can also be used to inspect role grants. It is one of the most useful commands during access troubleshooting. Review the output for global privileges, database-level grants, table-specific grants and role assignments. Remember that effective access can also depend on active roles and the privileges inherited through them.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '12. Display account grants',
                'language', 'sql',
                'code', 'SHOW GRANTS FOR ''app_user''@''localhost'';\n\nSHOW GRANTS FOR ''report_user''@''10.10.10.%'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '13. Understanding USAGE',
                'body', 'The USAGE privilege represents an account with no additional global privileges. It does not mean that the account has unrestricted access. An account with USAGE may still possess database, table or role-based privileges. When reviewing SHOW GRANTS output, interpret USAGE together with all other grants and active roles rather than treating it as an error or as an administrative permission.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '14. Global privileges and security risks',
                'body', 'Global privileges apply across the MySQL server and can expose sensitive data or administrative functionality. Examples include global SELECT, CREATE USER and other server administration privileges. Granting ALL PRIVILEGES at the global scope should be restricted to carefully controlled administrative accounts. Application accounts should generally receive only object-level privileges. Review global grants periodically because they can have a much larger impact than database-specific permissions.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '15. Inspect privilege metadata',
                'language', 'sql',
                'code', 'SELECT\n    GRANTEE,\n    TABLE_CATALOG,\n    PRIVILEGE_TYPE,\n    IS_GRANTABLE\nFROM information_schema.user_privileges\nORDER BY GRANTEE, PRIVILEGE_TYPE;\n\nSELECT\n    GRANTEE,\n    TABLE_SCHEMA,\n    PRIVILEGE_TYPE,\n    IS_GRANTABLE\nFROM information_schema.schema_privileges\nORDER BY GRANTEE, TABLE_SCHEMA;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '16. Understanding WITH GRANT OPTION',
                'body', 'WITH GRANT OPTION allows an account to grant privileges that it possesses to other accounts, subject to MySQL privilege rules. This capability should be tightly controlled because it enables delegated privilege administration. A user with this option may expand access beyond the original account assignment. Grant option should be given only when delegation is an explicit requirement and should be included in regular access reviews.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '17. Grant and revoke delegated access',
                'language', 'sql',
                'code', 'GRANT SELECT\nON application_db.*\nTO ''data_manager''@''localhost''\nWITH GRANT OPTION;\n\nREVOKE GRANT OPTION\nON application_db.*\nFROM ''data_manager''@''localhost'';'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Practical DBA scenario: excessive privileges',
                'body', 'Scenario: A production application account has global privileges, including permissions that allow it to modify database objects outside its application database. The application team only requires read and write access to application_db. Your task is to design a least-privilege correction. Explain how you would capture the existing grants, identify direct and role-derived privileges, remove unnecessary global access and assign only required database-level privileges. Describe how you would test application functionality, coordinate the change and verify that unrelated databases remain inaccessible.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL Roles, Role Hierarchies and Default Role Management'::text AS title,
        'mysql-roles-role-hierarchies-default-role-management'::text AS slug,
        'Learn how to create and manage MySQL roles, assign privileges to roles, grant roles to users, configure default roles and implement scalable access management.'::text AS summary,
        75 AS estimated_minutes,
        'intermediate'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'text',
                'title', '1. Introduction to MySQL roles',
                'body', 'MySQL roles are named collections of privileges that can be assigned to user accounts. Instead of repeatedly granting identical privileges to multiple users, a DBA can create a role, grant the required privileges to that role and assign it to the appropriate accounts. Roles simplify administration, improve consistency and make access reviews easier. MySQL role functionality is available from MySQL 8.0. Roles should be designed around job responsibilities rather than individual users.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '2. Why database roles are important',
                'body', 'Without roles, privilege management becomes difficult as the number of users and applications increases. Multiple accounts may require identical read-only, reporting or application privileges. Assigning permissions individually creates duplication and increases the risk of inconsistent access. Roles provide a reusable security model. For example, reporting users can receive a reporting role while application users receive a separate application role. Changes to a role can then be managed centrally.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '3. Create a MySQL role',
                'language', 'sql',
                'code', 'CREATE ROLE ''app_read_role'';\n\nCREATE ROLE ''app_write_role'';\n\nCREATE ROLE ''dba_monitor_role'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '4. Grant privileges to roles',
                'body', 'Privileges can be granted to roles in the same way they are granted to user accounts. The role becomes a reusable collection of permissions. A read-only role might receive SELECT on an application database, while a write role might receive selected INSERT and UPDATE permissions. Administrative monitoring roles should receive only the privileges needed by monitoring tools. Avoid giving every role unrestricted global privileges.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '5. Assign privileges to roles',
                'language', 'sql',
                'code', 'GRANT SELECT\nON application_db.*\nTO ''app_read_role'';\n\nGRANT SELECT, INSERT, UPDATE\nON application_db.*\nTO ''app_write_role'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '6. Grant roles to user accounts',
                'body', 'After a role has been created and configured, it can be granted to one or more MySQL accounts. The account receives the role assignment, but the role may need to be activated in the session unless configured as a default role. Role assignment should follow the same approval and least-privilege principles as direct privilege grants. Before granting a role, review all privileges contained within it.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '7. Assign roles to users',
                'language', 'sql',
                'code', 'GRANT ''app_read_role''\nTO ''report_user''@''localhost'';\n\nGRANT ''app_write_role''\nTO ''app_user''@''localhost'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '8. Understanding active roles',
                'body', 'A granted role is not necessarily active in every session. MySQL determines active roles according to session configuration and default-role settings. An account may possess a role assignment but still fail a statement if the required role is not active. This distinction is important during application troubleshooting. DBAs should inspect assigned roles and active roles rather than assuming that every granted role is automatically enabled.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '9. Activate roles in a session',
                'language', 'sql',
                'code', 'SET ROLE ''app_read_role'';\n\nSELECT CURRENT_ROLE();\n\nSET ROLE NONE;\n\nSET ROLE ALL;\n\nSELECT CURRENT_ROLE();'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '10. Configure default roles',
                'body', 'Default roles are activated automatically when an account connects, subject to MySQL role configuration. This reduces the need for applications and users to execute SET ROLE manually after login. A DBA can configure one or multiple default roles for an account. Default-role configuration should be reviewed whenever account responsibilities change. Avoid assigning unnecessary default roles because their privileges become available automatically during normal sessions.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '11. Set default roles',
                'language', 'sql',
                'code', 'SET DEFAULT ROLE ''app_read_role''\nTO ''report_user''@''localhost'';\n\nSET DEFAULT ROLE ALL\nTO ''app_user''@''localhost'';\n\nSET DEFAULT ROLE NONE\nTO ''temporary_user''@''localhost'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '12. Understanding role hierarchy',
                'body', 'MySQL supports granting one role to another role. This allows a DBA to build role hierarchies where a higher-level role receives privileges from lower-level roles. For example, a reporting administrator role can receive a read-only reporting role plus additional administrative permissions. Role hierarchies should remain understandable and controlled. Excessively complex nesting makes effective privilege analysis difficult and can introduce unintended access.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '13. Grant one role to another role',
                'language', 'sql',
                'code', 'CREATE ROLE ''report_admin_role'';\n\nGRANT ''app_read_role''\nTO ''report_admin_role'';\n\nGRANT ''report_admin_role''\nTO ''report_admin''@''localhost'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '14. Inspect role assignments',
                'body', 'MySQL exposes role and privilege metadata through SHOW GRANTS and INFORMATION_SCHEMA views. Review role assignments, nested role relationships and account defaults when troubleshooting access. SHOW GRANTS can display roles granted to an account and the privileges associated with those roles. Metadata views such as APPLICABLE_ROLES and ENABLED_ROLES can help investigate roles available to and enabled for the current account, subject to their documented scope and visibility.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '15. Inspect assigned and active roles',
                'language', 'sql',
                'code', 'SHOW GRANTS FOR ''report_user''@''localhost'';\n\nSELECT * FROM information_schema.APPLICABLE_ROLES;\n\nSELECT * FROM information_schema.ENABLED_ROLES;\n\nSELECT CURRENT_ROLE();'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '16. Revoke roles and remove obsolete assignments',
                'body', 'Roles can be revoked from user accounts or other roles when access is no longer required. Before revoking a role, identify dependent applications and operational tasks. Revoking a role from a user removes that role assignment, while dropping a role removes the role itself. Review nested role relationships before decommissioning a role because other accounts or roles may depend on it.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '17. Revoke and drop roles',
                'language', 'sql',
                'code', 'REVOKE ''app_read_role''\nFROM ''report_user''@''localhost'';\n\nDROP ROLE ''app_read_role'';'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Practical DBA scenario: centralized role management',
                'body', 'Scenario: A company has 30 MySQL users across application development, reporting and database operations. Several accounts have inconsistent direct privileges. Design a role-based access model with separate read-only, application-write, monitoring and DBA administration roles. Explain how you would create roles, assign privileges, grant roles to users, configure default roles and inspect effective access. Describe how you would migrate existing direct grants without interrupting production applications. Include validation, approval, documentation and periodic access-review procedures.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        tm.module_id,
        'MySQL Authentication Security, Password Policies and Account Lockout'::text AS title,
        'mysql-authentication-security-password-policies-account-lockout'::text AS slug,
        'Master MySQL authentication controls, password validation, expiration, reuse restrictions, failed-login tracking, account locking and secure credential administration.'::text AS summary,
        80 AS estimated_minutes,
        'intermediate'::text AS difficulty,
        jsonb_build_array(

            jsonb_build_object(
                'type', 'text',
                'title', '1. MySQL authentication security',
                'body', 'Authentication security protects MySQL accounts against unauthorized login attempts and credential misuse. It includes authentication plugins, password quality controls, expiration policies, failed-login restrictions and account lifecycle management. DBAs should design these controls according to organizational security requirements while maintaining application compatibility. Authentication controls should be combined with network restrictions, TLS encryption, monitoring and least-privilege authorization.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '2. MySQL validate_password component',
                'body', 'MySQL provides password validation functionality through the validate_password component. It can enforce password complexity requirements such as minimum length, character composition and dictionary-based checks. Component availability and configuration depend on the MySQL release and installation. DBAs should verify that the component is installed and understand its policy variables before changing password requirements. Strong passwords should be unique and stored securely.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '3. Inspect password validation settings',
                'language', 'sql',
                'code', 'SHOW VARIABLES LIKE ''validate_password%'';\n\nSELECT *\nFROM mysql.component;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '4. Install password validation component',
                'body', 'On supported MySQL installations, the validate_password component can be installed using INSTALL COMPONENT. Installation requires suitable administrative privileges and should follow the release-specific documentation. After installation, verify that the component is registered and inspect the available configuration variables. Do not assume that every MySQL distribution has identical component availability or configuration defaults.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '5. Install and configure password validation',
                'language', 'sql',
                'code', 'INSTALL COMPONENT ''file://component_validate_password'';\n\nSHOW VARIABLES LIKE ''validate_password%'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '6. Password complexity policies',
                'body', 'Password validation policies can control minimum password length, required character classes and dictionary checking. The MEDIUM policy typically requires a combination of lowercase, uppercase, numeric and special characters, while stronger policies can apply additional checks. Password policy configuration should balance security with operational requirements. Avoid predictable passwords and never reuse production database passwords across environments.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '7. Configure password policy variables',
                'language', 'sql',
                'code', 'SET GLOBAL validate_password.policy = ''MEDIUM'';\nSET GLOBAL validate_password.length = 14;\nSET GLOBAL validate_password.number_count = 1;\nSET GLOBAL validate_password.mixed_case_count = 1;\nSET GLOBAL validate_password.special_char_count = 1;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '8. Password expiration management',
                'body', 'Password expiration policies require accounts to change credentials after a defined period. MySQL supports account-level and global password expiration settings, depending on version. Account-level settings can override applicable defaults. DBAs should coordinate expiration with application teams because automated services may fail when credentials expire unexpectedly. Service accounts should follow an approved credential rotation design rather than relying on unmanaged manual password changes.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '9. Configure password expiration',
                'language', 'sql',
                'code', 'ALTER USER ''app_user''@''localhost''\nPASSWORD EXPIRE INTERVAL 90 DAY;\n\nALTER USER ''report_user''@''localhost''\nPASSWORD EXPIRE NEVER;\n\nALTER USER ''temporary_user''@''localhost''\nPASSWORD EXPIRE;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '10. Password history and reuse restrictions',
                'body', 'Password history controls reduce the risk of users repeatedly returning to recently used credentials. MySQL supports password reuse restrictions through password history and password reuse interval settings. These controls can be configured globally or for individual accounts where supported. DBAs should test password rotation workflows and ensure that account owners understand the applicable rules.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '11. Configure password reuse restrictions',
                'language', 'sql',
                'code', 'SET GLOBAL password_history = 5;\nSET GLOBAL password_reuse_interval = 365;\n\nSHOW VARIABLES LIKE ''password_history'';\nSHOW VARIABLES LIKE ''password_reuse_interval'';'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '12. Failed login tracking',
                'body', 'MySQL account-management features can track consecutive unsuccessful authentication attempts and temporarily lock accounts. This helps reduce repeated password guessing attempts. The FAILED_LOGIN_ATTEMPTS and PASSWORD_LOCK_TIME account options are available in supported MySQL versions. DBAs should choose appropriate thresholds and lock durations while planning how legitimate users and applications will recover from account lockouts.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '13. Configure failed login restrictions',
                'language', 'sql',
                'code', 'CREATE USER ''secure_user''@''localhost''\nIDENTIFIED BY ''Replace-With-A-Strong-Unique-Password''\nFAILED_LOGIN_ATTEMPTS 5\nPASSWORD_LOCK_TIME 1;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '14. Investigating locked accounts',
                'body', 'A locked account may result from administrative action, failed authentication policy or other account-management procedures. DBAs should inspect the account status and relevant error logs before unlocking it. Determine whether the failed attempts were caused by an incorrect application password, an outdated connection pool, an automated job or a potential attack. Unlocking an account without understanding the cause can allow the original problem to continue.'
            ),

            jsonb_build_object(
                'type', 'code',
                'title', '15. Inspect and unlock accounts',
                'language', 'sql',
                'code', 'SELECT\n    User,\n    Host,\n    account_locked,\n    password_expired\nFROM mysql.user\nORDER BY User, Host;\n\nALTER USER ''secure_user''@''localhost'' ACCOUNT UNLOCK;'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '16. Credential rotation for production applications',
                'body', 'Credential rotation should be coordinated between database administrators, application teams and secret-management systems. A safe process identifies all consumers of the credential, creates an approved rotation plan, updates the secret securely, validates new connections and confirms that old credentials are no longer used. Connection pools, scheduled jobs, monitoring agents and disaster recovery environments must also be considered. Never include real credentials in SQL seed files, GitHub commits or troubleshooting screenshots.'
            ),

            jsonb_build_object(
                'type', 'text',
                'title', '17. Authentication security monitoring checklist',
                'body', 'Monitor repeated authentication failures, locked accounts, expired passwords, unexpected account changes and authentication plugin modifications. Review MySQL error logs and approved audit records. Periodically inspect account policies and confirm that application credentials remain valid. Verify that authentication changes do not introduce compatibility problems after upgrades. Document account ownership, rotation schedules, emergency access and incident escalation procedures.'
            ),

            jsonb_build_object(
                'type', 'exercise',
                'title', '18. Practical DBA scenario: repeated failed logins',
                'body', 'Scenario: A production application account becomes locked after repeated unsuccessful login attempts. The application team reports intermittent authentication failures following a credential rotation. Your task is to investigate the cause. Explain how you would inspect account status, authentication configuration and application connection settings. Describe how you would identify stale connection pools, coordinate credential updates and safely unlock the account. Include preventive controls, monitoring and post-recovery validation.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL SSL TLS X.509 Authentication and Secure Client Connections'::text AS title,
        'mysql-ssl-tls-x509-authentication-secure-client-connections'::text AS slug,
        'Learn how to configure encrypted MySQL connections, validate certificates and implement certificate-based client authentication.'::text AS summary,
        'intermediate'::text AS difficulty,
        85::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'heading', '1. SSL and TLS security fundamentals',
                'body', 'SSL is the historical name commonly used for encrypted database connections. Modern MySQL deployments should use supported TLS versions rather than obsolete SSL protocols. TLS protects confidentiality and integrity while data travels between clients and the MySQL server.'
            ),
            jsonb_build_object(
                'heading', '2. Why database connections require encryption',
                'body', 'Without transport encryption, credentials and query results may be exposed to network interception. TLS helps protect authentication exchanges, SQL statements and returned data when connections cross untrusted networks.'
            ),
            jsonb_build_object(
                'heading', '3. MySQL TLS architecture',
                'body', 'MySQL server TLS configuration uses certificate and private-key files. The server presents its certificate during the TLS handshake. Clients can validate the certificate chain and hostname when configured to verify server identity.'
            ),
            jsonb_build_object(
                'heading', '4. Server certificate and private key',
                'body', 'The server certificate identifies the database endpoint. Its corresponding private key must remain confidential and readable only by authorized operating-system accounts. Never place private keys in source control or expose them through application repositories.'
            ),
            jsonb_build_object(
                'heading', '5. Inspecting TLS configuration',
                'body', 'Use SHOW VARIABLES LIKE ''%ssl%''; to inspect available TLS-related server settings. Review ssl_ca, ssl_cert, ssl_key, tls_version and other supported variables. Exact variable availability depends on the MySQL release and distribution.'
            ),
            jsonb_build_object(
                'heading', '6. Configuring TLS on the MySQL server',
                'body', 'A typical server configuration specifies ssl_ca, ssl_cert and ssl_key in the MySQL configuration file. Validate file paths, ownership, permissions and certificate validity before restarting or reloading the server as required by the deployment.'
            ),
            jsonb_build_object(
                'heading', '7. Supported TLS protocol versions',
                'body', 'Configure only TLS protocol versions supported by the installed MySQL release and approved by organizational security policy. Avoid obsolete protocols and confirm compatibility with application drivers before enforcing stricter settings.'
            ),
            jsonb_build_object(
                'heading', '8. Certificate authority and trust chains',
                'body', 'A certificate authority signs certificates to establish trust. Clients need the appropriate CA certificate or trust chain to validate the server certificate. Expired certificates, incomplete chains and incorrect CA files can cause connection failures.'
            ),
            jsonb_build_object(
                'heading', '9. MySQL client TLS options',
                'body', 'MySQL command-line clients support TLS options such as --ssl-mode, --ssl-ca, --ssl-cert and --ssl-key. For example, --ssl-mode=VERIFY_IDENTITY requests encryption and validates the server certificate identity. Confirm option support in the installed client version.'
            ),
            jsonb_build_object(
                'heading', '10. Understanding SSL modes',
                'body', 'DISABLED disables TLS. PREFERRED attempts TLS but may fall back depending on circumstances. REQUIRED requires encrypted transport. VERIFY_CA additionally validates the certificate authority. VERIFY_IDENTITY also validates the server hostname against the certificate identity. Use the strictest compatible mode for production.'
            ),
            jsonb_build_object(
                'heading', '11. X.509 certificate-based authentication',
                'body', 'MySQL can use X.509 certificate attributes as authentication requirements for accounts. Account requirements can include SUBJECT, ISSUER and CIPHER conditions. These requirements supplement the account authentication method and do not replace sound account and privilege management.'
            ),
            jsonb_build_object(
                'heading', '12. REQUIRE SSL and REQUIRE X509',
                'body', 'REQUIRE SSL enforces encrypted connections for an account. REQUIRE X509 additionally requires a valid client certificate. REQUIRE SUBJECT and REQUIRE ISSUER can restrict which client certificates are accepted. Configure these requirements deliberately and test application compatibility.'
            ),
            jsonb_build_object(
                'heading', '13. Creating an account with TLS requirements',
                'body', 'Example: CREATE USER ''secure_app''@''10.%'' IDENTIFIED BY ''Use-A-Managed-Secret'' REQUIRE SSL; This requires TLS for the account. For certificate authentication requirements, use REQUIRE X509 or appropriate certificate attribute restrictions. Replace example credentials and host patterns with approved production values.'
            ),
            jsonb_build_object(
                'heading', '14. Verifying encrypted sessions',
                'body', 'After connecting, execute SHOW SESSION STATUS LIKE ''Ssl_cipher''; and SHOW SESSION STATUS LIKE ''Ssl_version''; A non-empty cipher value indicates that the current session negotiated encryption. Check the session itself rather than relying only on global server configuration.'
            ),
            jsonb_build_object(
                'heading', '15. Certificate lifecycle management',
                'body', 'Maintain an inventory of server and client certificates, expiration dates, issuing authorities and dependent applications. Renew certificates before expiry, distribute updated trust chains securely and test certificate rotation before production rollout.'
            ),
            jsonb_build_object(
                'heading', '16. TLS troubleshooting',
                'body', 'Common failures include expired certificates, hostname mismatches, incorrect file permissions, unsupported TLS protocols, incomplete CA chains and incompatible client drivers. Review MySQL error logs and client error messages, then validate certificates and connection options.'
            ),
            jsonb_build_object(
                'heading', '17. Production security validation',
                'body', 'Verify encryption from every application network segment. Confirm certificate identity validation, remove obsolete protocols, protect private keys, monitor expiry and ensure that accounts requiring TLS cannot connect through unencrypted sessions.'
            ),
            jsonb_build_object(
                'heading', '18. DBA practical checklist',
                'body', 'Document TLS versions, CA trust, server certificate paths, client certificate requirements and renewal ownership. Test both successful and rejected connections. Record the expected Ssl_cipher and Ssl_version values and retain a controlled rollback plan for certificate changes.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Network Security Host Restrictions and Firewall Controls'::text AS title,
        'mysql-network-security-host-restrictions-firewall-controls'::text AS slug,
        'Learn how to secure MySQL network exposure using account host restrictions, network segmentation, firewall policies and connection controls.'::text AS summary,
        'intermediate'::text AS difficulty,
        85::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'heading', '1. MySQL network security fundamentals',
                'body', 'MySQL network security protects the database server from unauthorized network access. A secure deployment combines account-level host restrictions, TLS encryption, firewall controls, private networking, monitoring and least-privilege access.'
            ),
            jsonb_build_object(
                'heading', '2. MySQL network architecture',
                'body', 'A typical deployment includes application servers, database servers, administration workstations and monitoring systems. Database traffic should follow explicitly approved network paths. Avoid exposing database endpoints directly to public networks unless there is a documented and controlled requirement.'
            ),
            jsonb_build_object(
                'heading', '3. Understanding the MySQL listening address',
                'body', 'The bind_address system variable controls the network interfaces on which MySQL listens. Inspect it with SHOW VARIABLES LIKE ''bind_address'';. Binding to a private interface reduces exposure. A value of 0.0.0.0 listens on all IPv4 interfaces and should be used only when the network controls are intentionally designed for that exposure.'
            ),
            jsonb_build_object(
                'heading', '4. MySQL default port and service exposure',
                'body', 'MySQL commonly listens on TCP port 3306, although deployments can use another configured port. Confirm the actual listener and firewall rules. Changing the port alone is not a meaningful security boundary; restrict access using network controls and authentication.'
            ),
            jsonb_build_object(
                'heading', '5. Account host restrictions',
                'body', 'MySQL accounts are identified by both user name and host component. For example, ''app_user''@''10.20.30.40'' is a different account identity from ''app_user''@''%''. Prefer specific application hosts or controlled network ranges rather than broad host patterns.'
            ),
            jsonb_build_object(
                'heading', '6. Understanding wildcard host patterns',
                'body', 'The percent wildcard in an account host can allow connections from many hosts. Broad wildcard accounts increase exposure and complicate auditing. Review existing accounts and replace unnecessary broad patterns with narrower identities using a carefully tested migration plan.'
            ),
            jsonb_build_object(
                'heading', '7. Reviewing account host definitions',
                'body', 'Use SELECT user, host FROM mysql.user ORDER BY user, host; to review account identities when the administrative account has the required access. Identify anonymous accounts, broad host patterns, duplicate identities and accounts that no longer belong to active applications.'
            ),
            jsonb_build_object(
                'heading', '8. Restricting network access with firewalls',
                'body', 'Host firewalls and network firewalls should allow database traffic only from approved application, administration and monitoring networks. Deny unnecessary inbound connections and avoid broad source ranges. Coordinate changes with network teams to prevent accidental application outages.'
            ),
            jsonb_build_object(
                'heading', '9. Network segmentation',
                'body', 'Place database servers in protected private subnets or equivalent network zones. Separate application, administration and public-facing networks. Use controlled routes and security policies so that only required systems can reach the database listener.'
            ),
            jsonb_build_object(
                'heading', '10. Private connectivity and remote administration',
                'body', 'Prefer private connectivity, VPN, bastion hosts or approved zero-trust access methods for administration. Avoid exposing administrative database ports directly to the internet. Apply MFA and access logging to the systems that provide privileged connectivity.'
            ),
            jsonb_build_object(
                'heading', '11. Connection limits and resource protection',
                'body', 'MySQL provides account resource controls such as MAX_USER_CONNECTIONS and MAX_CONNECTIONS_PER_HOUR. Example: ALTER USER ''app_user''@''10.20.30.40'' WITH MAX_USER_CONNECTIONS 30; Choose limits based on application connection pools and workload requirements to avoid unexpected connection failures.'
            ),
            jsonb_build_object(
                'heading', '12. Connection monitoring',
                'body', 'Use SHOW PROCESSLIST; to inspect active sessions when authorized. Performance Schema and connection-related status variables can help identify unexpected sources, excessive connection attempts and connection pressure. Restrict access to diagnostic information because it can expose operational details.'
            ),
            jsonb_build_object(
                'heading', '13. DNS and hostname considerations',
                'body', 'MySQL account host matching and DNS behavior can affect authentication. Review hostname resolution, skip_name_resolve configuration and account definitions before changing DNS-related settings. When skip_name_resolve is enabled, use IP-based account host definitions where required.'
            ),
            jsonb_build_object(
                'heading', '14. Blocking unnecessary database exposure',
                'body', 'Disable or avoid unnecessary listeners, remove obsolete network routes and restrict administrative interfaces. Confirm that backup, monitoring and replication traffic uses approved network paths. Do not assume that a private IP address alone provides sufficient protection.'
            ),
            jsonb_build_object(
                'heading', '15. Detecting suspicious network activity',
                'body', 'Monitor unusual connection sources, repeated authentication failures, unexpected connection spikes and access outside approved maintenance windows. Correlate database logs with firewall, operating-system and cloud network telemetry.'
            ),
            jsonb_build_object(
                'heading', '16. Network security troubleshooting',
                'body', 'Connection failures can result from firewall rules, routing, DNS, bind_address, incorrect ports, TLS negotiation or account host mismatches. Test each layer separately. Confirm network reachability before investigating authentication and privilege errors.'
            ),
            jsonb_build_object(
                'heading', '17. Production network security validation',
                'body', 'Verify that the database is reachable only from approved networks, that application accounts use restricted hosts, that administration requires approved access paths and that TLS is enforced where required. Document expected connections and test denied access from unauthorized networks.'
            ),
            jsonb_build_object(
                'heading', '18. DBA practical checklist',
                'body', 'Maintain an approved source-to-destination connectivity matrix. Review bind_address, account host patterns, firewall rules, private routes and connection limits. Monitor access attempts, document exceptions and periodically remove obsolete network permissions.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Data Encryption Keyring and Encryption at Rest'::text AS title,
        'mysql-data-encryption-keyring-encryption-at-rest'::text AS slug,
        'Understand MySQL encryption at rest, InnoDB tablespace encryption, keyring architecture, key management and production encryption operations.'::text AS summary,
        'advanced'::text AS difficulty,
        90::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'heading', '1. Data encryption fundamentals',
                'body', 'Database encryption protects stored information against unauthorized access to underlying storage. Encryption at rest complements authentication, authorization, operating-system security and network encryption. It does not prevent an authorized database user from reading data they are permitted to access.'
            ),
            jsonb_build_object(
                'heading', '2. Encryption at rest versus encryption in transit',
                'body', 'Encryption at rest protects data stored on disks, backups or other storage media. TLS protects data travelling between clients and the database server. Production deployments commonly require both controls because they address different exposure scenarios.'
            ),
            jsonb_build_object(
                'heading', '3. MySQL encryption architecture',
                'body', 'MySQL supports encryption capabilities for selected storage structures, including InnoDB tablespaces and redo or undo-related storage depending on version and configuration. Encryption features and supported storage types vary by MySQL release and deployment.'
            ),
            jsonb_build_object(
                'heading', '4. Understanding the keyring',
                'body', 'The MySQL keyring provides a mechanism for storing and retrieving encryption keys used by supported server features. Keyring components or plugins must be installed and configured according to the exact MySQL version and supported deployment architecture.'
            ),
            jsonb_build_object(
                'heading', '5. Keyring component and plugin differences',
                'body', 'MySQL releases may provide keyring functionality through components or plugins. Configuration syntax, component installation and supported backends differ across releases. Consult the documentation for the exact server version before changing keyring configuration.'
            ),
            jsonb_build_object(
                'heading', '6. Key management principles',
                'body', 'Encryption keys must be protected separately from encrypted data. Apply least privilege, restrict operating-system access, maintain secure backups and define key ownership. Never store production encryption keys in application repositories or ordinary deployment scripts.'
            ),
            jsonb_build_object(
                'heading', '7. InnoDB tablespace encryption',
                'body', 'InnoDB supports encryption for eligible tablespaces. A table can be created with an encryption option where supported, for example: CREATE TABLE secure_records (id BIGINT PRIMARY KEY, details VARCHAR(200)) ENCRYPTION = ''Y''; Verify syntax and tablespace support against the installed MySQL release.'
            ),
            jsonb_build_object(
                'heading', '8. Encrypting an existing table',
                'body', 'For supported InnoDB tables, encryption can be enabled with an ALTER TABLE operation such as ALTER TABLE secure_records ENCRYPTION = ''Y'';. Assess table size, available disk space, locking behavior and workload impact before executing the operation in production.'
            ),
            jsonb_build_object(
                'heading', '9. General tablespaces and encryption',
                'body', 'General tablespaces can have encryption settings where supported by the MySQL version and storage configuration. Review tablespace placement, reuse and encryption attributes before moving tables between tablespaces. Confirm that all relevant storage is covered by the intended policy.'
            ),
            jsonb_build_object(
                'heading', '10. Redo and undo log encryption',
                'body', 'MySQL versions provide encryption capabilities for selected InnoDB redo and undo storage. Settings and behavior are version-dependent. Review supported variables and documentation before enabling encryption, and ensure the keyring remains available during server recovery.'
            ),
            jsonb_build_object(
                'heading', '11. Binary log and temporary file protection',
                'body', 'Review encryption capabilities for binary logs, relay logs, temporary files and other storage separately. Encryption of InnoDB tablespaces does not automatically mean every database-related file is encrypted. Combine supported database features with operating-system or storage-layer encryption where appropriate.'
            ),
            jsonb_build_object(
                'heading', '12. Encryption key rotation',
                'body', 'Key rotation replaces or advances encryption keys according to the supported key-management design. Plan rotation carefully, monitor progress and verify that old encrypted data remains readable. Test recovery and restart behavior before introducing key changes into production.'
            ),
            jsonb_build_object(
                'heading', '13. Inspecting encryption configuration',
                'body', 'Inspect relevant settings using SHOW VARIABLES LIKE ''%encrypt%''; and review available keyring status and metadata using version-supported diagnostic interfaces. Variable names and metadata tables vary between MySQL releases, so validate the exact commands before relying on them.'
            ),
            jsonb_build_object(
                'heading', '14. Backup and key recovery dependency',
                'body', 'Encrypted database backups may depend on keys or key-management services for restoration. Protect key backups and recovery procedures independently from database backups. A backup that cannot access its required keys may be unusable.'
            ),
            jsonb_build_object(
                'heading', '15. Cloud and external key management',
                'body', 'Cloud database platforms may provide storage encryption and managed key services. Understand whether keys are provider-managed or customer-managed, what permissions are required and how key rotation, revocation and recovery affect database availability.'
            ),
            jsonb_build_object(
                'heading', '16. Encryption troubleshooting',
                'body', 'Common failures include missing keyring configuration, unavailable key services, permission errors, incompatible components and missing keys during startup or recovery. Preserve logs, avoid deleting key files and follow a tested recovery procedure.'
            ),
            jsonb_build_object(
                'heading', '17. Production encryption validation',
                'body', 'Confirm that required tablespaces and supported database files are encrypted. Verify keyring availability after restart, test backup restoration and validate key rotation. Document any storage types that require separate encryption controls.'
            ),
            jsonb_build_object(
                'heading', '18. DBA practical checklist',
                'body', 'Maintain an encryption inventory covering data files, tablespaces, logs, backups and temporary storage. Document key ownership, storage, access permissions, rotation schedules and disaster recovery procedures. Test a complete encrypted backup restoration before declaring the control production-ready.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Privilege Auditing and Access Review'::text AS title,
        'mysql-privilege-auditing-access-review'::text AS slug,
        'Learn how to audit MySQL users, privileges, role assignments, administrative access and permission changes using systematic access reviews.'::text AS summary,
        'advanced'::text AS difficulty,
        85::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'heading', '1. Privilege auditing fundamentals',
                'body', 'Privilege auditing verifies that database users have only the permissions required for their responsibilities. Regular reviews help identify excessive access, abandoned accounts, unsafe grants and privilege changes that could expose sensitive data.'
            ),
            jsonb_build_object(
                'heading', '2. Understanding MySQL privilege levels',
                'body', 'MySQL privileges can apply globally, to databases, tables, columns and routines. Global privileges affect a broad server scope, while object-level privileges can restrict access to specific database objects. Review the scope of each grant rather than considering only the privilege name.'
            ),
            jsonb_build_object(
                'heading', '3. Inventorying database accounts',
                'body', 'Start an access review by listing database identities. Use SELECT user, host, account_locked, password_expired FROM mysql.user ORDER BY user, host; where supported and authorized. Protect account inventory output because it contains sensitive security information.'
            ),
            jsonb_build_object(
                'heading', '4. Reviewing direct grants',
                'body', 'SHOW GRANTS FOR ''app_user''@''10.20.30.40''; displays grants for a specific account. Review global privileges, database grants, object grants and grant options. Repeat the review for privileged and application accounts.'
            ),
            jsonb_build_object(
                'heading', '5. Reviewing role assignments',
                'body', 'Roles simplify permission management but can create indirect access paths. Inspect role assignments with SHOW GRANTS and version-supported role metadata. Check which roles are assigned, whether they are default roles and whether nested role relationships expand effective access.'
            ),
            jsonb_build_object(
                'heading', '6. Understanding effective privileges',
                'body', 'A user can receive privileges directly and through assigned roles. Effective access therefore requires reviewing all applicable grants and active roles. Do not assume that inspecting one direct grant statement provides the complete permission picture.'
            ),
            jsonb_build_object(
                'heading', '7. Finding administrative privileges',
                'body', 'Identify accounts with powerful privileges such as SYSTEM_USER, SYSTEM_VARIABLES_ADMIN, CONNECTION_ADMIN, PROCESS, FILE and broad global privileges. Exact privilege availability depends on the MySQL version. Confirm that each privileged account has a documented operational purpose.'
            ),
            jsonb_build_object(
                'heading', '8. Auditing GRANT OPTION',
                'body', 'The GRANT OPTION privilege allows an account to grant privileges it holds within applicable rules. Review accounts with grant capability carefully because they can expand access beyond their own operational requirements. Remove unnecessary grant options through controlled privilege changes.'
            ),
            jsonb_build_object(
                'heading', '9. Detecting broad host access',
                'body', 'Review accounts using broad host patterns such as %. Compare account hosts against approved application and administration networks. Replace unnecessarily broad access with narrower host definitions after testing account matching and application connectivity.'
            ),
            jsonb_build_object(
                'heading', '10. Identifying unused and abandoned accounts',
                'body', 'Compare account inventories with application ownership, authentication logs and approved service inventories. Identify accounts that are no longer required, but do not delete them solely because they appear inactive in a short observation window. Confirm dependencies first.'
            ),
            jsonb_build_object(
                'heading', '11. Reviewing anonymous and duplicate accounts',
                'body', 'Identify anonymous accounts and multiple account identities that may cause unexpected host matching. Review the security purpose of each account. Remove or lock unnecessary identities only after confirming that no application, monitoring or administrative process depends on them.'
            ),
            jsonb_build_object(
                'heading', '12. Auditing database and object privileges',
                'body', 'Review SELECT, INSERT, UPDATE, DELETE, EXECUTE, CREATE, ALTER and DROP privileges against business responsibilities. Sensitive tables and stored routines may require more restrictive access than ordinary application objects. Pay particular attention to destructive and data-export capabilities.'
            ),
            jsonb_build_object(
                'heading', '13. Reviewing privilege changes',
                'body', 'Establish a process for recording GRANT, REVOKE, CREATE USER, ALTER USER, role assignment and account removal operations. Compare current grants with approved baselines. Use change-management records and available database audit logs to investigate unexpected permission changes.'
            ),
            jsonb_build_object(
                'heading', '14. Access review frequency and ownership',
                'body', 'Define review frequency based on risk and organizational policy. Privileged accounts may require more frequent reviews than low-risk application identities. Assign an owner to every service account and require approval for exceptions and extensions.'
            ),
            jsonb_build_object(
                'heading', '15. Automating privilege review',
                'body', 'Automated reviews can collect account inventories, grants and role assignments using approved administrative queries. Compare the results against an expected access baseline and report differences. Store audit output securely and avoid exposing credentials or sensitive account metadata.'
            ),
            jsonb_build_object(
                'heading', '16. Correcting excessive privileges',
                'body', 'Use REVOKE to remove unnecessary permissions and adjust role assignments through controlled changes. Example: REVOKE DROP ON application_db.* FROM ''app_user''@''10.20.30.40''; Validate exact grant scope and dependent application behavior before executing privilege changes in production.'
            ),
            jsonb_build_object(
                'heading', '17. Evidence and audit reporting',
                'body', 'A useful access review report records account identity, owner, purpose, host restriction, direct grants, inherited roles, privileged capabilities, last review date and approved exceptions. Retain evidence according to organizational retention and compliance requirements.'
            ),
            jsonb_build_object(
                'heading', '18. DBA practical access review checklist',
                'body', 'Inventory all users and hosts, inspect direct grants, review assigned roles, identify powerful privileges, check grant options and investigate abandoned accounts. Obtain owner approval, remediate unnecessary access, preserve evidence and schedule the next review.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Audit Logging and Security Event Monitoring'::text AS title,
        'mysql-audit-logging-security-event-monitoring'::text AS slug,
        'Understand MySQL audit logging, security event monitoring, authentication monitoring, log analysis and production audit operations.'::text AS summary,
        'advanced'::text AS difficulty,
        90::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'heading', '1. Database audit logging fundamentals',
                'body', 'Database audit logging records security-relevant activity so administrators can investigate access, authentication and changes. Audit data supports incident response, compliance and operational accountability. Logging must be designed to provide useful evidence without creating excessive overhead or exposing sensitive information.'
            ),
            jsonb_build_object(
                'heading', '2. Audit logs versus error logs',
                'body', 'The MySQL error log records server startup, shutdown, warnings, errors and other server events. An audit log focuses on activity such as connections, disconnections, account operations and SQL activity, depending on the audit implementation and configuration. These logs serve different purposes.'
            ),
            jsonb_build_object(
                'heading', '3. MySQL audit logging options',
                'body', 'Audit capabilities depend on the MySQL edition, distribution and installed plugins or components. MySQL Enterprise Audit is an established option for supported Enterprise deployments. Other distributions may provide different audit plugins or external monitoring integrations. Confirm support before designing a solution.'
            ),
            jsonb_build_object(
                'heading', '4. Audit plugin architecture',
                'body', 'An audit plugin can observe selected database events and write records to a configured destination. Event classes, filters, output formats and management interfaces vary by implementation. Review vendor documentation and test plugin compatibility with the exact server version.'
            ),
            jsonb_build_object(
                'heading', '5. Planning audit event coverage',
                'body', 'Define which events need recording: connection attempts, successful logins, failed authentication, account creation, privilege changes, role changes, administrative statements and access to sensitive objects. Balance evidence requirements with performance and storage constraints.'
            ),
            jsonb_build_object(
                'heading', '6. Connection and authentication monitoring',
                'body', 'Monitor successful and failed connections, source hosts, account identities and unusual connection patterns. Correlate authentication events with application deployment activity and approved administration windows. Repeated failures may indicate misconfiguration, credential problems or suspicious activity.'
            ),
            jsonb_build_object(
                'heading', '7. Account and privilege change monitoring',
                'body', 'Changes involving CREATE USER, ALTER USER, DROP USER, GRANT, REVOKE and role assignment deserve attention. Detect unexpected changes to privileged accounts and investigate modifications that do not match approved change records.'
            ),
            jsonb_build_object(
                'heading', '8. Monitoring administrative SQL activity',
                'body', 'Administrative statements can alter configuration, security settings, data and database availability. Establish monitoring for high-risk operations such as account changes, schema destruction and changes to server configuration. Avoid assuming that every SQL statement must be retained indefinitely.'
            ),
            jsonb_build_object(
                'heading', '9. Configuring audit filters',
                'body', 'Audit filters determine which events are collected. Build filters around business risk and compliance requirements. Overly broad collection can increase storage and processing overhead, while overly narrow filters can omit critical evidence. Validate filter behavior with controlled test events.'
            ),
            jsonb_build_object(
                'heading', '10. Audit log output and storage',
                'body', 'Audit implementations may support file-based or other output destinations. Protect log directories with restrictive operating-system permissions, sufficient capacity and controlled administrative access. Avoid placing audit records in locations where ordinary application users can modify them.'
            ),
            jsonb_build_object(
                'heading', '11. Log rotation and retention',
                'body', 'Define rotation, retention, archival and deletion policies for audit records. Monitor free disk space and confirm that rotation does not interrupt event collection. Retention should reflect security, regulatory and operational requirements rather than arbitrary unlimited storage.'
            ),
            jsonb_build_object(
                'heading', '12. Centralized audit log collection',
                'body', 'Forward relevant logs to an approved centralized logging or security monitoring platform where available. Central collection can improve correlation and protect evidence from local server compromise. Secure transport, access permissions and retention at the destination remain essential.'
            ),
            jsonb_build_object(
                'heading', '13. Security event correlation',
                'body', 'Correlate MySQL audit records with operating-system authentication, firewall events, application logs and cloud activity. A sequence of failed logins followed by a privileged session or unexpected grant may deserve investigation. Confirm context before declaring an incident.'
            ),
            jsonb_build_object(
                'heading', '14. Detecting suspicious database behavior',
                'body', 'Useful detection signals include unusual login sources, privileged access outside approved windows, unexpected account creation, repeated authentication failures, large data exports and changes to audit configuration. Tune alerts to reduce noise while preserving meaningful security signals.'
            ),
            jsonb_build_object(
                'heading', '15. Audit logging performance considerations',
                'body', 'Audit collection can increase CPU, I/O and storage use, particularly when recording high-volume SQL events. Measure overhead under realistic workload conditions. Use supported filtering and asynchronous collection capabilities where available, and monitor dropped or delayed events.'
            ),
            jsonb_build_object(
                'heading', '16. Audit log troubleshooting',
                'body', 'If records are missing, inspect plugin or component status, filter configuration, destination permissions, available disk space and server logs. Confirm that the expected event type is supported and included in the active filter. Test with a known event and verify the resulting record.'
            ),
            jsonb_build_object(
                'heading', '17. Audit evidence and incident response',
                'body', 'Preserve relevant records during investigations and document collection time, source system and evidence handling. Restrict changes to retained logs and follow organizational incident procedures. Do not modify original evidence while performing analysis.'
            ),
            jsonb_build_object(
                'heading', '18. DBA practical audit monitoring checklist',
                'body', 'Document audit requirements, supported implementation, event coverage, filters, destinations, retention and alert ownership. Test account and privilege events, monitor collection health, review suspicious activity and periodically validate that audit records remain complete and accessible.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Security Hardening and CIS-Style Configuration'::text AS title,
        'mysql-security-hardening-cis-style-configuration'::text AS slug,
        'Learn how to harden MySQL production instances using secure configuration, least privilege, authentication controls, network restrictions and security baselines.'::text AS summary,
        'advanced'::text AS difficulty,
        95::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'heading', '1. Security hardening fundamentals',
                'body', 'Security hardening reduces the attack surface of a MySQL deployment by removing unnecessary exposure, enforcing secure defaults and applying controlled access. A hardening baseline should be version-aware, tested and aligned with business and regulatory requirements.'
            ),
            jsonb_build_object(
                'heading', '2. Understanding CIS-style benchmarks',
                'body', 'CIS-style security benchmarks provide structured configuration recommendations. Treat each recommendation as a control to assess rather than blindly applying every setting. Confirm applicability to the installed MySQL version, deployment architecture and operational requirements.'
            ),
            jsonb_build_object(
                'heading', '3. Establishing a secure installation baseline',
                'body', 'Use supported installation packages, trusted repositories and approved configuration templates. Record the MySQL version, operating-system baseline, enabled components, network listeners and administrative accounts. Remove unnecessary example databases and unused accounts after validating dependencies.'
            ),
            jsonb_build_object(
                'heading', '4. Administrative account protection',
                'body', 'Restrict administrative identities to approved operators and controlled source hosts. Avoid routine application use of highly privileged accounts. Use named administrative accounts, strong authentication and documented emergency access procedures.'
            ),
            jsonb_build_object(
                'heading', '5. Applying least privilege',
                'body', 'Grant only the privileges required for each workload. Prefer scoped database and object grants over broad global permissions. Separate application runtime, deployment, backup, monitoring and administration identities where practical.'
            ),
            jsonb_build_object(
                'heading', '6. Password and authentication controls',
                'body', 'Use supported strong authentication methods and password policies appropriate to the MySQL release. Review password expiration, account locking and failed-login controls. Where supported, consider multifactor authentication for privileged access and protect secrets through an approved secret manager.'
            ),
            jsonb_build_object(
                'heading', '7. Network exposure reduction',
                'body', 'Bind MySQL to intended interfaces and restrict inbound access through host and network firewalls. Use private network paths for application and administrative traffic. Do not expose port 3306 broadly or rely on changing the default port as a primary security measure.'
            ),
            jsonb_build_object(
                'heading', '8. Enforcing encrypted connections',
                'body', 'Require TLS for sensitive application and administrative connections. Configure trusted certificates and validate server identity where supported by clients. Test certificate renewal and connection behavior before enforcing changes across production workloads.'
            ),
            jsonb_build_object(
                'heading', '9. Secure file and directory permissions',
                'body', 'Protect the MySQL data directory, configuration files, logs, certificates, private keys and backup locations with restrictive operating-system permissions. Ensure that only authorized service and administrative accounts can access sensitive files.'
            ),
            jsonb_build_object(
                'heading', '10. Reviewing dangerous server capabilities',
                'body', 'Review features and privileges that permit file access, administrative changes or broad server visibility. Examples include FILE, SUPER on older releases and powerful dynamic privileges on newer releases. Remove unnecessary capabilities after dependency testing.'
            ),
            jsonb_build_object(
                'heading', '11. Secure configuration management',
                'body', 'Maintain approved configuration files under controlled change management. Restrict who can edit them, validate changes before deployment and record configuration drift. Avoid storing plaintext credentials in shared configuration repositories.'
            ),
            jsonb_build_object(
                'heading', '12. Logging and security monitoring baseline',
                'body', 'Enable appropriate error and audit logging based on supported capabilities. Monitor authentication failures, account changes, privilege grants, unexpected administrative activity and changes to security configuration. Protect logs from unauthorized modification.'
            ),
            jsonb_build_object(
                'heading', '13. Restricting database metadata access',
                'body', 'Review who can inspect process information, system metadata, performance data and sensitive schemas. Grant monitoring permissions deliberately. Metadata visibility can reveal account names, workload patterns, SQL text and infrastructure details.'
            ),
            jsonb_build_object(
                'heading', '14. Backup and recovery security',
                'body', 'Protect backups with access controls and encryption. Restrict backup identities to required operations and secure encryption keys separately. Test restoration using controlled credentials and ensure backup files cannot be accessed by unauthorized users.'
            ),
            jsonb_build_object(
                'heading', '15. Patch and vulnerability management',
                'body', 'Track MySQL security advisories and supported release updates. Test patches in non-production environments, assess plugin compatibility and plan controlled deployment windows. Record exceptions and define remediation dates for unresolved vulnerabilities.'
            ),
            jsonb_build_object(
                'heading', '16. Hardening validation and evidence',
                'body', 'Use approved configuration checks, SQL reviews and operating-system validation to assess the baseline. Capture evidence of account restrictions, TLS enforcement, file permissions, logging and network controls. Document controls that are not applicable or require exceptions.'
            ),
            jsonb_build_object(
                'heading', '17. Avoiding hardening-related outages',
                'body', 'Security changes can disrupt authentication, replication, backups, monitoring and applications. Test changes in a representative environment, confirm dependencies, prepare rollback procedures and monitor service health after implementation.'
            ),
            jsonb_build_object(
                'heading', '18. Production hardening checklist',
                'body', 'Maintain a version-specific baseline covering accounts, privileges, authentication, TLS, network exposure, file permissions, logging, backups and patching. Assign control owners, review exceptions, validate evidence and reassess the baseline after major upgrades.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Security Troubleshooting and Incident Response'::text AS title,
        'mysql-security-troubleshooting-incident-response'::text AS slug,
        'Learn to investigate MySQL security incidents, authentication failures, privilege abuse, suspicious sessions and database access violations.'::text AS summary,
        'advanced'::text AS difficulty,
        100::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'heading', '1. Security incident response fundamentals',
                'body', 'A database security incident may involve unauthorized access, compromised credentials, privilege escalation, suspicious data access or malicious configuration changes. The DBA should follow the organization incident response process, preserve evidence and coordinate with security and infrastructure teams.'
            ),
            jsonb_build_object(
                'heading', '2. Initial incident assessment',
                'body', 'Establish what was reported, which database systems are affected, the suspected time window and the business impact. Determine whether the issue is an authentication failure, an access-control problem, suspicious activity or an availability event. Avoid making unverified assumptions about the cause.'
            ),
            jsonb_build_object(
                'heading', '3. Investigating authentication failures',
                'body', 'Review MySQL error logs, available audit records and relevant client error messages. Check account names, host restrictions, authentication methods, password status, account locking and TLS requirements. Correlate failures with application deployment or credential rotation activity.'
            ),
            jsonb_build_object(
                'heading', '4. Investigating suspicious accounts',
                'body', 'Review account creation and modification records, then inspect current identities with SELECT user, host, account_locked, password_expired FROM mysql.user; where supported and authorized. Compare unexpected accounts against approved ownership and change records.'
            ),
            jsonb_build_object(
                'heading', '5. Investigating privilege escalation',
                'body', 'Inspect SHOW GRANTS FOR ''account_name''@''host_name''; and review assigned roles and grant options. Look for unexpected global privileges, administrative capabilities or permissions on sensitive objects. Compare the current state with a trusted access baseline.'
            ),
            jsonb_build_object(
                'heading', '6. Reviewing active database sessions',
                'body', 'Use SHOW FULL PROCESSLIST; when authorized to inspect active sessions. Review account identities, client hosts, connection times and current statements. Process-list visibility is privilege-dependent, and SQL text may contain sensitive information.'
            ),
            jsonb_build_object(
                'heading', '7. Identifying suspicious network sources',
                'body', 'Compare observed client hosts and addresses with approved application and administration networks. Correlate unexpected sources with firewall logs, VPN records and cloud network telemetry. Do not assume that a familiar hostname proves that a connection is legitimate.'
            ),
            jsonb_build_object(
                'heading', '8. Preserving evidence',
                'body', 'Preserve relevant error logs, audit records, account information and incident timestamps using approved evidence-handling procedures. Record the collection source and time. Protect original evidence from modification and follow retention requirements.'
            ),
            jsonb_build_object(
                'heading', '9. Containing a compromised account',
                'body', 'When authorized by the incident commander or security process, containment may include locking an affected account with ALTER USER ''account_name''@''host_name'' ACCOUNT LOCK;. Assess application impact and confirm that alternative legitimate access remains available before making production changes.'
            ),
            jsonb_build_object(
                'heading', '10. Credential rotation and recovery',
                'body', 'Rotate compromised credentials through an approved secret-management process. Update dependent applications and connection pools in a controlled sequence. Confirm that old credentials no longer work and that legitimate services can authenticate with the replacement credentials.'
            ),
            jsonb_build_object(
                'heading', '11. Investigating unauthorized data access',
                'body', 'Review available audit records, application logs and database activity to identify affected objects and operations. Determine whether data was read, changed, exported or deleted. Establish the scope with evidence and avoid claiming data exposure without sufficient support.'
            ),
            jsonb_build_object(
                'heading', '12. Responding to suspicious privilege changes',
                'body', 'Validate unexpected GRANT, REVOKE, role assignment and account changes against approved change records. Restore authorized access using reviewed statements and preserve evidence of the original state. Do not blindly reverse every change because legitimate emergency changes may be involved.'
            ),
            jsonb_build_object(
                'heading', '13. Investigating TLS and certificate failures',
                'body', 'Check certificate validity, issuer trust, hostname matching, TLS protocol compatibility and private-key permissions. Compare client and server error messages. Determine whether the issue is a configuration failure or a possible certificate compromise before changing trust settings.'
            ),
            jsonb_build_object(
                'heading', '14. Detecting audit logging gaps',
                'body', 'Verify audit plugin or component health, active filters, output permissions, available disk space and log forwarding. Identify periods where events may not have been collected. Document evidence gaps and avoid treating missing logs as proof that no activity occurred.'
            ),
            jsonb_build_object(
                'heading', '15. Recovery and service restoration',
                'body', 'Restore secure service only after the incident response owner approves the recovery approach. Validate account integrity, privileges, configuration, TLS, application connectivity and monitoring. If data integrity is affected, follow the approved backup and recovery procedure.'
            ),
            jsonb_build_object(
                'heading', '16. Post-incident root cause analysis',
                'body', 'Identify the initiating weakness, contributing control failures and affected assets. Distinguish confirmed facts from hypotheses. Document the timeline, impact, containment, recovery and corrective actions with assigned owners and target dates.'
            ),
            jsonb_build_object(
                'heading', '17. Preventing recurrence',
                'body', 'Improve least-privilege access, credential management, network restrictions, patching, audit coverage and alerting based on the findings. Test corrective controls and verify that monitoring can detect similar activity in the future.'
            ),
            jsonb_build_object(
                'heading', '18. DBA incident response checklist',
                'body', 'Assess impact, notify the correct teams, preserve evidence, investigate accounts and sessions, validate privileges, contain compromised access with authorization, rotate credentials, restore service safely and complete a documented root cause review.'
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
      AND lm.title = 'Users, Roles and Security'
    LIMIT 1
),
lesson_data AS (
    SELECT
        module_id,
        'MySQL Production Security Architecture and Best Practices'::text AS title,
        'mysql-production-security-architecture-best-practices'::text AS slug,
        'Learn how to design, operate and continuously validate a secure MySQL production environment using layered security controls and DBA governance.'::text AS summary,
        'advanced'::text AS difficulty,
        110::integer AS estimated_minutes,
        jsonb_build_array(
            jsonb_build_object(
                'heading', '1. Production database security architecture',
                'body', 'A secure production MySQL architecture uses multiple independent controls. These include identity management, least-privilege authorization, network segmentation, TLS, encryption at rest, secure operating-system configuration, audit logging, backup protection and continuous monitoring.'
            ),
            jsonb_build_object(
                'heading', '2. Defense in depth',
                'body', 'Defense in depth assumes that no single security control is sufficient. If a network boundary fails, authentication and authorization should still restrict access. If credentials are compromised, host restrictions, monitoring and limited privileges can reduce the impact.'
            ),
            jsonb_build_object(
                'heading', '3. Identity and account architecture',
                'body', 'Separate application, administration, deployment, monitoring, backup and replication identities where appropriate. Assign ownership to each account, restrict connection hosts and use approved authentication methods. Avoid shared administrative credentials and uncontrolled permanent access.'
            ),
            jsonb_build_object(
                'heading', '4. Role-based access control design',
                'body', 'Create roles that represent operational responsibilities, such as application read access, application write access, monitoring and database administration. Grant permissions to roles and assign roles to users. Review inherited and default roles to understand effective access.'
            ),
            jsonb_build_object(
                'heading', '5. Privileged access management',
                'body', 'Protect highly privileged accounts with strong authentication, controlled administration paths and monitoring. Use time-limited or just-in-time access where supported by the surrounding identity platform. Maintain a documented emergency access process and review its use.'
            ),
            jsonb_build_object(
                'heading', '6. Secure application connectivity',
                'body', 'Applications should connect through approved private network paths and use dedicated accounts with narrowly scoped privileges. Enforce TLS and certificate validation where supported. Store credentials in approved secret-management systems rather than source code or ordinary configuration repositories.'
            ),
            jsonb_build_object(
                'heading', '7. Network segmentation and perimeter controls',
                'body', 'Place production database servers in protected network zones. Allow only approved application, administration, monitoring and replication traffic. Review firewall rules and routes regularly, and avoid direct public exposure of database listeners.'
            ),
            jsonb_build_object(
                'heading', '8. Encryption and key management architecture',
                'body', 'Use TLS for network traffic and appropriate encryption-at-rest controls for database files, backups and storage. Protect encryption keys separately from encrypted data. Document key ownership, rotation, recovery and dependencies on external key-management services.'
            ),
            jsonb_build_object(
                'heading', '9. Secure backup and recovery architecture',
                'body', 'Backups should be encrypted where required, access-controlled, monitored and stored separately from the production database failure domain. Protect backup credentials and encryption keys. Test restoration regularly, including recovery when key-management systems or primary infrastructure are unavailable.'
            ),
            jsonb_build_object(
                'heading', '10. High availability and replication security',
                'body', 'Replication and high-availability components require dedicated identities, restricted network paths and protected credentials. Review replication privileges and TLS configuration. Ensure that failover procedures preserve account security, audit coverage and approved network restrictions.'
            ),
            jsonb_build_object(
                'heading', '11. Auditing and security observability',
                'body', 'Define security events that must be recorded, including authentication, account lifecycle, privilege changes and sensitive administrative operations. Centralize logs where practical, protect evidence and monitor collection health. Correlate database events with infrastructure and application telemetry.'
            ),
            jsonb_build_object(
                'heading', '12. Vulnerability and patch management',
                'body', 'Maintain an inventory of MySQL versions, operating systems, plugins and dependencies. Track security advisories and apply supported patches through tested change processes. Prioritize exposed and high-risk systems, document exceptions and establish remediation deadlines.'
            ),
            jsonb_build_object(
                'heading', '13. Configuration and change governance',
                'body', 'Maintain a reviewed production configuration baseline and a record of approved changes. Validate security-sensitive changes in a representative environment. Monitor configuration drift and retain rollback procedures for changes affecting authentication, networking, encryption or logging.'
            ),
            jsonb_build_object(
                'heading', '14. Data classification and access governance',
                'body', 'Classify data according to sensitivity and business requirements. Apply stronger access restrictions to sensitive schemas and records. Review data export capabilities, retention requirements and access by service accounts. Coordinate database controls with organizational privacy and compliance policies.'
            ),
            jsonb_build_object(
                'heading', '15. Security capacity and availability planning',
                'body', 'Security controls must remain operational under peak workload. Plan capacity for audit logs, encrypted storage, backups and monitoring. Test the impact of logging and encryption under realistic workloads. Ensure that log growth or external key-service outages do not unexpectedly exhaust resources or prevent recovery.'
            ),
            jsonb_build_object(
                'heading', '16. Periodic production security assessment',
                'body', 'Conduct recurring reviews of accounts, roles, privileges, host restrictions, TLS, encryption, firewall rules, audit events and patch levels. Compare actual configuration with the approved baseline and track corrective actions to closure.'
            ),
            jsonb_build_object(
                'heading', '17. Production security runbook and ownership',
                'body', 'Maintain runbooks for account provisioning, access review, certificate renewal, key rotation, audit investigation, patching and incident response. Define the DBA, application, infrastructure and security responsibilities. Include escalation contacts and tested recovery procedures.'
            ),
            jsonb_build_object(
                'heading', '18. Final production DBA security checklist',
                'body', 'Verify least-privilege identities, restricted administrative access, private network exposure, TLS validation, encryption at rest, protected keys, secure backups, replication controls, audit monitoring, patch compliance and tested incident response. Record evidence, assign owners and repeat the assessment after major infrastructure or application changes.'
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
