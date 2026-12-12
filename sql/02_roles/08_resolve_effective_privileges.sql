USE ROLE ACCOUNTADMIN;

USE SECONDARY ROLES NONE;

USE WAREHOUSE GOVERNANCE_LAB_WH;

-- Account Usage may lag; compare SHOW evidence. Scoped role closure, not full session authorization.

WITH RECURSIVE edges AS (
    SELECT
        DISTINCT GRANTEE_NAME parent_role,
        GRANTED_TO parent_type,
        NAME child_role,
        GRANTED_ON child_type
    FROM
        SNOWFLAKE.ACCOUNT_USAGE.GRANTS_TO_ROLES
    WHERE
        DELETED_ON IS NULL
        AND GRANTED_ON IN ('ROLE', 'DATABASE_ROLE')
        AND GRANTED_TO IN ('ROLE', 'DATABASE_ROLE')
),
closure(
    root_role,
    inherited_role,
    role_type,
    depth,
    role_path
) AS (
    SELECT
        column1 :: VARCHAR,
        column1 :: VARCHAR,
        'ROLE' :: VARCHAR,
        0,
        column1 :: VARCHAR
    FROM
    VALUES
        ('LAB_FR_CLAIMS_ANALYST'),
('LAB_FR_MEMBER_ANALYST'),
('LAB_FR_ENTERPRISE_ANALYST')
    UNION
    ALL
    SELECT
        c.root_role,
        e.child_role,
        e.child_type,
        c.depth + 1,
        c.role_path || ' -> ' || e.child_role
    FROM
        closure c
        JOIN edges e ON c.inherited_role = e.parent_role
        AND c.role_type = e.parent_type
    WHERE
        c.depth < 20
)
SELECT
    *
FROM
    closure
ORDER BY
    root_role,
    depth,
    inherited_role;

WITH RECURSIVE edges AS (
    SELECT
        DISTINCT GRANTEE_NAME parent_role,
        GRANTED_TO parent_type,
        NAME child_role,
        GRANTED_ON child_type
    FROM
        SNOWFLAKE.ACCOUNT_USAGE.GRANTS_TO_ROLES
    WHERE
        DELETED_ON IS NULL
        AND GRANTED_ON IN ('ROLE', 'DATABASE_ROLE')
        AND GRANTED_TO IN ('ROLE', 'DATABASE_ROLE')
),
closure(
    root_role,
    inherited_role,
    role_type,
    depth,
    role_path
) AS (
    SELECT
        column1 :: VARCHAR,
        column1 :: VARCHAR,
        'ROLE' :: VARCHAR,
        0,
        column1 :: VARCHAR
    FROM
    VALUES
        ('LAB_FR_CLAIMS_ANALYST'),
('LAB_FR_MEMBER_ANALYST'),
('LAB_FR_ENTERPRISE_ANALYST')
    UNION
    ALL
    SELECT
        c.root_role,
        e.child_role,
        e.child_type,
        c.depth + 1,
        c.role_path || ' -> ' || e.child_role
    FROM
        closure c
        JOIN edges e ON c.inherited_role = e.parent_role
        AND c.role_type = e.parent_type
    WHERE
        c.depth < 20
)
SELECT
    c.root_role,
    c.inherited_role AS privilege_source,
    c.depth,
    g.privilege,
    g.granted_on,
    g.name,
    g.grant_option,
    c.role_path
FROM
    closure c
    JOIN SNOWFLAKE.ACCOUNT_USAGE.GRANTS_TO_ROLES g ON c.inherited_role = g.grantee_name
    AND c.role_type = g.granted_to
WHERE
    g.deleted_on IS NULL
    AND g.granted_on NOT IN ('ROLE', 'DATABASE_ROLE');

WITH RECURSIVE edges AS (
    SELECT
        DISTINCT GRANTEE_NAME parent_role,
        GRANTED_TO parent_type,
        NAME child_role,
        GRANTED_ON child_type
    FROM
        SNOWFLAKE.ACCOUNT_USAGE.GRANTS_TO_ROLES
    WHERE
        DELETED_ON IS NULL
        AND GRANTED_ON IN ('ROLE', 'DATABASE_ROLE')
        AND GRANTED_TO IN ('ROLE', 'DATABASE_ROLE')
),
closure(
    root_role,
    inherited_role,
    role_type,
    depth,
    role_path
) AS (
    SELECT
        column1 :: VARCHAR,
        column1 :: VARCHAR,
        'ROLE' :: VARCHAR,
        0,
        column1 :: VARCHAR
    FROM
    VALUES
        ('LAB_FR_CLAIMS_ANALYST'),
('LAB_FR_MEMBER_ANALYST'),
('LAB_FR_ENTERPRISE_ANALYST')
    UNION
    ALL
    SELECT
        c.root_role,
        e.child_role,
        e.child_type,
        c.depth + 1,
        c.role_path || ' -> ' || e.child_role
    FROM
        closure c
        JOIN edges e ON c.inherited_role = e.parent_role
        AND c.role_type = e.parent_type
    WHERE
        c.depth < 20
)
SELECT
    c.*
FROM
    closure c
    JOIN edges e ON c.inherited_role = e.parent_role
    AND c.role_type = e.parent_type
WHERE
    c.depth = 20;

-- nonempty means truncated traversal
