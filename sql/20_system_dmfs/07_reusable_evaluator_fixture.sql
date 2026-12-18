-- Offline-style synthetic SQL regression fixture: no native DMF calls,
-- no live PASS claims. Replace the EXPECTED and EVIDENCE CTEs with verified
-- run-scoped inputs to reuse this set-based pattern. Use authorized account
-- inventory to materialize all applicable expected asset/control keys first.
SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING());

WITH CLOCK AS (
    SELECT CURRENT_TIMESTAMP() AS EVALUATED_AT
),
EXPECTED AS (
    SELECT $GOVERNANCE_RUN_ID AS RUN_ID,
           COLUMN1::VARCHAR AS ASSET_ID,
           COLUMN2::VARCHAR AS CONTROL_ID,
           '1.0.0' AS CONTROL_VERSION,
           COLUMN3::NUMBER AS EXPECTED_VALUE,
           COLUMN4::VARCHAR AS EXPECTED_STATUS,
           60 AS MAX_AGE_MINUTES
    FROM VALUES
        ('FIXTURE:TABLE:GOOD',       'DQ-001', 0, 'PASS'),
        ('FIXTURE:TABLE:BAD',        'DQ-001', 0, 'FAIL'),
        ('FIXTURE:TABLE:MISSING',    'DQ-001', 0, 'UNKNOWN'),
        ('FIXTURE:TABLE:STALE',      'DQ-001', 0, 'UNKNOWN'),
        ('FIXTURE:TABLE:DUPLICATE',  'DQ-001', 0, 'UNKNOWN'),
        ('FIXTURE:TABLE:ERROR',      'DQ-001', 0, 'UNKNOWN'),
        ('FIXTURE:TABLE:NULL',       'DQ-001', 0, 'UNKNOWN'),
        ('FIXTURE:TABLE:WRONG_RUN',  'DQ-001', 0, 'UNKNOWN'),
        ('FIXTURE:TABLE:ABSENT',     'DQ-CFG-001', 1, 'FAIL'),
        ('FIXTURE:TABLE:PRESENT',    'DQ-CFG-001', 1, 'PASS'),
        ('FIXTURE:TABLE:INCOMPLETE', 'DQ-CFG-001', 1, 'UNKNOWN'),
        ('FIXTURE:TABLE:SUSPENDED',  'DQ-CFG-002', 1, 'FAIL')
),
EVIDENCE AS (
    SELECT IFF(COLUMN5::BOOLEAN, $GOVERNANCE_RUN_ID, 'OTHER_RUN') AS RUN_ID,
           COLUMN1::VARCHAR AS ASSET_ID,
           COLUMN2::VARCHAR AS CONTROL_ID,
           '1.0.0' AS CONTROL_VERSION,
           COLUMN3::NUMBER AS OBSERVED_VALUE,
           COLUMN4::BOOLEAN AS COLLECTION_COMPLETE,
           DATEADD(MINUTE, COLUMN6::NUMBER, C.EVALUATED_AT) AS EVIDENCE_AS_OF
    FROM VALUES
        ('FIXTURE:TABLE:GOOD',       'DQ-001', 0, TRUE,  TRUE, -1),
        ('FIXTURE:TABLE:BAD',        'DQ-001', 2, TRUE,  TRUE, -1),
        ('FIXTURE:TABLE:STALE',      'DQ-001', 0, TRUE,  TRUE, -120),
        ('FIXTURE:TABLE:DUPLICATE',  'DQ-001', 0, TRUE,  TRUE, -1),
        ('FIXTURE:TABLE:DUPLICATE',  'DQ-001', 0, TRUE,  TRUE, -1),
        ('FIXTURE:TABLE:ERROR',      'DQ-001', 0, FALSE, TRUE, -1),
        ('FIXTURE:TABLE:NULL',       'DQ-001', NULL, TRUE, TRUE, -1),
        ('FIXTURE:TABLE:WRONG_RUN',  'DQ-001', 0, TRUE,  FALSE, -1),
        ('FIXTURE:TABLE:ABSENT',     'DQ-CFG-001', 0, TRUE, TRUE, -1),
        ('FIXTURE:TABLE:PRESENT',    'DQ-CFG-001', 1, TRUE, TRUE, -1),
        ('FIXTURE:TABLE:INCOMPLETE', 'DQ-CFG-001', 0, FALSE, TRUE, -1),
        ('FIXTURE:TABLE:SUSPENDED',  'DQ-CFG-002', 0, TRUE, TRUE, -1)
    CROSS JOIN CLOCK C
),
COLLECTED AS (
    SELECT RUN_ID, ASSET_ID, CONTROL_ID, CONTROL_VERSION,
           COUNT(*) AS EVIDENCE_ROWS,
           COUNT_IF(COLLECTION_COMPLETE) AS COMPLETE_ROWS,
           MAX(OBSERVED_VALUE) AS OBSERVED_VALUE,
           MIN(EVIDENCE_AS_OF) AS EVIDENCE_AS_OF
    FROM EVIDENCE
    GROUP BY RUN_ID, ASSET_ID, CONTROL_ID, CONTROL_VERSION
),
RECONCILED AS (
    SELECT E.*, A.OBSERVED_VALUE, A.EVIDENCE_AS_OF, C.EVALUATED_AT,
           CASE
               WHEN A.EVIDENCE_ROWS IS NULL THEN 'Missing evidence'
               WHEN A.EVIDENCE_ROWS <> 1 THEN 'Duplicate evidence'
               WHEN COALESCE(A.COMPLETE_ROWS, 0) <> 1 THEN 'Incomplete collection'
               WHEN A.EVIDENCE_AS_OF IS NULL
                  OR A.EVIDENCE_AS_OF > C.EVALUATED_AT
                  OR A.EVIDENCE_AS_OF < DATEADD(MINUTE, -E.MAX_AGE_MINUTES, C.EVALUATED_AT)
                   THEN 'Invalid or stale evidence'
               WHEN A.OBSERVED_VALUE IS NULL THEN 'Missing measurement'
               ELSE NULL
           END AS EVIDENCE_GAP
    FROM EXPECTED E
    CROSS JOIN CLOCK C
    LEFT JOIN COLLECTED A
      ON E.RUN_ID = A.RUN_ID AND E.ASSET_ID = A.ASSET_ID
     AND E.CONTROL_ID = A.CONTROL_ID AND E.CONTROL_VERSION = A.CONTROL_VERSION
),
RESULTS AS (
    SELECT RUN_ID, CONTROL_ID, CONTROL_VERSION, ASSET_ID,
           ASSET_ID AS ASSET_NAME, NULL::VARCHAR AS DOMAIN,
           CASE WHEN EVIDENCE_GAP IS NOT NULL THEN 'UNKNOWN'
                WHEN OBSERVED_VALUE = EXPECTED_VALUE THEN 'PASS'
                ELSE 'FAIL' END AS STATUS,
           EXPECTED_VALUE::VARCHAR AS EXPECTED_VALUE,
           IFF(EVIDENCE_GAP IS NULL, OBSERVED_VALUE::VARCHAR, NULL) AS OBSERVED_VALUE,
           'SYNTHETIC_FIXTURE_NOT_LIVE' AS EVIDENCE_SOURCE,
           EVIDENCE_AS_OF, EVALUATED_AT,
           COALESCE(EVIDENCE_GAP, IFF(OBSERVED_VALUE = EXPECTED_VALUE,
               'Expected condition met', 'Observed condition violated')) AS REASON,
           NULL::VARCHAR AS EXCEPTION_ID,
           'Verify native evidence; route observed breach to accountable owner'
               AS REMEDIATION_GUIDANCE,
           EXPECTED_STATUS
    FROM RECONCILED
)
SELECT *, IFF(STATUS = EXPECTED_STATUS, 'PASS', 'FAIL') AS FIXTURE_ASSERTION
FROM RESULTS ORDER BY ASSET_ID, CONTROL_ID;

-- Expected: 12 rows, 12 fixture assertions PASS (not independently executed).
-- Before adoption validate expected keys unique/nonempty and reconcile extra
-- evidence keys separately; no expected rows means scope UNKNOWN, not PASS.
-- DQ-CFG-001 boolean-style measurement=1 for exact binding present, 0 only
-- after complete owner-visible inventory confirms absence. DQ-CFG-002=1 only
-- when required monitoring active and effective schedule meets approved intent.
-- Pending updates/unverified arg shape/role visibility -> incomplete, not zero.
-- Intentional suspension in Session 20 is NOT a violation unless policy requires
-- active monitoring. Do not treat arbitrary SUSPENDED status as complete proof.
