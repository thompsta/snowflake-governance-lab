-- Session 19.7 — optional Cortex availability/privilege/credit check first.
-- Candidates only; do not automatically write descriptions or certify assets.
SELECT TABLE_CATALOG, TABLE_SCHEMA, TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM LAB_CLASSIFICATION_BENCH_DB.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'RESTRICTED'
    AND TABLE_NAME = 'MEMBER_BENCHMARK'
    AND NULLIF(TRIM(COMMENT), '') IS NULL
ORDER BY ORDINAL_POSITION;

CALL AI_GENERATE_TABLE_DESC(
    'LAB_CLASSIFICATION_BENCH_DB.RESTRICTED.MEMBER_BENCHMARK',
    {'describe_columns': TRUE, 'use_table_data': FALSE}
);
-- Review results with steward and approved definitions. Do not export samples.
-- Metadata-only mode still sends metadata to Cortex; assess sensitivity,
-- approved region/model and cost. If unavailable keep evidence UNKNOWN.
-- Apply only approved missing comment changes through the designated writer.
