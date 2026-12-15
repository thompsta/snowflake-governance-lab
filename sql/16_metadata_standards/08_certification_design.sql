-- Optional design fixture; no actual certification or grants are issued.
-- Direct table-level tag only; do not inherit/propagate certification as approval.
CREATE TAG IF NOT EXISTS LAB_GOVERNANCE_DB.POLICIES.METADATA_CERTIFICATION
    ALLOWED_VALUES 'PENDING_REVIEW', 'CERTIFIED', 'REVIEW_REQUIRED'
    COMMENT = 'Visible review indicator; authoritative approval requires current scoped evidence';
ALTER TABLE LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY SET TAG LAB_GOVERNANCE_DB.POLICIES.METADATA_CERTIFICATION = 'PENDING_REVIEW';
-- Simulated approval evidence: current fingerprint, approved fingerprint, collection completeness.
WITH FIXTURE AS (
    SELECT COLUMN1 AS SCENARIO, COLUMN2 AS TAG_VALUE, COLUMN3 AS CURRENT_FINGERPRINT,
           COLUMN4 AS APPROVED_FINGERPRINT, COLUMN5 AS COMPLETE, COLUMN6 AS APPROVED
    FROM VALUES ('CURRENT', 'CERTIFIED', 'v1', 'v1', TRUE, TRUE),
                ('CHANGED', 'CERTIFIED', 'v2', 'v1', TRUE, TRUE),
                ('NO_APPROVAL', 'CERTIFIED', 'v1', NULL, TRUE, FALSE),
                ('MISSING_EVIDENCE', 'CERTIFIED', 'v1', NULL, FALSE, FALSE),
                ('PENDING', 'PENDING_REVIEW', 'v1', NULL, TRUE, FALSE)
)
SELECT SCENARIO, CASE WHEN NOT COMPLETE THEN 'UNKNOWN'
                      WHEN TAG_VALUE = 'CERTIFIED' AND APPROVED
                           AND CURRENT_FINGERPRINT = APPROVED_FINGERPRINT THEN 'PASS'
                      ELSE 'FAIL' END AS CERTIFICATION_STATUS
FROM FIXTURE;
-- Production: approved identity, direct assignment, schema/comment fingerprint,
-- lifecycle identity, review timestamp/version, expiry and concurrent change checks.
