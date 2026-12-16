-- Inspect raw JSON and verify keys/case before relying on projection.
WITH associations AS (
 SELECT f.value:name::VARCHAR AS entity_name,UPPER(f.value:type::VARCHAR) AS entity_type,
 f.value:profile_name::VARCHAR AS profile_name
 FROM TABLE(FLATTEN(INPUT=>PARSE_JSON(SYSTEM$SHOW_SENSITIVE_DATA_MONITORED_ENTITIES()))) f
), schemas AS (
 SELECT CATALOG_NAME AS database_name,SCHEMA_NAME FROM SNOWFLAKE.ACCOUNT_USAGE.SCHEMATA
 WHERE DELETED IS NULL AND SCHEMA_NAME<>'INFORMATION_SCHEMA'
)
SELECT s.*,d.profile_name AS database_profile,p.profile_name AS schema_profile,
 COALESCE(p.profile_name,d.profile_name) AS effective_profile,
 CASE WHEN p.profile_name IS NOT NULL THEN 'SCHEMA' WHEN d.profile_name IS NOT NULL THEN 'DATABASE' ELSE 'UNKNOWN' END AS association_scope
FROM schemas s LEFT JOIN associations d ON d.entity_type='DATABASE' AND d.entity_name=s.database_name
LEFT JOIN associations p ON p.entity_type='SCHEMA' AND p.entity_name=s.database_name||'.'||s.schema_name;
-- Conventional identifiers only; reconcile privileges, exclusions and duplicates.
