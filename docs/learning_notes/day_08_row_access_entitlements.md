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

## Detailed technical reference

### 1. Control objective and architecture

A canonical claims table contains multiple affiliations. Object access answers whether a query may execute; row authorization answers which records it may return. Functional roles represent job responsibilities, database roles bundle object privileges, and entitlement roles represent business authorization. An entitlement role alone does not confer SELECT. An object role alone does not confer visibility.

```mermaid
flowchart TD
    A[Plan A analyst] --> O[AFFILIATION_READ database role]
    B[Plan B analyst] --> O
    C[Enterprise actuary] --> O
    D[Unentitled consumer] --> O
    A --> E[Plan A entitlement]
    B --> F[Plan B entitlement]
    C --> E
    C --> F
    O --> T[Canonical claims table]
    E --> P[Native row access policy]
    F --> P
    P --> T
```

Arrows from functional roles indicate inheritance, not SQL GRANT direction. SQL grants the child role to the parent role. All four consumers have identical object privileges; the unentitled consumer receives zero rows rather than a permission error.

### 2. Synthetic fixture and responsibilities

| Claim | Plan | Amount |
|---|---|---:|
| 1001 | PLAN_A | 250 |
| 1002 | PLAN_A | 750 |
| 2001 | PLAN_B | 500 |
| 2002 | PLAN_B | 1200 |
| 9001 | PLAN_UNKNOWN | 300 |
| 9002 | NULL | 400 |

| Role | Responsibility |
|---|---|
| LAB_PLAN_A_ANALYST | Plan A consumption |
| LAB_PLAN_B_ANALYST | Plan B consumption |
| LAB_ENT_ACTUARY | Cross-plan consumption |
| LAB_UNENTITLED | Negative test persona |
| LAB_PLAN_A_ENTITLEMENT / LAB_PLAN_B_ENTITLEMENT | Data-level authorization |
| LAB_CLAIMS_DB.AFFILIATION_READ | Database/schema USAGE and table SELECT |
| LAB_RAP_POLICY_ADMIN | Policy definition and ownership |
| LAB_ENTITLEMENT_ADMIN | Comparative mapping maintenance |
| ACCOUNTADMIN | Lab provisioning only; use delegated deployment authority in production |

Before publishing, inspect existing grants, future grants and policy associations. A managed access schema centralizes grant authority but does not automatically guarantee row isolation. Attach and verify protection before granting consumer access; use an isolated test identity to validate behavior before broad publication.

### 3. Native policy implementation

```sql
CREATE ROW ACCESS POLICY LAB_GOVERNANCE_DB.POLICIES.PLAN_NATIVE_POLICY
    AS (P VARCHAR)
    RETURNS BOOLEAN ->
        CASE P
            WHEN 'PLAN_A' THEN
                COALESCE(IS_ROLE_IN_SESSION('LAB_PLAN_A_ENTITLEMENT'), FALSE)
            WHEN 'PLAN_B' THEN
                COALESCE(IS_ROLE_IN_SESSION('LAB_PLAN_B_ENTITLEMENT'), FALSE)
            ELSE FALSE
        END;
```

The signature binds the table PLAN_ID to P. The policy is reusable across compatible tables. CASE explicitly allows known affiliations and denies unknown or NULL values. COALESCE treats indeterminate role evaluation as false. There is no implicit administrator bypass in this policy expression; privileged administrators may nevertheless have authority to change the control.

Policy creation is distinct from attachment. DESCRIBE inspects the definition; POLICY_REFERENCES inspects association and status; behavioral tests establish operating effectiveness. A policy owner needs CREATE ROW ACCESS POLICY on the schema and appropriate parent USAGE. Attachment requires appropriate policy and object privileges; ACCOUNTADMIN is used only for this lab.

### 4. Role context and scope

CURRENT_ROLE identifies the primary account role. IS_ROLE_IN_SESSION evaluates active account-role hierarchy, including inherited and active secondary roles. Database roles cannot be activated directly; they are inherited through account roles. IS_DATABASE_ROLE_IN_SESSION uses a relative database-role name, resolved against database context (protected object's database in the policy scenario). The learner reported the relative/qualified-name and secondary-role probes behaved as expected.

| Pattern | Use case | Trade-off |
|---|---|---|
| Account entitlement | Consistent enterprise affiliation access | Broad scope; fewer duplicated roles |
| Database entitlement | Independent domain authorization | More roles and grants |
| Hybrid | Enterprise role inherits domain database entitlements | Central assignment with domain-local evaluation |

Database-role-aware sharing is a future design option, not validated in this session. Account-role context in consumer shared-object scenarios differs from local access; validate sharing restrictions in Session 29. No database-role RAP was deployed in Session 08.

### 5. Comparative mapping architecture

```sql
CREATE ROW ACCESS POLICY LAB_GOVERNANCE_DB.POLICIES.PLAN_ISOLATION_POLICY
    AS (ROW_PLAN_ID VARCHAR)
    RETURNS BOOLEAN ->
        EXISTS (
            SELECT 1
            FROM LAB_GOVERNANCE_DB.POLICIES.PLAN_ENTITLEMENTS AS E
            WHERE E.PLAN_ID = ROW_PLAN_ID
                AND E.IS_ACTIVE = TRUE
                AND IS_ROLE_IN_SESSION(E.ROLE_NAME)
        );
```

The policy owner reads the mapping using owner privileges; consumers do not need direct access. The mapping administrator maintains records but should not own policy logic. Active mappings for the two analysts and both actuary affiliations provide equivalent baseline visibility. Deactivating the analyst mapping denies its rows without changing native entitlement membership. Conversely, native REVOKE affects the native policy path, not an independent functional-role mapping. Avoid competing authorization sources unless composition is intentional.

For a published table, use a single ALTER TABLE with DROP ROW ACCESS POLICY and ADD ROW ACCESS POLICY. Separate statements create an exposure window. Atomic replacement avoids an intermediate unprotected state, but does not establish correctness of the replacement; validate before and after deployment.

### 6. Operating effectiveness and evidence

| Test | Expected | Learner evidence |
|---|---|---|
| A analyst, secondary NONE | A=2, B=0, total amount 1000 | Reported pass |
| B analyst, secondary NONE | B=2, A=0, total amount 1700 | Reported pass for counts |
| Actuary | A=2, B=2 | Reported pass |
| Unentitled | Query succeeds, zero rows | Reported pass |
| Unknown / NULL | No visibility | Reported pass |
| A analyst, secondary ALL | Four rows on multi-role lab identity | Reported pass |
| Mapping inheritance | Actuary retains four rows after direct mappings disabled and analyst roles inherited | Reported pass |
| Mapping revocation | Zero rows, native role still active | Reported pass after discrepancy resolved |
| Native revocation | Analyst zero, actuary four | Reported pass |
| Mapping SELECT / UPDATE by analyst | Permission denied | Reported pass |
| Entitlement without object SELECT | Query denied | Not separately reported |
| Historical audit completeness | Evidence available after latency | Partially UNKNOWN |

These are learner-reported outcomes, not captured query result artifacts. The multi-role test user intentionally has more access than a typical consumer. Production testing should use representative identities, least privilege, negative cross-plan predicates, and controlled secondary-role settings. Read tests do not establish write-side isolation.

### 7. Native audit evidence and limitations

| Source | Question answered | Typical maximum latency used in lesson |
|---|---|---|
| SHOW GRANTS | Current grant relationships | Current state |
| Information Schema POLICY_REFERENCES | Current policy association | Current state |
| GRANTS_TO_ROLES | Grant/revoke lifecycle | 120 min |
| GRANTS_TO_USERS | User assignment lifecycle | 120 min |
| QUERY_HISTORY | Actor, primary role, statement, execution status | 45 min |
| ACCESS_HISTORY | Objects and policies referenced | 180 min |
| Account Usage POLICY_REFERENCES | Centralized association inventory | 120 min |

Latency figures are lesson reference values, not freshly verified guarantees. Access History requires Enterprise Edition or higher. Query and access history typically retain 365 days. GRANTED_BY is an authorizing role, not necessarily the human actor. Correlate QUERY_ID between query and access history; reconstruct role inheritance at the relevant time when evaluating historical effective access. Neither query history nor access history proves exact returned rows, business approval, or every mapping before/after value.

PASS requires sufficient positive evidence; FAIL requires evidence of noncompliance; UNKNOWN means insufficient evidence. Both FAIL and UNKNOWN should block preventive publication when the missing control is required. Historical monitoring latency does not invalidate separately completed immediate behavioral tests.

### 8. Architecture decision and affiliation onboarding

Decision: retain native account-role entitlement policy as the baseline. For Plan C, create functional and entitlement roles, grant object access appropriately, extend the policy with an explicit Plan C condition, and validate positive, cross-plan negative, unknown/NULL and revocation cases before publication. A mapping table can avoid policy edits for new affiliations, but requires data integrity, controlled changes, lifecycle management and evidence of authorization decisions.

Consider mapping when onboarding frequency, effective dates, complex many-to-many relationships or policy deployment overhead demonstrate a meaningful gap. Benchmark both approaches on representative volumes; no performance result was measured here. Native grant history avoids duplicating a grant ledger. Additional archival, approval integration or mapping history should be requirement-driven rather than assumed.

### 9. Troubleshooting and operational checklist

- Missing role: SHOW ROLES before changing privileges. The learner resolved the initial error by creating LAB_PLAN_A_ENTITLEMENT.
- Unexpected FALSE: inspect CURRENT_ROLE, CURRENT_SECONDARY_ROLES and SHOW GRANTS OF ROLE. Restore only a verified missing grant. The later discrepancy was resolved, but its exact cause was not confirmed.
- Unexpected empty results: distinguish object denial from policy filtering, inspect policy association and role context.
- Delayed Account Usage: record UNKNOWN and revisit after the applicable latency window.
- Final baseline: PLAN_NATIVE_POLICY attached; original entitlement grants and mapping records active; temporary analyst inheritance and database-role grant removed; query tag/cache overrides reset. Comparative objects retained for learning.

### 10. Reference scripts

Run sections individually in the synthetic lab; these are not unattended migration scripts.

- [00_inventory.sql](../../sql/08_row_access_entitlements/00_inventory.sql): inspect existing state.
- [01_native.sql](../../sql/08_row_access_entitlements/01_native.sql): native policy and guarded publication examples.
- [02_database_role.sql](../../sql/08_row_access_entitlements/02_database_role.sql): database role context probe.
- [03_audit.sql](../../sql/08_row_access_entitlements/03_audit.sql): current and historical evidence.
- [04_mapping_comparison.sql](../../sql/08_row_access_entitlements/04_mapping_comparison.sql): comparative policy, tests and restoration.

### 11. Further reading

- [Row access policies](https://docs.snowflake.com/en/user-guide/security-row-intro)
- [IS_ROLE_IN_SESSION](https://docs.snowflake.com/en/sql-reference/functions/is_role_in_session)
- [IS_DATABASE_ROLE_IN_SESSION](https://docs.snowflake.com/en/sql-reference/functions/is_database_role_in_session)
- [GRANTS_TO_ROLES](https://docs.snowflake.com/en/sql-reference/account-usage/grants_to_roles)
- [GRANTS_TO_USERS](https://docs.snowflake.com/en/sql-reference/account-usage/grants_to_users)
- [QUERY_HISTORY](https://docs.snowflake.com/en/sql-reference/account-usage/query_history)
- [ACCESS_HISTORY](https://docs.snowflake.com/en/sql-reference/account-usage/access_history)
- [POLICY_REFERENCES](https://docs.snowflake.com/en/sql-reference/account-usage/policy_references)
