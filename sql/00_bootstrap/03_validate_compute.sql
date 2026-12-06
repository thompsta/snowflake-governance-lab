-- Read-only inspection. Run statements sequentially in the same session.
SHOW WAREHOUSES LIKE 'GOVERNANCE_LAB_WH';

SELECT "name", "state", "size", "auto_suspend", "auto_resume",
       "max_cluster_count", "resource_monitor", "comment",
       "enable_query_acceleration", "owner"
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));
SHOW RESOURCE MONITORS LIKE 'GOVERNANCE_LAB_RM';
