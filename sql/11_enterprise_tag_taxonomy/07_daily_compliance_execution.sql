-- Session 11 optional extension: daily TAG-004 snapshot execution.
-- Prerequisite: successfully deploy and validate 06_account_wide_compliance.sql.
-- Lab bootstrap uses ACCOUNTADMIN; do not use it as a production task owner.
-- Run the deployment section first. Operational examples are commented out.
-- Official references:
-- https://docs.snowflake.com/en/sql-reference/sql/create-task
-- https://docs.snowflake.com/en/developer-guide/snowflake-scripting/transactions
-- https://docs.snowflake.com/en/sql-reference/functions/task_history

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE GOVERNANCE_LAB_WH;
USE SCHEMA LAB_GOVERNANCE_DB.COMPLIANCE;

-- 1. Durable run and finding history. Standard table keys are informational.
CREATE TABLE IF NOT EXISTS COMPLIANCE_RUNS (
    RUN_ID VARCHAR NOT NULL PRIMARY KEY,
    STARTED_AT TIMESTAMP_LTZ NOT NULL,
    COMPLETED_AT TIMESTAMP_LTZ,
    RUN_STATUS VARCHAR NOT NULL,
    TRIGGER_TYPE VARCHAR NOT NULL,
    CONTROL_COUNT NUMBER NOT NULL,
    RESULT_COUNT NUMBER,
    ERROR_MESSAGE VARCHAR
);

CREATE TABLE IF NOT EXISTS COMPLIANCE_RESULTS (
    RUN_ID VARCHAR NOT NULL,
    CONTROL_ID VARCHAR NOT NULL,
    CONTROL_VERSION VARCHAR NOT NULL,
    ASSET_ID VARCHAR,
    ASSET_NAME VARCHAR,
    DOMAIN VARCHAR,
    STATUS VARCHAR NOT NULL,
    EXPECTED_VALUE VARCHAR,
    OBSERVED_VALUE VARCHAR,
    EVIDENCE_SOURCE VARCHAR,
    EVIDENCE_AS_OF TIMESTAMP_LTZ,
    EVALUATED_AT TIMESTAMP_LTZ,
    REASON VARCHAR,
    EXCEPTION_ID VARCHAR,
    REMEDIATION_GUIDANCE VARCHAR,
    TAG_ID NUMBER,
    TAG_NAME VARCHAR
);

-- 2. One run ID per invocation. Register the run in a separate transaction
-- so that failure remains observable even when the findings roll back.
-- Invoke outside a caller-managed transaction.
CREATE OR REPLACE PROCEDURE RUN_COMPLIANCE(TRIGGER_TYPE VARCHAR)
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS OWNER
AS
$$
DECLARE
    V_RUN_ID VARCHAR DEFAULT UUID_STRING();
    V_RESULT_COUNT NUMBER DEFAULT 0;
    V_ERROR VARCHAR;
BEGIN
    BEGIN TRANSACTION;

    INSERT INTO LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RUNS (
        RUN_ID, STARTED_AT, RUN_STATUS, TRIGGER_TYPE, CONTROL_COUNT
    )
    VALUES (
        :V_RUN_ID, CURRENT_TIMESTAMP(), 'RUNNING', :TRIGGER_TYPE, 1
    );

    COMMIT;

    BEGIN
        BEGIN TRANSACTION;

        INSERT INTO LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RESULTS (
            RUN_ID,
            CONTROL_ID,
            CONTROL_VERSION,
            ASSET_ID,
            ASSET_NAME,
            DOMAIN,
            STATUS,
            EXPECTED_VALUE,
            OBSERVED_VALUE,
            EVIDENCE_SOURCE,
            EVIDENCE_AS_OF,
            EVALUATED_AT,
            REASON,
            EXCEPTION_ID,
            REMEDIATION_GUIDANCE,
            TAG_ID,
            TAG_NAME
        )
        SELECT
            :V_RUN_ID,
            CONTROL_ID,
            CONTROL_VERSION,
            ASSET_ID,
            ASSET_NAME,
            BUSINESS_DOMAIN,
            STATUS,
            EXPECTED_VALUE,
            OBSERVED_VALUE,
            EVIDENCE_SOURCE,
            EVIDENCE_AS_OF,
            EVALUATED_AT,
            REASON,
            EXCEPTION_ID,
            REMEDIATION_GUIDANCE,
            TAG_ID,
            TAG_NAME
        FROM LAB_GOVERNANCE_DB.COMPLIANCE.TAG_ALLOWED_VALUES_V;

        V_RESULT_COUNT := SQLROWCOUNT;

        UPDATE LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RUNS
        SET
            RUN_STATUS = 'SUCCEEDED',
            COMPLETED_AT = CURRENT_TIMESTAMP(),
            RESULT_COUNT = :V_RESULT_COUNT
        WHERE RUN_ID = :V_RUN_ID;

        COMMIT;
    EXCEPTION
        WHEN OTHER THEN
            V_ERROR := SQLERRM;
            ROLLBACK;

            BEGIN TRANSACTION;

            UPDATE LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RUNS
            SET
                RUN_STATUS = 'FAILED',
                COMPLETED_AT = CURRENT_TIMESTAMP(),
                ERROR_MESSAGE = :V_ERROR
            WHERE RUN_ID = :V_RUN_ID;

            COMMIT;

            -- Propagate the error so native Task History also records failure.
            RAISE;
    END;

    RETURN V_RUN_ID;
END;
$$;

-- 3. Daily warehouse-backed task. New tasks are suspended by default.
-- IF NOT EXISTS preserves existing schedule and state on redeployment.
CREATE TASK IF NOT EXISTS DAILY_COMPLIANCE_TASK
    WAREHOUSE = GOVERNANCE_LAB_WH
    SCHEDULE = 'USING CRON 0 5 * * * America/Los_Angeles'
    SUSPEND_TASK_AFTER_NUM_FAILURES = 3
    COMMENT = 'Daily TAG-004 compliance snapshot; not live security assurance.'
AS
    CALL LAB_GOVERNANCE_DB.COMPLIANCE.RUN_COMPLIANCE('TASK');

-- 4. Reporting: latest successful execution, including zero-row runs.
CREATE OR REPLACE VIEW LAB_GOVERNANCE_DB.REPORTING.LATEST_COMPLIANCE_RUN_V AS
SELECT *
FROM LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RUNS
WHERE RUN_STATUS = 'SUCCEEDED'
QUALIFY ROW_NUMBER() OVER (
    ORDER BY COMPLETED_AT DESC, RUN_ID DESC
) = 1;

CREATE OR REPLACE VIEW LAB_GOVERNANCE_DB.REPORTING.LATEST_COMPLIANCE_RESULTS_V AS
SELECT R.*
FROM LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RESULTS AS R
INNER JOIN LAB_GOVERNANCE_DB.REPORTING.LATEST_COMPLIANCE_RUN_V AS L
    ON R.RUN_ID = L.RUN_ID;

CREATE OR REPLACE VIEW LAB_GOVERNANCE_DB.REPORTING.COMPLIANCE_TREND_V AS
WITH COUNTS AS (
    SELECT
        H.RUN_ID,
        H.COMPLETED_AT,
        H.RESULT_COUNT,
        COALESCE(COUNT_IF(R.STATUS = 'PASS'), 0) AS PASSED,
        COALESCE(COUNT_IF(R.STATUS = 'FAIL'), 0) AS FAILED,
        COALESCE(COUNT_IF(R.STATUS = 'UNKNOWN'), 0) AS UNKNOWN_COUNT,
        COALESCE(COUNT_IF(R.STATUS = 'NOT_APPLICABLE'), 0) AS NOT_APPLICABLE_COUNT
    FROM LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RUNS AS H
    LEFT JOIN LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RESULTS AS R
        ON H.RUN_ID = R.RUN_ID
    WHERE H.RUN_STATUS = 'SUCCEEDED'
    GROUP BY H.RUN_ID, H.COMPLETED_AT, H.RESULT_COUNT
)
SELECT
    *,
    ROUND(100.0 * PASSED / NULLIF(PASSED + FAILED, 0), 2) AS COMPLIANCE_PCT,
    ROUND(
        100.0 * (PASSED + FAILED) /
        NULLIF(PASSED + FAILED + UNKNOWN_COUNT, 0),
        2
    ) AS EVIDENCE_COVERAGE_PCT
FROM COUNTS;

-- 5. Manual exercises (uncomment and execute individually).
-- CALL LAB_GOVERNANCE_DB.COMPLIANCE.RUN_COMPLIANCE('MANUAL');
-- EXECUTE TASK LAB_GOVERNANCE_DB.COMPLIANCE.DAILY_COMPLIANCE_TASK;
-- EXECUTE TASK is asynchronous; wait for completion before validating.
-- ALTER TASK LAB_GOVERNANCE_DB.COMPLIANCE.DAILY_COMPLIANCE_TASK RESUME;
-- ALTER TASK LAB_GOVERNANCE_DB.COMPLIANCE.DAILY_COMPLIANCE_TASK SUSPEND;

-- 6. Inspect execution and reconcile persisted counts.
SHOW TASKS IN SCHEMA LAB_GOVERNANCE_DB.COMPLIANCE;

SELECT *
FROM LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RUNS
ORDER BY STARTED_AT DESC;

SELECT
    H.RUN_ID,
    H.RESULT_COUNT,
    COUNT(R.RUN_ID) AS PERSISTED_COUNT,
    IFF(H.RESULT_COUNT = COUNT(R.RUN_ID), 'PASS', 'FAIL') AS COUNT_CHECK
FROM LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RUNS AS H
LEFT JOIN LAB_GOVERNANCE_DB.COMPLIANCE.COMPLIANCE_RESULTS AS R
    ON H.RUN_ID = R.RUN_ID
WHERE H.RUN_STATUS = 'SUCCEEDED'
GROUP BY H.RUN_ID, H.RESULT_COUNT;

SELECT
    NAME,
    STATE,
    SCHEDULED_TIME,
    QUERY_START_TIME,
    COMPLETED_TIME,
    QUERY_ID,
    ERROR_MESSAGE
FROM TABLE(
    LAB_GOVERNANCE_DB.INFORMATION_SCHEMA.TASK_HISTORY(
        TASK_NAME => 'DAILY_COMPLIANCE_TASK',
        RESULT_LIMIT => 20
    )
)
ORDER BY SCHEDULED_TIME DESC;

SELECT *
FROM LAB_GOVERNANCE_DB.REPORTING.COMPLIANCE_TREND_V
ORDER BY COMPLETED_AT DESC;

-- 7. Operational considerations:
-- SUCCEEDED means execution succeeded, not that every control passed.
-- Account Usage is delayed; EVIDENCE_AS_OF remains unknown when unavailable.
-- Zero findings do not establish inventory completeness or live compliance.
-- TASK identifies the execution path, not whether it was manually triggered.
-- A retry is a new run; no exactly-once guarantee. Do not overlap direct calls.
-- Cancellation may leave RUNNING rows: reconcile with native task/query history.
-- Production: dedicated owner role with EXECUTE TASK, warehouse USAGE,
-- database/schema USAGE, procedure USAGE as applicable, and scoped view/table
-- privileges. Restrict history writes, define retention and monitor failures.
-- Suspend before changing task definition or schedule; resume only after tests.
-- Keep task suspended when not actively using the lab.
