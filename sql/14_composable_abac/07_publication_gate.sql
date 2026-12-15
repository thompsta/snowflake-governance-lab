-- Self-contained decision fixture, NOT a privileged publication procedure.
-- Expected control grain is one asset-level result per control/version/run.
WITH EXPECTED AS (
    SELECT COLUMN1 AS CONTROL_ID
    FROM VALUES ('ABAC-001'), ('ABAC-002'), ('ABAC-003'),
                ('ABAC-004'), ('ABAC-005'), ('ABAC-006'), ('ABAC-007')
), SCENARIOS AS (
    SELECT COLUMN1 AS SCENARIO
    FROM VALUES ('PASS'), ('FAIL'), ('UNKNOWN'), ('MISSING'), ('DUPLICATE'), ('STALE')
), RESULTS AS (
    SELECT S.SCENARIO, E.CONTROL_ID,
           CASE WHEN E.CONTROL_ID = 'ABAC-002' AND S.SCENARIO IN ('FAIL', 'UNKNOWN')
                THEN S.SCENARIO ELSE 'PASS' END AS STATUS,
           S.SCENARIO <> 'STALE' AS FRESH
    FROM SCENARIOS S CROSS JOIN EXPECTED E
    WHERE NOT (S.SCENARIO = 'MISSING' AND E.CONTROL_ID = 'ABAC-002')
    UNION ALL
    SELECT 'DUPLICATE', 'ABAC-002', 'PASS', TRUE
), CHECKS AS (
    SELECT S.SCENARIO, E.CONTROL_ID,
           COUNT(R.CONTROL_ID) = 1
               AND COUNT_IF(R.STATUS = 'PASS' AND R.FRESH) = 1 AS READY
    FROM SCENARIOS S CROSS JOIN EXPECTED E
    LEFT JOIN RESULTS R ON R.SCENARIO = S.SCENARIO AND R.CONTROL_ID = E.CONTROL_ID
    GROUP BY S.SCENARIO, E.CONTROL_ID
)
SELECT SCENARIO,
       IFF(COUNT(*) = 7 AND COUNT_IF(READY) = 7, 'READY', 'BLOCKED') AS DECISION
FROM CHECKS GROUP BY SCENARIO ORDER BY SCENARIO;
-- Only PASS scenario should be READY. Production must reconcile object identity,
-- expected column scope, completed run, versions, dependencies and freshness.
