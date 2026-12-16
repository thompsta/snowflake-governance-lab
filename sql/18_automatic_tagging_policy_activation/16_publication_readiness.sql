-- Illustrative fail-closed gate; replace fixture with reconciled required controls.
WITH required AS (
 SELECT column1 AS control_id FROM VALUES ('AUTO-002'),('AUTO-003'),('AUTO-005'),('AUTO-006'),('AUTO-007'),('ROW_ISOLATION')
), evidence AS (
 SELECT NULL::VARCHAR AS control_id,NULL::VARCHAR AS status WHERE FALSE
), reconciled AS (
 SELECT r.control_id,COUNT(e.control_id) AS evidence_count,MIN(e.status) AS status
 FROM required r LEFT JOIN evidence e ON r.control_id=e.control_id GROUP BY 1
)
SELECT CASE WHEN COUNT(*)>0 AND COUNT_IF(evidence_count=1 AND status='PASS')=COUNT(*)
 THEN 'ELIGIBLE_FOR_APPROVED_PUBLICATION' ELSE 'BLOCKED' END AS readiness
FROM reconciled;
-- No grants executed. Production gate must bind asset, run, version, freshness and approved exceptions.
