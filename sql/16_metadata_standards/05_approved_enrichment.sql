-- Manual fallback; illustrative reviewed synthetic contract, not actual AI output.
ALTER TABLE LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY SET COMMENT = 'Canonical member eligibility records by health plan. Grain: one record per member, plan and eligibility period.';
ALTER TABLE LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY MODIFY COLUMN MEMBER_ID
    COMMENT 'Identifier assigned to a member within a health plan.';
ALTER TABLE LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY MODIFY COLUMN PLAN_ID
    COMMENT 'Identifier of the originating affiliated health plan.';
ALTER TABLE LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY MODIFY COLUMN FIRST_NAME
    COMMENT 'Given name of the enrolled member.';
ALTER TABLE LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY MODIFY COLUMN LAST_NAME
    COMMENT 'Family name of the enrolled member.';
ALTER TABLE LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY MODIFY COLUMN ELIGIBILITY_START_DATE
    COMMENT 'First date of the member eligibility period.';
ALTER TABLE LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY MODIFY COLUMN ELIGIBILITY_END_DATE
    COMMENT 'Last date of the eligibility period; NULL indicates no recorded end date.';
ALTER TABLE LAB_MEMBER_DB.METADATA_LAB.MEMBER_ELIGIBILITY MODIFY COLUMN STATUS
    COMMENT 'Current eligibility status of the member for the associated plan.';
-- Preserve DATE_OF_BIRTH. Production compare current comment and object identity before update.
