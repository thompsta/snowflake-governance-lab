-- Restricted lab only. Capture pre-change state.
USE DATABASE LAB_GOVERNANCE_DB;
USE SCHEMA CLASSIFICATION;
SELECT MEMBER_PROFILE!DESCRIBE();
SELECT HEALTHCARE_CLASSIFIER!LIST();
-- Expand dependencies before migration; preserve profile identity.
CALL MEMBER_PROFILE!SET_AUTO_TAG(FALSE);
CALL MEMBER_PROFILE!SET_CUSTOM_CLASSIFIERS({
    'HEALTHCARE_CLASSIFIER': HEALTHCARE_CLASSIFIER!LIST()
});
-- Reapply complete reviewed tag map from 05, not a partial patch.
CALL MEMBER_PROFILE!SET_AI_MODE(FALSE);
SELECT MEMBER_PROFILE!DESCRIBE();
-- Compare desired state, associations and classifier snapshot.
-- Reenable only after review; reuse effective policy and access tests.
-- Rollback: redeploy prior full configuration; separately reconcile assigned tags.
-- Never assume rollback of profile configuration removes existing assignments.
