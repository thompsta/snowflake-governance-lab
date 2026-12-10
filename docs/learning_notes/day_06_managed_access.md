# Session 06 — Managed access and RBAC validation

Hands-on complete; assessment 9.5/10. Evidence is learner-reported, not independently executed or captured as raw output. Scripts are reconstructed from the exercises and should be reviewed before running; they are not an idempotent bootstrap.

## Concepts and outcomes
Managed access separates object maintenance from grant administration (schema owner or MANAGE GRANTS). Schema future grants override database future grants for the same object type, even with different privileges or grantees. Future grants do not backfill existing objects; revocation does not remove materialized grants.

## Architecture
Engineer owns tables; access administrator owns managed schema; consumer receives approved SELECT. Database roles represent reusable object privileges. In an affiliation architecture, centrally administered row access policies and plan entitlements complement RBAC.

## Validation
Learner reported six managed-access behavioral tests passed, future grant precedence/backfill/cleanup behaved as expected, RBAC-004–008 passed, intentional unauthorized direct grant failed the allowlist and remediation restored PASS. These controls are scoped, not a complete effective-access audit.

## Discovery
RESULT_SCAN(LAST_QUERY_ID()) and captured query ID variable failed; explicit query ID worked. Pipe operator worked for all revised controls. Root cause unconfirmed. Prefer pipe chains for immediate metadata evaluation; persist evidence for historical reporting. Treat failed collection or empty expected inventory as UNKNOWN.

## Assessment
1. B — 3/3.
2. B, C, E — 3/3.
3. Schema future grants, monitoring grants/inheritance against standards, unauthorized grant detection, plan-specific roles and row filters — 3.5/4. Explicit managed access and separation of schema/table ownership were missing.
Total 9.5/10.

## Enterprise implications
Avoid unrestricted consumer future grants on unvalidated build assets. Deterministic controls decide compliance; AI interprets evidence. Validate inheritance, metadata visibility and effective policy coverage before production use.

References: https://docs.snowflake.com/en/sql-reference/operators-flow ; https://docs.snowflake.com/en/user-guide/security-access-control-configure
