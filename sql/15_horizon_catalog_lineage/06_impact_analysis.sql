-- Bidirectional column lineage from the known identifier; retain edge evidence.
WITH EDGES AS (
    SELECT 'UPSTREAM' AS DIRECTION, L.*
    FROM TABLE(SNOWFLAKE.CORE.GET_LINEAGE('LAB_MEMBER_DB.LINEAGE_LAB.V_MEMBER.MEMBER_ID', 'COLUMN', 'UPSTREAM', 5)) L
    UNION ALL
    SELECT 'DOWNSTREAM' AS DIRECTION, L.*
    FROM TABLE(SNOWFLAKE.CORE.GET_LINEAGE('LAB_MEMBER_DB.LINEAGE_LAB.V_MEMBER.MEMBER_ID', 'COLUMN', 'DOWNSTREAM', 5)) L
)
SELECT DIRECTION, SOURCE_OBJECT_DATABASE, SOURCE_OBJECT_SCHEMA,
       SOURCE_OBJECT_NAME, SOURCE_COLUMN_NAME, SOURCE_STATUS,
       TARGET_OBJECT_DATABASE, TARGET_OBJECT_SCHEMA,
       TARGET_OBJECT_NAME, TARGET_COLUMN_NAME, TARGET_STATUS, DISTANCE,
       CASE WHEN COALESCE(SOURCE_STATUS, 'UNKNOWN') <> 'ACTIVE'
                  OR COALESCE(TARGET_STATUS, 'UNKNOWN') <> 'ACTIVE'
            THEN 'UNKNOWN' ELSE 'REEVALUATION_REQUIRED' END AS IMPACT_STATUS
FROM EDGES;
-- Collect both endpoints, seed and upstream origins' downstream branches
-- for sibling copies. Reconcile policy references and expected scope separately.
-- Native depth <= 5; retain masked edges, errors and empty collection outcomes.
-- Workflow status is not a compliance decision.
