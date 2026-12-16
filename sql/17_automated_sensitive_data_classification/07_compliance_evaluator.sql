-- Run-scoped fixture; set evidence_complete only after successful collection.
SET run_id = UUID_STRING();
SET evidence_complete = FALSE;
WITH expected AS (
    SELECT column1 AS column_name,column2 AS expected_value
    FROM VALUES ('EMAIL_ADDRESS','EMAIL'),('PHONE_NUMBER','PHONE'),('MEMBER_ID','MEMBER_ID')
), observed AS (
    SELECT COLUMN_NAME, COUNT(*) AS n, MAX(TAG_VALUE) AS tag_value
    FROM TABLE(LAB_MEMBER_DB.INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS(
        'LAB_MEMBER_DB.CLASSIFICATION_LAB.MEMBER_PROFILE','TABLE'))
    WHERE TAG_DATABASE='LAB_GOVERNANCE_DB' AND TAG_SCHEMA='CLASSIFICATION'
        AND TAG_NAME='DETECTED_SENSITIVITY'
    GROUP BY COLUMN_NAME
)
SELECT $run_id AS run_id,'CLASS-002' AS control_id,'1.0.0' AS control_version,
    CURRENT_ACCOUNT()||':COLUMN:LAB_MEMBER_DB.CLASSIFICATION_LAB.MEMBER_PROFILE.'||e.column_name AS asset_id,
    'LAB_MEMBER_DB.CLASSIFICATION_LAB.MEMBER_PROFILE.'||e.column_name AS asset_name,
    'MEMBER' AS domain,
    CASE WHEN NOT $evidence_complete OR COALESCE(o.n,0)>1 THEN 'UNKNOWN'
        WHEN o.tag_value IS DISTINCT FROM e.expected_value THEN 'FAIL' ELSE 'PASS' END AS status,
    e.expected_value,o.tag_value AS observed_value,
    'INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS' AS evidence_source,
    IFF($evidence_complete,CURRENT_TIMESTAMP(),NULL)::TIMESTAMP_LTZ AS evidence_as_of,
    CURRENT_TIMESTAMP() AS evaluated_at,
    CASE WHEN NOT $evidence_complete THEN 'Collection unverified'
        WHEN COALESCE(o.n,0)>1 THEN 'Duplicate evidence'
        WHEN o.tag_value IS DISTINCT FROM e.expected_value THEN 'Mapping gap'
        ELSE 'Expected tag observed' END AS reason,
    NULL::VARCHAR AS exception_id,
    'Review mapping; keep restricted' AS remediation_guidance
FROM expected e LEFT JOIN observed o ON e.column_name=o.column_name;
-- Generalize with expected inventory and independently recorded collection freshness.
