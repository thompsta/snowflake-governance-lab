-- Personal trial only. Review existing monitor quota and thresholds before assignment.

USE ROLE ACCOUNTADMIN;

SHOW RESOURCE MONITORS;

CREATE RESOURCE MONITOR IF NOT EXISTS GOVERNANCE_LAB_RM
    WITH CREDIT_QUOTA = 5
    FREQUENCY = MONTHLY
    START_TIMESTAMP = IMMEDIATELY
    TRIGGERS
        ON 50 PERCENT DO NOTIFY
        ON 80 PERCENT DO NOTIFY
        ON 100 PERCENT DO SUSPEND;

SHOW RESOURCE MONITORS LIKE 'GOVERNANCE_LAB_RM';

-- Confirm quota and thresholds before executing the following statements individually.
ALTER WAREHOUSE GOVERNANCE_LAB_WH
    SET RESOURCE_MONITOR = GOVERNANCE_LAB_RM;

ALTER WAREHOUSE GOVERNANCE_LAB_WH
    SET COMMENT = 'Dedicated compute for enterprise data
    governance learning, metadata inspection, and
    compliance evidence collection.';

ALTER WAREHOUSE GOVERNANCE_LAB_WH
    SET ENABLE_QUERY_ACCELERATION = FALSE;
