USE ROLE ACCOUNTADMIN;

USE SECONDARY ROLES NONE;

SHOW SCHEMAS IN DATABASE LAB_CLAIMS_DB ->> WITH E AS (
    SELECT
        *
    FROM
        $ 1
    WHERE
        "name" = 'MANAGED_LAB'
)
SELECT
    'RBAC-004' CONTROL_ID,
    CASE
        WHEN COUNT(*) = 0 THEN 'UNKNOWN'
        WHEN COUNT_IF("options" ILIKE '%MANAGED ACCESS%') = 1 THEN 'PASS'
        ELSE 'FAIL'
    END STATUS
FROM
    E
UNION
ALL
SELECT
    'RBAC-005',
    CASE
        WHEN COUNT(*) = 0 THEN 'UNKNOWN'
        WHEN COUNT_IF("owner" = 'LAB_MA_ACCESS_ADMIN') = 1 THEN 'PASS'
        ELSE 'FAIL'
    END
FROM
    E;

SHOW FUTURE GRANTS IN SCHEMA LAB_CLAIMS_DB.MANAGED_LAB ->>
SELECT
    'RBAC-006' CONTROL_ID,
    CASE
        WHEN COUNT_IF(
            "privilege" = 'SELECT'
            AND "grant_on" = 'TABLE'
            AND "grant_to" = 'DATABASE_ROLE'
            AND "grantee_name" = 'LAB_CLAIMS_DB.FG_SCHEMA_READ'
        ) > 0 THEN 'PASS'
        ELSE 'FAIL'
    END STATUS
FROM
    $ 1;

SHOW GRANTS TO DATABASE ROLE LAB_CLAIMS_DB.FG_SCHEMA_READ ->> WITH A AS (
    SELECT
        "name" OBJECT_NAME
    FROM
        $ 1
    WHERE
        "privilege" = 'SELECT'
        AND "granted_on" = 'TABLE'
),
E AS (
    SELECT
        TABLE_CATALOG || '.' || TABLE_SCHEMA || '.' || TABLE_NAME OBJECT_NAME
    FROM
        LAB_CLAIMS_DB.INFORMATION_SCHEMA.TABLES
    WHERE
        TABLE_SCHEMA = 'MANAGED_LAB'
        AND TABLE_TYPE = 'BASE TABLE'
)
SELECT
    'RBAC-007' CONTROL_ID,
    E.OBJECT_NAME,
    IFF(A.OBJECT_NAME IS NOT NULL, 'PASS', 'FAIL') STATUS
FROM
    E
    LEFT JOIN A ON E.OBJECT_NAME = A.OBJECT_NAME;

SHOW GRANTS ON TABLE LAB_CLAIMS_DB.MANAGED_LAB.CLAIMS_TEST ->>
SELECT
    'RBAC-008' CONTROL_ID,
    CASE
        WHEN COUNT(*) = 0 THEN 'UNKNOWN'
        WHEN COUNT_IF(
            "privilege" = 'SELECT'
            AND NOT (
                (
                    "granted_to" = 'ROLE'
                    AND "grantee_name" = 'LAB_MA_CONSUMER'
                )
                OR (
                    "granted_to" = 'DATABASE_ROLE'
                    AND "grantee_name" = 'LAB_CLAIMS_DB.FG_SCHEMA_READ'
                )
            )
        ) > 0 THEN 'FAIL'
        ELSE 'PASS'
    END STATUS
FROM
    $ 1;

-- Empty RBAC-007 inventory or failed collection must be treated as UNKNOWN externally.
