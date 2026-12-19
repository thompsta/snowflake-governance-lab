-- Optional native feature availability check, not a custom DMF replacement.
USE SCHEMA LAB_MEMBER_DB.DQ_LAB;
SHOW DATA METRIC FUNCTIONS IN SCHEMA SNOWFLAKE.CORE
->> SELECT * FROM $1 WHERE "name" ILIKE 'REFERENTIAL_INTEGRITY_COUNT';
-- Review current association state; skip already matching binding.
ALTER TABLE MEMBER_ELIGIBILITY_CUSTOM_DQ SET DATA_METRIC_SCHEDULE = '1440 MINUTE';
ALTER TABLE MEMBER_ELIGIBILITY_CUSTOM_DQ
    ADD DATA METRIC FUNCTION SNOWFLAKE.CORE.REFERENTIAL_INTEGRITY_COUNT
    ON (PLAN_ID, TABLE(LAB_MEMBER_DB.DQ_LAB.PLAN_AFFILIATION_REFERENCE(PLAN_ID)));
-- Restore suspension even if ADD fails.
ALTER TABLE MEMBER_ELIGIBILITY_CUSTOM_DQ SET DATA_METRIC_SCHEDULE = '';
-- Expected native orphan count=1 (record 6), null excluded. Do not claim
-- measured result until native scan/scheduled collection is observed.
