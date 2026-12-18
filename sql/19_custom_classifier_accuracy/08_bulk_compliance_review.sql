-- Session 19.8 — set-based discovery, targeted collection and review.
-- Restrict inventory, no blanket consumer grants, no mutation. The immediate
-- collector below is for the single synthetic benchmark. At scale populate
-- equivalent evidence for the expected scope with bounded per-object calls
-- only where the native interface requires it; never confuse no rows with PASS.
SELECT TABLE_CATALOG, TABLE_SCHEMA, TABLE_NAME,
    COUNT(*) AS EXPECTED_COLUMNS,
    COALESCE(COUNT_IF(NULLIF(TRIM(COMMENT), '') IS NULL), 0) AS MISSING_COMMENTS
FROM LAB_CLASSIFICATION_BENCH_DB.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'RESTRICTED'
GROUP BY TABLE_CATALOG, TABLE_SCHEMA, TABLE_NAME
ORDER BY TABLE_NAME;

-- Candidate review, not authorization. Historical provenance separately in
-- Account Usage with its latency; verify current state before any mutation.
WITH TAGS AS (
    SELECT COLUMN_NAME, TAG_VALUE, APPLY_METHOD
    FROM TABLE(LAB_CLASSIFICATION_BENCH_DB.INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS(
        'LAB_CLASSIFICATION_BENCH_DB.RESTRICTED.MEMBER_BENCHMARK', 'TABLE'))
    WHERE TAG_DATABASE = 'LAB_GOVERNANCE_DB' AND TAG_SCHEMA = 'TAGS'
        AND TAG_NAME = 'LAB19_DETECTION_STATUS'
),
COLS AS (
    SELECT COLUMN_NAME, DATA_TYPE
    FROM LAB_CLASSIFICATION_BENCH_DB.INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = 'RESTRICTED' AND TABLE_NAME = 'MEMBER_BENCHMARK'
)
SELECT C.COLUMN_NAME, C.DATA_TYPE, T.TAG_VALUE, T.APPLY_METHOD,
    CASE
        WHEN T.COLUMN_NAME IS NULL THEN 'UNKNOWN_OR_UNASSIGNED'
        WHEN T.APPLY_METHOD = 'MANUAL' THEN 'STEWARD_REVIEW'
        WHEN T.APPLY_METHOD = 'CLASSIFIED' THEN 'REVIEW_MAPPING_AND_BEHAVIOR'
        ELSE 'RECONCILE_PROVENANCE'
    END AS PLAN_STATE
FROM COLS C LEFT JOIN TAGS T ON C.COLUMN_NAME = T.COLUMN_NAME
ORDER BY C.COLUMN_NAME;

-- Distinguish prediction metrics (05) from independent required controls.
-- Session 23 gate must reconcile required control inventory, native errors,
-- current policy refs, authorized overrides and behavior in actual target.
-- No publication or grants here.
