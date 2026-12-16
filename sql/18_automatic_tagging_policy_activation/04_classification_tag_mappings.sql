-- Inspect and preserve existing mappings, including exact custom category.
SELECT LAB_GOVERNANCE_DB.CLASSIFICATION.MEMBER_PROFILE!DESCRIBE();
-- Example map only: reconcile full desired state before executing.
CALL LAB_GOVERNANCE_DB.CLASSIFICATION.MEMBER_PROFILE!SET_TAG_MAP({
 'column_tag_map':[
 {'tag_name':'LAB_GOVERNANCE_DB.CLASSIFICATION.DETECTED_SENSITIVITY','tag_value':'EMAIL','semantic_categories':['EMAIL']},
 {'tag_name':'LAB_GOVERNANCE_DB.CLASSIFICATION.DETECTED_SENSITIVITY','tag_value':'PHONE','semantic_categories':['PHONE_NUMBER']},
 {'tag_name':'LAB_GOVERNANCE_DB.TAGS.LAB18_MASKING_PROFILE','tag_value':'EMAIL_MASK','semantic_categories':['EMAIL']},
 {'tag_name':'LAB_GOVERNANCE_DB.TAGS.LAB18_MASKING_PROFILE','tag_value':'PHONE_MASK','semantic_categories':['PHONE_NUMBER']},
 {'tag_name':'LAB_GOVERNANCE_DB.TAGS.LAB18_MASKING_PROFILE','tag_value':'REDACT','semantic_categories':['NAME']}
 ]});
CALL LAB_GOVERNANCE_DB.CLASSIFICATION.MEMBER_PROFILE!SET_AUTO_TAG(TRUE);
CALL SYSTEM$CLASSIFY('LAB_MEMBER_DB.CLASSIFICATION_LAB.MEMBER_PROFILE','LAB_GOVERNANCE_DB.CLASSIFICATION.MEMBER_PROFILE');
