# Session 08 — Native-first row access and plan entitlements

Status: hands-on and assessment complete; learner-reported behavioral PASS; historical evidence partially UNKNOWN due to latency. No independent live execution.

## One-hour core
10 concepts: object roles vs entitlement roles vs functional roles; default deny.
25 implementation: reuse original six-row CLAIMS fixture and functional roles; native policy first, mapping policy comparative; database-role context probe.
10 validation: common matrix and native audit queries; delayed evidence follow-up.
5 assessment; 10 notes and PR. No routine intermediate reporting.

## Resume and prerequisites
Existing original session setup may include LAB_CLAIMS_DB.AFFILIATION.CLAIMS (two rows each PLAN_A/B, one unknown, one NULL), AFFILIATION_READ database role, LAB_PLAN_A_ANALYST, LAB_PLAN_B_ANALYST, LAB_ENT_ACTUARY, LAB_UNENTITLED, LAB_RAP_POLICY_ADMIN, LAB_ENTITLEMENT_ADMIN. Reuse if present; otherwise create missing objects using original exercise, with no consumer SELECT until policy attached. Policy admin requires database/schema USAGE and CREATE ROW ACCESS POLICY; mapping policy owner needs SELECT on mapping. Functional roles need warehouse USAGE and AFFILIATION_READ; assign to test user only. Keep secondary roles NONE except composition test. Use synthetic data only.

Native policy uses explicit CASE on PLAN_ID and entitlement roles; new plan requires policy change, not just role grant. No bypass. Database-role variant uses relative names in protected database; do not pass fully qualified names. Do not combine account and database role authorization paths inadvertently.

Original comparative policy PLAN_ISOLATION_POLICY uses EXISTS over LAB_GOVERNANCE_DB.POLICIES.PLAN_ENTITLEMENTS (ROLE_NAME VARCHAR, PLAN_ID VARCHAR, IS_ACTIVE BOOLEAN); baseline rows LAB_PLAN_A_ANALYST/A, LAB_PLAN_B_ANALYST/B, LAB_ENT_ACTUARY/A and /B, all active (actual plan strings PLAN_A/PLAN_B). Reuse if present; if absent create only for comparison. Keep owner privileges and mapping maintenance restricted. Atomic DROP/ADD policy swap on same table; never leave published table unprotected. Restore native policy after comparison.

## Common validation matrix
For each approach, tag queries LAB08_NATIVE or LAB08_MAPPING, disable cached results for comparison, use same fixture and SELECT PLAN_ID, COUNT(*) FROM LAB_CLAIMS_DB.AFFILIATION.CLAIMS GROUP BY PLAN_ID.
- A analyst: A=2, B=0; B analyst: B=2, A=0.
- Actuary: A=2/B=2; unentitled: zero; unknown and NULL invisible.
- Secondary ALL on multi-role test user: both plans; NONE restores A.
- Native revoke A entitlement from A analyst: zero with NONE; actuary still both; restore grant.
- Native inheritance: actuary inherits entitlement roles without direct user grants; inspect SHOW GRANTS. Mapping inheritance: grant A/B analyst roles to actuary, deactivate direct actuary mappings, both plans remain; restore mappings and revoke temporary inheritance.
- Mapping revoke: deactivate A analyst mapping, expect zero with NONE; restore.
- Consumer mapping read/write denied; no object SELECT means query denied even with entitlement (test only via isolated role or controlled revoke/restore).
- Restore baseline and verify policy association and role grants. Learner reported completion without remaining behavioral exceptions. Object-access denial with entitlement alone was not separately reported.

## Native audit
Run 03_audit.sql. SHOW and Information Schema are immediate operational checks; Account Usage is delayed historical evidence. Typical documented maximum latencies: grants 2h, query history 45min, access history 3h, policy references 2h; check current docs. Query/access history retention 365 days. Grant history tracks grant/revoke intervals, not every repeated grant statement; GRANTED_BY is authorizing role, not necessarily human actor. Correlate query history for actor and statement, access history for objects/policies; neither proves exact returned row identities or business approval. Policy references is association metadata, not complete historical policy body/version history. Missing/late evidence UNKNOWN, not PASS. Audit access should be scoped via native Snowflake database roles in production.

## Tradeoffs
Native: role count grows with plan/dimension; grants and inheritance are native, policy CASE grows with plan count; no mapping lookup, benchmark rather than assume speed. Mapping: flexible data-driven onboarding and many-to-many relationships, still needs role lifecycle, lookup cost and mapping integrity, approvals and change evidence. Native grant history more direct; mapping DML query/access history may not capture before/after values. Neither guarantees business approval, exact row disclosure or retention beyond native limits. Only extend if documented control requires missing evidence (e.g. longer retention or row-level before/after); no SCD2, ledger or entitlement procedures implemented.

## Assessment (10/10)
1. Which baseline best separates object access from affiliation entitlement: A table per role; B shared object role + native entitlement roles + RAP; C mapping table always; D primary role alone?
2. Select all: A SHOW for immediate checks; B Account Usage can lag; C GRANTED_BY always human actor; D inherited/secondary roles affect visibility; E empty delayed evidence proves compliance.
3. In 1–2 sentences, explain Plan C onboarding and what demonstrated gap would justify custom infrastructure.

## References
https://docs.snowflake.com/en/sql-reference/functions/is_role_in_session
https://docs.snowflake.com/en/sql-reference/functions/is_database_role_in_session
https://docs.snowflake.com/en/sql-reference/account-usage
https://docs.snowflake.com/en/user-guide/security-row-intro

## Closeout — 2026-12-10
Assessment: B; A/B/D; Plan C functional and entitlement roles, extend RAP, positive/negative tests; mapping may reduce policy changes and accelerate onboarding depending on affiliation strategy. Score 10/10 (3/3, 3/3, 4/4). Quantify onboarding frequency and change risk before adopting mapping infrastructure.

Learner resolved missing entitlement role by creating it. Later native entitlement FALSE was resolved; exact cause not confirmed (illustrative REVOKE may have been executed). Label illustrative SQL clearly. Native and mapping tests reported successful; native policy and original grants/mappings restored per exercise. Account Usage partially pending: UNKNOWN, not PASS. No independent execution, raw evidence capture or performance benchmark.

## Enterprise Governance Principles
| Principle | Implementation |
|---|---|
| Least privilege and separation of duties | Object roles, entitlement roles, policy owner and mapping administrator |
| Scope-aligned authorization | Account versus database roles |
| Default deny | Unknown and NULL plans excluded |
| Secure publication and change | Attach before grants; atomic policy swap |
| Operating effectiveness | Positive/negative tests, inheritance, secondary roles and revocation |
| Authorization integrity | Restrict mapping read/write |
| Historical accountability | Native grant, query and access history |
| Evidence freshness | Immediate inspection vs delayed Account Usage; UNKNOWN when insufficient |
| Native-first governance | Extend only for demonstrated gaps |

Repeat this principles section in future lessons.
