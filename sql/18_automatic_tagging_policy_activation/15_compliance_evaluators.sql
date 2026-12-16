-- Fixture evaluator: explicit expected inventory, not just classified columns.
SET RUN_ID=UUID_STRING();
SET EVIDENCE_COMPLETE=FALSE;
WITH expected AS (
 SELECT column1 AS column_name,column2 AS expected_value FROM VALUES
 ('EMAIL_ADDRESS','EMAIL_MASK'),('PHONE_NUMBER','PHONE_MASK'),('MEMBER_ID','MEMBER_ID_MASK')
), observed AS (
 SELECT COLUMN_NAME,MAX(TAG_VALUE) AS observed_value,COUNT(*) AS n
 FROM TABLE(LAB_MEMBER_DB.INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS('LAB_MEMBER_DB.CLASSIFICATION_LAB.MEMBER_PROFILE','TABLE'))
 WHERE TAG_DATABASE='LAB_GOVERNANCE_DB' AND TAG_SCHEMA='TAGS' AND TAG_NAME='LAB18_MASKING_PROFILE' GROUP BY 1
)
SELECT $RUN_ID AS run_id,'AUTO-002' AS control_id,'1.0.0' AS control_version,
 CURRENT_ACCOUNT()||':COLUMN:LAB_MEMBER_DB.CLASSIFICATION_LAB.MEMBER_PROFILE.'||e.column_name AS asset_id,
 'LAB_MEMBER_DB.CLASSIFICATION_LAB.MEMBER_PROFILE.'||e.column_name AS asset_name,'MEMBER' AS domain,
 CASE WHEN NOT $EVIDENCE_COMPLETE OR COALESCE(o.n,0)>1 THEN 'UNKNOWN'
 WHEN o.observed_value IS DISTINCT FROM e.expected_value THEN 'FAIL' ELSE 'PASS' END AS status,
 e.expected_value,o.observed_value,'INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS' AS evidence_source,
 IFF($EVIDENCE_COMPLETE,CURRENT_TIMESTAMP(),NULL)::TIMESTAMP_LTZ AS evidence_as_of,
 CURRENT_TIMESTAMP() AS evaluated_at,'Reconcile expected mapping and collection completeness' AS reason,
 NULL::VARCHAR AS exception_id,'Review before publication' AS remediation_guidance
FROM expected e LEFT JOIN observed o ON e.column_name=o.column_name;
-- Set completeness only after independent collection validation. Generalize input inventory in Session 24.
