-- Offline normalized fixtures: replace CTEs with approved policy scope,
-- verified native bindings and run-scoped evidence in production.
SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING());

WITH EXPECTED AS (
    SELECT COLUMN1 AS ASSET_ID, COLUMN2 AS EXPECTED_BINDING,
           COLUMN3 AS MAPPING_APPROVED, COLUMN4 AS INVENTORY_COMPLETE
    FROM VALUES
        ('good', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('bad', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('missing', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('stale', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('wrong_run', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('duplicate', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('wrong_binding', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('unreviewed', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', FALSE, TRUE),
        ('empty_reference', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('empty_scope', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('suspended', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, TRUE),
        ('partial_inventory', 'V1|PLAN_ID,EFFECTIVE_DATE|REFERENCE', TRUE, FALSE)
), BINDINGS AS (
    SELECT ASSET_ID,
           IFF(ASSET_ID = 'wrong_binding', 'V1|OTHER_COL|REFERENCE',
               EXPECTED_BINDING) AS BINDING,
           ASSET_ID <> 'suspended' AS ACTIVE
    FROM EXPECTED WHERE ASSET_ID NOT IN ('missing', 'partial_inventory')
), MEASUREMENT AS (
    SELECT ASSET_ID,
           IFF(ASSET_ID = 'wrong_run', 'OLD_RUN', $GOVERNANCE_RUN_ID) AS RUN_ID,
           DATEADD('hour', IFF(ASSET_ID = 'stale', -48, -1),
                   CURRENT_TIMESTAMP()) AS EVIDENCE_AS_OF,
           IFF(ASSET_ID = 'bad', 4, 0) AS VIOLATIONS,
           IFF(ASSET_ID = 'empty_scope', 0, 8) AS SOURCE_ROWS,
           IFF(ASSET_ID = 'empty_reference', 0, 2) AS REFERENCE_ROWS
    FROM BINDINGS
    UNION ALL
    SELECT 'duplicate', $GOVERNANCE_RUN_ID, CURRENT_TIMESTAMP(), 0, 8, 2
), B AS (
    SELECT E.ASSET_ID, COUNT(B.ASSET_ID) AS N,
           COUNT_IF(B.BINDING = E.EXPECTED_BINDING AND B.ACTIVE) AS MATCHES
    FROM EXPECTED E LEFT JOIN BINDINGS B USING (ASSET_ID)
    GROUP BY E.ASSET_ID
), M AS (
    SELECT ASSET_ID, COUNT(*) AS N, MAX(EVIDENCE_AS_OF) AS EVIDENCE_AS_OF,
           MAX(VIOLATIONS) AS VIOLATIONS, MIN(SOURCE_ROWS) AS SOURCE_ROWS,
           MIN(REFERENCE_ROWS) AS REFERENCE_ROWS
    FROM MEASUREMENT WHERE RUN_ID = $GOVERNANCE_RUN_ID GROUP BY ASSET_ID
), EVALUATED AS (
    SELECT E.ASSET_ID, M.EVIDENCE_AS_OF, M.VIOLATIONS,
           CASE WHEN NOT E.MAPPING_APPROVED OR NOT E.INVENTORY_COMPLETE THEN 'UNKNOWN'
                WHEN B.N <> 1 OR COALESCE(B.MATCHES, 0) <> 1 THEN 'FAIL'
                ELSE 'PASS' END AS BINDING_STATUS,
           CASE WHEN BINDING_STATUS <> 'PASS' THEN 'UNKNOWN'
                WHEN COALESCE(M.N, 0) <> 1 THEN 'UNKNOWN'
                WHEN M.EVIDENCE_AS_OF IS NULL OR M.EVIDENCE_AS_OF <
                     DATEADD('hour', -24, CURRENT_TIMESTAMP()) THEN 'UNKNOWN'
                WHEN COALESCE(M.SOURCE_ROWS, 0) = 0 OR
                     COALESCE(M.REFERENCE_ROWS, 0) = 0 THEN 'UNKNOWN'
                WHEN M.VIOLATIONS IS NULL THEN 'UNKNOWN'
                WHEN M.VIOLATIONS = 0 THEN 'PASS' ELSE 'FAIL' END AS QUALITY_STATUS
    FROM EXPECTED E JOIN B USING (ASSET_ID) LEFT JOIN M USING (ASSET_ID)
)
SELECT $GOVERNANCE_RUN_ID AS RUN_ID, 'DQ-006-BINDING' AS CONTROL_ID,
       '1.0.0' AS CONTROL_VERSION, ASSET_ID, ASSET_ID AS ASSET_NAME,
       NULL::VARCHAR AS DOMAIN, BINDING_STATUS AS STATUS,
       'one active exact binding' AS EXPECTED_VALUE, BINDING_STATUS AS OBSERVED_VALUE,
       'synthetic fixture' AS EVIDENCE_SOURCE, NULL::TIMESTAMP_LTZ AS EVIDENCE_AS_OF,
       CURRENT_TIMESTAMP() AS EVALUATED_AT,
       'binding, mapping and inventory completeness' AS REASON,
       NULL::VARCHAR AS EXCEPTION_ID, 'review mapping and binding' AS REMEDIATION_GUIDANCE
FROM EVALUATED
UNION ALL
SELECT $GOVERNANCE_RUN_ID, 'DQ-006-QUALITY', '1.0.0', ASSET_ID, ASSET_ID,
       NULL, QUALITY_STATUS, '0', IFF(QUALITY_STATUS = 'UNKNOWN', NULL, VIOLATIONS::VARCHAR),
       'synthetic fixture', EVIDENCE_AS_OF, CURRENT_TIMESTAMP(),
       'current unique evidence with nonempty source and reference',
       NULL, 'collect evidence or remediate data'
FROM EVALUATED
ORDER BY ASSET_ID, CONTROL_ID;

-- Expected: good PASS/PASS; bad PASS/FAIL;
-- missing/wrong_binding/suspended FAIL/UNKNOWN;
-- unreviewed/partial_inventory UNKNOWN/UNKNOWN;
-- stale/wrong_run/duplicate/empty_reference/empty_scope PASS/UNKNOWN.
-- An entirely empty policy scope is an evidence gap at scope level, not 100% PASS.
-- In production include evidence query/ref ID, full object identity, exact ordered
-- column bindings, reference identity, version, thresholds and freshness.
