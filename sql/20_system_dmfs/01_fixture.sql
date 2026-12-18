-- Synthetic fixture only. Confirm account, owner role and future grants before use.
-- Never run against an employer account. Do not replace an existing table.
USE ROLE SYSADMIN;
USE SECONDARY ROLES NONE;
USE WAREHOUSE GOVERNANCE_LAB_WH;
ALTER SESSION SET QUERY_TAG = 'LAB20_SYSTEM_DMFS';

SHOW FUTURE GRANTS IN DATABASE LAB_MEMBER_DB;
CREATE SCHEMA IF NOT EXISTS LAB_MEMBER_DB.DQ_LAB;
SHOW GRANTS ON SCHEMA LAB_MEMBER_DB.DQ_LAB;
SHOW FUTURE GRANTS IN SCHEMA LAB_MEMBER_DB.DQ_LAB;
-- Stop if consumer access would be inherited or granted automatically.

USE SCHEMA LAB_MEMBER_DB.DQ_LAB;
CREATE TABLE MEMBER_ELIGIBILITY_DQ (
    RECORD_ID NUMBER,
    MEMBER_ID NUMBER,
    PLAN_ID VARCHAR,
    ELIGIBILITY_STATUS VARCHAR,
    UPDATED_AT TIMESTAMP_NTZ
)
COMMENT = 'Synthetic data quality validation fixture';

-- Run once on the newly created empty table; do not reseed an existing table.
INSERT INTO MEMBER_ELIGIBILITY_DQ
SELECT COLUMN1, COLUMN2, COLUMN3, COLUMN4,
       CURRENT_TIMESTAMP()::TIMESTAMP_NTZ
FROM VALUES
    (1, 101, 'PLAN_A', 'ACTIVE'),
    (2, 102, 'PLAN_B', 'ACTIVE'),
    (3, 103, 'PLAN_A', 'ACTIVE'),
    (4, 103, 'PLAN_A', 'ACTIVE'),
    (5, 103, NULL,     'ACTIVE'),
    (6, 104, NULL,     'INACTIVE'),
    (7, 105, 'PLAN_B', ''),
    (8, 106, 'PLAN_B', NULL);

SHOW GRANTS ON TABLE MEMBER_ELIGIBILITY_DQ;
