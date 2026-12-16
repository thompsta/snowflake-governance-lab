-- Execute with an authorized classification administrator in the isolated lab.
CREATE SNOWFLAKE.DATA_PRIVACY.CLASSIFICATION_PROFILE IF NOT EXISTS
LAB_GOVERNANCE_DB.CLASSIFICATION.MEMBER_PROFILE({
    'scheduling_mode':'CUSTOM',
    'minimum_object_age_for_classification_days':0,
    'maximum_classification_validity_days':30,
    'auto_tag':false,
    'ai_mode':false
});
SELECT LAB_GOVERNANCE_DB.CLASSIFICATION.MEMBER_PROFILE!DESCRIBE();
CALL SYSTEM$CLASSIFY('LAB_MEMBER_DB.CLASSIFICATION_LAB.MEMBER_PROFILE',
    'LAB_GOVERNANCE_DB.CLASSIFICATION.MEMBER_PROFILE');
