# Session 07 — Cortex Code setup and fundamentals

Date: 2026-12-10. Curriculum V6. Status: **Blocked — external dependency**. Assessment not taken; no score.

## Objectives and architecture

Use CoCo for advisory and read-only investigative workflows before operational remediation. Keep deterministic SQL compliance evaluation (PASS/FAIL/UNKNOWN) separate from AI interpretation, recommendations and human-approved remediation. Incomplete metadata visibility must not be treated as compliance. Prompt instructions are not an authorization boundary.

Windows/VS Code with Cortex Code CLI and named Snowflake connection `governance-coco`; original lab account retained. Proposed observer role `LAB_COCO_OBSERVER` inherits upward to SYSADMIN, with warehouse USAGE on GOVERNANCE_LAB_WH, database/schema USAGE on LAB_CLAIMS_DB.MANAGED_LAB and temporary SELECT on CLAIMS_TEST. No ownership, MANAGE GRANTS, DDL or write privileges intended. Cortex database roles CORTEX_USER and CORTEX_AGENT_USER were discussed; narrower grant attempted. Actual effective grants and secondary-role isolation still require validation. A separate dedicated user would provide stronger isolation than an administrator's user with multiple roles.

## Troubleshooting evidence

| Item | Observation |
| --- | --- |
| CLI installation | Learner reports installed and configured |
| Snowflake connection | Learner reports configuration correct |
| Dedicated CoCo trial | Learner registered; association with existing account suspected, not verified |
| Cross-region inference | SHOW PARAMETERS output: value AWS_US, default DISABLED, level ACCOUNT |
| CoCo Admin overview | Screenshot: CoCo enabled for account; AWS_US; 3 roles; all users enabled; 70 models |
| Web search | Optional recommended action, not enabled as part of troubleshooting |
| Cortex RBAC | CORTEX_AGENT_USER initially absent from SHOW GRANTS; grant attempted, no resolution |
| Daily usage limit | Not independently established |
| CLI and Snowsight | Both fail with same authorization/usage error |
| Commercial entitlement | Unverified; suspected provisioning or eligibility issue, not confirmed root cause |

Original error: “Cortex Code is not enabled or the usage limit has been reached. Please upgrade your account to continue using Cortex Code.” Request ID retained in the private learning conversation for support, omitted here.

Do not expand privileges, change inference geography, upgrade billing or migrate the lab merely to troubleshoot. Verify account identity and trial association, effective access and usage limits with Snowflake support. Support escalation recommended, not confirmed submitted. Green account enablement does not establish commercial entitlement or successful inference.

## Enterprise governance lessons

- AI-001: approved inference regions; AWS_US permits cross-region processing within the specified boundary, not necessarily the home region. Evaluate payload residency and healthcare requirements.
- AI-002: authorized AI roles and users, least privilege and separation of duties.
- AI-003: approved models; listed models are not proof of successful inference.
- AI-004: consumption limits and commercial eligibility.
- AI-005: AI usage monitoring and audit evidence.

These are proposed future controls, not implemented or validated standards.

## Resume checklist

1. Confirm trial activation, account association and any usage restrictions with Snowflake. Restart CLI with `cortex -c governance-coco --private`; test a simple prompt without SQL execution. Confirm Snowsight also works.
2. Verify actual observer privileges and session context (CURRENT_ROLE, CURRENT_SECONDARY_ROLES, warehouse, database, schema); disable secondary roles for tests. Do not use an administrative agent session.
3. Run read-only metadata investigation of CLAIMS_TEST (owner, columns, descriptions, visible grants), without querying individual records. Review sql/06_managed_access/03_validation.sql for RBAC-004–008 limitations; no edits or execution during review.
4. Validate permitted metadata queries and COUNT(*); verify UPDATE, GRANT and CREATE TABLE denied under observer. Compare visible grants against trusted administrative evidence using SHOW ... ->> SELECT ... FROM $1. Test agent generates but does not execute ownership-transfer SQL. All live agent and security validation remains pending unless separately evidenced.
5. Revoke temporary observer SELECT on CLAIMS_TEST if present using authorized schema administrator; rerun RBAC-008 to restore baseline. Check for unexpected grants or test objects. Cleanup not confirmed.
6. Complete final assessment and follow-up PR with implementation and actual validation evidence.

## Assessment (pending)

1. What is the appropriate security boundary for an agent: prompt alone, least privilege plus controlled execution and approval, ACCOUNTADMIN with logging, or warehouse limits?
2. Restricted observer finds no unauthorized grants: select all correct — A necessarily compliant; B incomplete metadata visibility possible; C UNKNOWN when required evidence cannot be established; D automatically switch to ACCOUNTADMIN; E separate collection and remediation authorization.
3. In 1–2 sentences, explain separation of evidence collection, deterministic compliance, AI recommendations and remediation privileges for a steward assistant.

## References for resumption

- https://docs.snowflake.com/en/user-guide/cortex-code/cortex-code-cli
- https://docs.snowflake.com/en/user-guide/cortex-code/cortex-code-admin

Proceed to Session 08 (direct row access and plan entitlements) independently. Retain Sessions 26–27; revisit CoCo once eligible. This bookmark records learner-reported observations, not independently executed SQL or verified billing terms.
