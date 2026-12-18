/*
DEFERRED EXAMPLES — UNVALIDATED, DO NOT EXECUTE AS A SCRIPT.
Session 31: trial UI lacks Business Ontology. Check current documentation,
availability, privileges, account/scope and authorized synthetic roles.
All statements are intentionally commented. No live PASS implied.

USE ROLE SECURITYADMIN;
CREATE ROLE IF NOT EXISTS LAB_ONTOLOGY_ADMIN;
CREATE ROLE IF NOT EXISTS LAB_CLAIMS_ONTOLOGY_STEWARD;
CREATE ROLE IF NOT EXISTS LAB_CLAIMS_ONTOLOGY_CONTRIBUTOR;
CREATE ROLE IF NOT EXISTS LAB_ONTOLOGY_READER;
GRANT ROLE LAB_ONTOLOGY_ADMIN TO ROLE SYSADMIN;
GRANT ROLE LAB_CLAIMS_ONTOLOGY_STEWARD TO ROLE SYSADMIN;
GRANT ROLE LAB_CLAIMS_ONTOLOGY_CONTRIBUTOR TO ROLE SYSADMIN;
GRANT ROLE LAB_ONTOLOGY_READER TO ROLE SYSADMIN;

USE ROLE ACCOUNTADMIN;
GRANT CREATE ONTOLOGY DOMAIN ON ACCOUNT TO ROLE LAB_ONTOLOGY_ADMIN;

USE ROLE LAB_ONTOLOGY_ADMIN;
USE SECONDARY ROLES NONE;
CREATE ONTOLOGY DOMAIN LAB_HEALTHCARE;
CREATE ONTOLOGY DOMAIN LAB_CLAIMS;
CREATE ONTOLOGY DOMAIN LAB_MEMBER;
CREATE ONTOLOGY DOMAIN LAB_PROVIDER;

-- Above are candidate top-level examples, not a nested hierarchy.
-- Verify documented parent-domain creation before attempting subdomains.

USE ROLE ACCOUNTADMIN;
GRANT MODIFY ON ONTOLOGY DOMAIN LAB_CLAIMS
    TO ROLE LAB_CLAIMS_ONTOLOGY_STEWARD;
GRANT SUGGEST ON ONTOLOGY DOMAIN LAB_CLAIMS
    TO ROLE LAB_CLAIMS_ONTOLOGY_CONTRIBUTOR;
GRANT READ ON ONTOLOGY DOMAIN LAB_CLAIMS TO ROLE LAB_ONTOLOGY_READER;
GRANT READ ON ONTOLOGY DOMAIN LAB_MEMBER TO ROLE LAB_ONTOLOGY_READER;
GRANT READ ON ONTOLOGY DOMAIN LAB_PROVIDER TO ROLE LAB_ONTOLOGY_READER;

-- Proposed direct-grant evaluator. Verify SHOW syntax and output columns.
-- Only evaluate after authorized complete inventory collection.
SHOW GRANTS ON ONTOLOGY DOMAIN LAB_CLAIMS
->> WITH expected AS (
    SELECT column1 AS role_name, column2 AS privilege
    FROM VALUES
        ('LAB_ONTOLOGY_ADMIN', 'OWNERSHIP'),
        ('LAB_CLAIMS_ONTOLOGY_STEWARD', 'MODIFY'),
        ('LAB_CLAIMS_ONTOLOGY_CONTRIBUTOR', 'SUGGEST'),
        ('LAB_ONTOLOGY_READER', 'READ')
),
actual AS (
    SELECT DISTINCT UPPER("grantee_name") AS role_name,
        UPPER("privilege") AS privilege
    FROM $1
)
SELECT 'ONT-001' AS control_id, 'LAB_CLAIMS' AS domain_name,
    e.role_name, e.privilege AS expected_privilege,
    IFF(a.role_name IS NULL, 'FAIL', 'PASS') AS status
FROM expected e
LEFT JOIN actual a
    ON e.role_name = a.role_name AND e.privilege = a.privilege;

-- Above only verifies expected direct grant presence, not effective privilege,
-- grant options, unexpected grants or role inheritance. Collection failure
-- or insufficient visibility means UNKNOWN, not FAIL or PASS.

USE ROLE LAB_ONTOLOGY_READER;
USE SECONDARY ROLES NONE;
SHOW TABLES IN SCHEMA LAB_CLAIMS_DB.CORE;
-- Inspect actual permissions and attempt SELECT on a known synthetic claims
-- table; verify denial is authorization-related, not a missing object.
-- No physical data grants are intended for ontology-only roles.
-- Actual read/suggest/approve and cross-domain denial tests deferred.
*/
