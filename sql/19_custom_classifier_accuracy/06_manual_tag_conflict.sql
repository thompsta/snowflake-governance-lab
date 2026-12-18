-- Session 19.6 — descriptive tag conflict; isolated, not a policy-bearing tag.
-- Execute separately. If already present inspect expected state, skip creation.
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES NONE;
CREATE TAG LAB_GOVERNANCE_DB.TAGS.LAB19_DETECTION_STATUS
    ALLOWED_VALUES 'STEWARD_REVIEW', 'DETECTED_V2';

-- Review profile remains unchanged; use dedicated unassociated apply instance.
CREATE SNOWFLAKE.DATA_PRIVACY.CLASSIFICATION_PROFILE
    LAB_GOVERNANCE_DB.CLASSIFICATION.LAB19_DETECTION_PROFILE({
        'auto_tag': TRUE, 'ai_mode': FALSE,
        'tag_map': {'column_tag_map': [
            {'tag_name': 'LAB_GOVERNANCE_DB.TAGS.LAB19_DETECTION_STATUS',
             'tag_value': 'DETECTED_V2', 'semantic_categories': ['EMAIL']}
        ]}
    });
ALTER TABLE LAB_CLASSIFICATION_BENCH_DB.RESTRICTED.MEMBER_BENCHMARK
    MODIFY COLUMN EMAIL_ADDRESS SET TAG
        LAB_GOVERNANCE_DB.TAGS.LAB19_DETECTION_STATUS = 'STEWARD_REVIEW';

-- Expected tagging error; run separately and capture query ID/message.
CALL SYSTEM$CLASSIFY(
    'LAB_CLASSIFICATION_BENCH_DB.RESTRICTED.MEMBER_BENCHMARK',
    'LAB_GOVERNANCE_DB.CLASSIFICATION.LAB19_DETECTION_PROFILE'
);

-- Inspect actual before/after for ALL columns; do not assume atomicity.
SELECT COLUMN_NAME, TAG_NAME, TAG_VALUE, APPLY_METHOD
FROM TABLE(LAB_CLASSIFICATION_BENCH_DB.INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS(
    'LAB_CLASSIFICATION_BENCH_DB.RESTRICTED.MEMBER_BENCHMARK', 'TABLE'))
WHERE TAG_DATABASE = 'LAB_GOVERNANCE_DB'
    AND TAG_SCHEMA = 'TAGS' AND TAG_NAME = 'LAB19_DETECTION_STATUS';

-- Always run separately after the error. Leave manual review intact.
CALL LAB_GOVERNANCE_DB.CLASSIFICATION.LAB19_DETECTION_PROFILE!SET_AUTO_TAG(FALSE);
-- For approved synthetic migration only, exercise 16 or architecture runbook.
-- Never blindly UNSET a policy-bearing or steward-approved tag.
