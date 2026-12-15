-- Optional open preview. Synthetic isolated objects only.
SHOW PARAMETERS LIKE 'FEATURE_COMMENT_PROPAGATION' IN ACCOUNT;
-- Stop if unavailable/disabled. Account administrator may enable only after approval:
-- ALTER ACCOUNT SET FEATURE_COMMENT_PROPAGATION = 'ENABLED';
-- Record original setting; restore only if explicitly authorized.
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES NONE;
USE WAREHOUSE GOVERNANCE_LAB_WH;
CREATE SCHEMA IF NOT EXISTS LAB_MEMBER_DB.COMMENT_LAB WITH MANAGED ACCESS;
SHOW FUTURE GRANTS IN DATABASE LAB_MEMBER_DB;
SHOW FUTURE GRANTS IN SCHEMA LAB_MEMBER_DB.COMMENT_LAB;
-- Review grants before continuing; stop if unintended access.
USE SCHEMA LAB_MEMBER_DB.COMMENT_LAB;
CREATE TABLE COMMENT_SOURCE (MEMBER_ID NUMBER);
INSERT INTO COMMENT_SOURCE VALUES (101);
CREATE VIEW V_DIRECT AS SELECT MEMBER_ID AS ID FROM COMMENT_SOURCE;
CREATE VIEW V_TRANSFORMED AS SELECT HASH(MEMBER_ID) AS ID FROM COMMENT_SOURCE;
CREATE VIEW V_OVERRIDE (ID COMMENT 'Locally approved identifier definition')
    AS SELECT MEMBER_ID FROM COMMENT_SOURCE;
CREATE VIEW V_OVERRIDE_CHILD AS SELECT ID FROM V_OVERRIDE;
CREATE TABLE CTAS_COPY AS SELECT MEMBER_ID FROM COMMENT_SOURCE;
ALTER TABLE COMMENT_SOURCE MODIFY COLUMN MEMBER_ID COMMENT 'Plan-scoped member identifier';
-- Poll after propagation (up to ten minutes); do not assume synchronous success.
SELECT TABLE_NAME, COLUMN_NAME, COMMENT
FROM LAB_MEMBER_DB.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'COMMENT_LAB'
ORDER BY TABLE_NAME, ORDINAL_POSITION;
SELECT SYSTEM$GET_COLUMN_COMMENT_PROPAGATION_SOURCE(
    'LAB_MEMBER_DB.COMMENT_LAB.V_DIRECT.ID') AS PROPAGATION_SOURCE;
-- Expected direct view inherits; transformed and CTAS do not.
-- Override and child retain local definition.
ALTER TABLE COMMENT_SOURCE MODIFY COLUMN MEMBER_ID COMMENT 'Identifier assigned within a health plan';
-- Repeat inspection after propagation; direct changes, override branch remains.
-- NULL provenance alone is ambiguous; failed/pending collection UNKNOWN.
-- Optional cleanup only after reviewing scope:
-- DROP SCHEMA LAB_MEMBER_DB.COMMENT_LAB;
-- Disabling propagation does not remove existing propagated comments.
