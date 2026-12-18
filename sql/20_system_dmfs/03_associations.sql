-- Execute in reviewed sections. Requires owner plus applicable DMF privileges.
-- Inspect current associations first; skip already matching bindings on retry.
USE SCHEMA LAB_MEMBER_DB.DQ_LAB;
SELECT *
FROM TABLE(LAB_MEMBER_DB.INFORMATION_SCHEMA.DATA_METRIC_FUNCTION_REFERENCES(
    REF_ENTITY_NAME => 'LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_DQ',
    REF_ENTITY_DOMAIN => 'TABLE'
));

-- Learner observed ADD fails with an empty schedule:
-- "Data metric schedule not found for Table MEMBER_ELIGIBILITY_DQ.
-- Association requires a valid schedule to exist."
-- Set valid schedule FIRST (24h chosen to reduce scheduled evaluations).
ALTER TABLE MEMBER_ELIGIBILITY_DQ
    SET DATA_METRIC_SCHEDULE = '1440 MINUTE';

ALTER TABLE MEMBER_ELIGIBILITY_DQ
    ADD DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_COUNT ON (PLAN_ID);
ALTER TABLE MEMBER_ELIGIBILITY_DQ
    ADD DATA METRIC FUNCTION SNOWFLAKE.CORE.DUPLICATE_COUNT ON (MEMBER_ID);
ALTER TABLE MEMBER_ELIGIBILITY_DQ
    ADD DATA METRIC FUNCTION SNOWFLAKE.CORE.ROW_COUNT ON ();
ALTER TABLE MEMBER_ELIGIBILITY_DQ
    ADD DATA METRIC FUNCTION SNOWFLAKE.CORE.BLANK_COUNT ON (ELIGIBILITY_STATUS);

-- Run this even if an ADD fails. Empty schedule suspends; UNSET may restore hourly.
ALTER TABLE MEMBER_ELIGIBILITY_DQ SET DATA_METRIC_SCHEDULE = '';

-- Optional: DQ-004 is a direct measurement in core; for continuous coverage,
-- add NULL_COUNT ON (ELIGIBILITY_STATUS) in a separately approved schedule window.
-- Do not claim all four value controls have persistent associations.
