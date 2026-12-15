-- Native-first replacement: no custom certification tag or approval ledger.
-- Read-only discovery; verify native tag availability and privileges.
SHOW TAGS IN SCHEMA SNOWFLAKE.TAGS;
SELECT SYSTEM$GET_TAG('SNOWFLAKE.TAGS.CERTIFICATION_STATUS',
    'LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY', 'TABLE') AS ASSET_ENDORSEMENT;
-- Native values: DRAFT, TO BE REVIEWED, IN REVIEW, CERTIFIED, REJECTED, DEPRECATED.
-- No endorsement is issued here. Missing/unavailable evidence is not certification.
-- Independent current compliance; certification never overrides security findings.
WITH FIXTURE AS (
    SELECT COLUMN1 AS ASSET, COLUMN2 AS ENDORSEMENT, COLUMN3 AS METADATA_STATUS,
           COLUMN4 AS SECURITY_STATUS
    FROM VALUES ('MEMBER', 'CERTIFIED', 'PASS', 'PASS'),
                ('CLAIMS', 'CERTIFIED', 'FAIL', 'PASS'),
                ('PROVIDER', NULL, 'PASS', 'PASS'),
                ('ELIGIBILITY', 'CERTIFIED', 'PASS', 'UNKNOWN')
)
SELECT *, IFF(SECURITY_STATUS = 'PASS', 'SECURITY_PASS_ONLY', 'BLOCK') AS SECURITY_GATE
FROM FIXTURE;
-- Not a complete publication gate. Do not assume automatic certification revocation.
