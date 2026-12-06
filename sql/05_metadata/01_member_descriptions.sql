-- Synthetic lab only; overwrites existing comments.
COMMENT ON DATABASE LAB_MEMBER_DB IS 'Contains member domain data assets for the synthetic healthcare governance lab.';
COMMENT ON SCHEMA LAB_MEMBER_DB.CORE IS 'Contains foundational member domain entities for governed downstream consumption.';
COMMENT ON TABLE LAB_MEMBER_DB.CORE.MEMBERS IS 'Contains one record per synthetic healthcare member, including identifiers and demographic attributes.';
COMMENT ON COLUMN LAB_MEMBER_DB.CORE.MEMBERS.MEMBER_ID IS 'Unique business identifier assigned to a synthetic healthcare member.';
COMMENT ON COLUMN LAB_MEMBER_DB.CORE.MEMBERS.MEMBER_NAME IS 'Full name of the synthetic healthcare member.';
COMMENT ON COLUMN LAB_MEMBER_DB.CORE.MEMBERS.DATE_OF_BIRTH IS 'Calendar date on which the member was born.';
