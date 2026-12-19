-- Session 22 extension; review scope and role first. Native object-scoped
-- evidence; no DDL or schedule changes. Reuse run ID if same evaluation run.
SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING());

-- Observed account Info Schema fields. Inspect actual output before projection.
SELECT METRIC_DATABASE_NAME, METRIC_SCHEMA_NAME, METRIC_NAME,
       METRIC_SIGNATURE, METRIC_DATA_TYPE,
       REF_ENTITY_DATABASE_NAME, REF_ENTITY_SCHEMA_NAME, REF_ENTITY_NAME,
       REF_ENTITY_DOMAIN, REF_ARGUMENTS, REF_ID, SCHEDULE, SCHEDULE_STATUS
FROM TABLE(LAB_MEMBER_DB.INFORMATION_SCHEMA.DATA_METRIC_FUNCTION_REFERENCES(
    REF_ENTITY_NAME => 'LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_MONITOR_DQ',
    REF_ENTITY_DOMAIN => 'TABLE'
));

-- Fixture only: all observed associations on this synthetic table are in
-- scope for expectation presence. Confirm complete owner-visible inventories
-- and expected fixture scope before interpreting results. Default false
-- deliberately cannot certify absence or presence as compliance.
SET DQ_INVENTORY_VERIFIED = FALSE;

WITH ASSOCIATIONS AS (
    SELECT REF_ID, METRIC_NAME, REF_ARGUMENTS, SCHEDULE_STATUS
    FROM TABLE(LAB_MEMBER_DB.INFORMATION_SCHEMA.DATA_METRIC_FUNCTION_REFERENCES(
        REF_ENTITY_NAME => 'LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_MONITOR_DQ',
        REF_ENTITY_DOMAIN => 'TABLE'
    ))
), EXPECTATIONS AS (
    SELECT REF_ID, COUNT(DISTINCT EXPECTATION_ID) AS EXPECTATION_COUNT
    FROM TABLE(LAB_MEMBER_DB.INFORMATION_SCHEMA.DATA_METRIC_FUNCTION_EXPECTATIONS(
        REF_ENTITY_NAME => 'LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_MONITOR_DQ',
        REF_ENTITY_DOMAIN => 'TABLE'
    ))
    GROUP BY REF_ID
)
SELECT $GOVERNANCE_RUN_ID AS RUN_ID, 'DQ-007' AS CONTROL_ID,
       A.REF_ID, A.METRIC_NAME, A.REF_ARGUMENTS, A.SCHEDULE_STATUS,
       COALESCE(E.EXPECTATION_COUNT, 0) AS EXPECTATION_COUNT,
       CASE WHEN NOT $DQ_INVENTORY_VERIFIED THEN 'UNKNOWN'
            WHEN COALESCE(E.EXPECTATION_COUNT, 0) = 0 THEN 'FAIL'
            ELSE 'PASS' END AS EXPECTATION_PRESENCE_STATUS
FROM ASSOCIATIONS A LEFT JOIN EXPECTATIONS E ON A.REF_ID = E.REF_ID
ORDER BY A.METRIC_NAME, A.REF_ID;

-- Only set DQ_INVENTORY_VERIFIED = TRUE after separately reconciling expected
-- fixture scope and actual identities, visibility and currentness. Re-run query
-- without resetting the guard. No rows is not PASS: separately compare
-- expected associations and collection errors. This does not validate exact
-- approved expressions, measurement, schedule or exemptions.

-- Account-wide inventory candidates: Account Usage fields differ.
-- This is triage only, not an adjudicated DQ-007 decision. Apply approved
-- applicability, exception scope/expiry, collection visibility/freshness
-- and expected assets before assigning compliance.
WITH EXPECTATIONS AS (
    SELECT REF_ID, COUNT(DISTINCT EXPECTATION_ID) AS EXPECTATION_COUNT
    FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_METRIC_FUNCTION_EXPECTATIONS
    GROUP BY REF_ID
)
SELECT R.REF_DATABASE_NAME, R.REF_SCHEMA_NAME, R.REF_ENTITY_NAME,
       R.METRIC_DATABASE_NAME, R.METRIC_SCHEMA_NAME, R.METRIC_NAME,
       R.ARGUMENT_SIGNATURE, R.REF_ARGUMENTS, R.REF_ID,
       COALESCE(E.EXPECTATION_COUNT, 0) AS EXPECTATION_COUNT
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_METRIC_FUNCTION_REFERENCES R
LEFT JOIN EXPECTATIONS E ON R.REF_ID = E.REF_ID
WHERE COALESCE(E.EXPECTATION_COUNT, 0) = 0
ORDER BY R.REF_DATABASE_NAME, R.REF_SCHEMA_NAME, R.REF_ENTITY_NAME;

-- Current values, not evidence of coverage or persistent schedule.
-- Run only against authorized isolated synthetic object; may consume compute.
SELECT *
FROM TABLE(SYSTEM$EVALUATE_DATA_QUALITY_EXPECTATIONS(
    REF_ENTITY_NAME => 'LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_MONITOR_DQ',
    SKIP_SUSPENDED_DMF => FALSE
));
