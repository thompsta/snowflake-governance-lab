# Session 09 — Dynamic masking and unmasking entitlements

Closeout: 2026-12-11. Assessment 10/10. Learner reported no exceptions; A1–A5 explicitly marked passed. B1/B2/C1 and audit execution not separately evidenced. No independent Snowflake execution.

## Objectives and architecture

Separate object SELECT, affiliation row visibility and sensitive column visibility. Reuse Session 08 PLAN_NATIVE_POLICY on PLAN_ID in LAB_MEMBER_DB.MASKING_LAB.MEMBERS. The six synthetic rows contain two per known plan, one unknown and one NULL. Row access is evaluated before masking. Dynamic masking changes query-time values, not stored data.

```mermaid
flowchart TD
    A[Plan A analyst] --> R[Member READ database role]
    B[Plan B analyst] --> R
    C[Enterprise actuary] --> R
    A --> P[Plan A entitlement]
    B --> Q[Plan B entitlement]
    C --> P
    C --> Q
    A --> M[Member unmask]
    C --> E[Enterprise unmask]
    E --> M
    E --> K[Claims unmask]
    R --> T[Member table]
    P --> RAP[Native row policy]
    Q --> RAP
    M --> MP[Member masking policies]
    RAP --> T
    MP --> T
```

Arrows from parent to child denote inheritance, opposite SQL GRANT direction. Entitlement roles confer no object privileges by themselves. The unentitled test persona has READ but no plan entitlement.

## Policy design and administration

Central policy definitions live in LAB_GOVERNANCE_DB.POLICIES. LAB_MASK_POLICY_ADMIN receives parent USAGE and CREATE MASKING POLICY, not member SELECT or unmasking. ACCOUNTADMIN attaches policies for this lab; production should delegate deployment authority. Privileged administrators may change controls even when not explicitly exempted by policy logic.

VARCHAR policy returns original value only when COALESCE(IS_ROLE_IN_SESSION('LAB_MEMBER_UNMASK_PII'), FALSE) is true; otherwise nine asterisks. DATE policy returns original date or NULL. Return type matches first argument. NULL masking can change analytical semantics; a constant string can collapse grouping and joins. Choose representations according to business needs and test predicates, joins and aggregation before production use.

Generic enterprise entitlement is simple but broad. Domain-specific entitlements limit scope. Hybrid hierarchy uses native inheritance: enterprise entitlement inherits member and claims entitlements, while policies reference stable domain roles. No claims masking policy was implemented; cross-domain test checks that claims entitlement does not unmask member values. No custom mapping or audit infrastructure.

## Secure publication

Inspect database/schema future grants before creating the fixture. Attach RAP and all three column associations before granting test consumer SELECT. Inspect POLICY_REFERENCES and validate under isolated consumer identities before broad publication. Scripts are interactive learning scripts, not idempotent or unattended migrations. Existing fixture should not be recreated on rerun. Session 08 native RAP and functional roles are prerequisites.

## Validation and evidence

| Test | Expected | Evidence |
|---|---|---|
| A1 Plan A | Two A rows, clear PII | Learner marked PASS |
| A2 Plan B | Two B rows, masked strings and NULL dates | Learner marked PASS |
| A3 actuary | Four known-plan rows, clear PII | Learner marked PASS |
| A4 unentitled | Zero rows | Learner marked PASS |
| A5 unknown/NULL plans | Invisible | Learner marked PASS |
| B1 revoke member unmask | Two A rows, masked | Not separately confirmed |
| B2 restore | Two A rows, clear | Not separately confirmed |
| C1 claims-only entitlement | Two B rows, member PII masked | Not separately confirmed |
| Native audit | Current associations and historical grants | UNKNOWN; no results supplied |

Secondary roles NONE isolates primary role hierarchy; ALL can expand active privileges. Session 10 explores context functions and view execution. Temporary revoke/grant exercises must restore baseline; verify before proceeding. Query tags correlate evidence; disabling cached results is for controlled tests. SHOW and Information Schema provide current evidence; Account Usage can lag. Missing evidence is UNKNOWN, not PASS. Grant history does not establish business approval or exact values returned.

## Enterprise governance principles

| Principle | Implementation |
|---|---|
| Least privilege | Domain unmask entitlements |
| Separation of duties | Policy administration independent of consumption |
| Composable authorization | Object, row and column controls |
| Default protection | Mask unless explicitly authorized |
| Secure publication | Attach before consumer grants; validate before broad release |
| Operating effectiveness | Positive, negative, revocation and cross-domain tests |
| Historical accountability | Native grant and policy inventory |
| Native-first | No custom entitlement store |

## Databricks comparison

Unity Catalog column mask functions and account group membership are rough analogues; Snowflake has session-aware native role inheritance. Tag-based masking follows in Session 12; tags alone do not enforce protection.

## Assessment

1. C (3/3): Plan A rows only, masked without unmask entitlement.
2. A, C, D (3/3): inherited entitlements, matching types, independent policy administration.
3. (4/4): extend native RAP and plan entitlements for new partner; grant member unmask only to authorized analyst functional role. Refine with separate standard/privileged functional roles, reuse existing member unmask role, and avoid claims unmask. If SSN-only visibility is required, evaluate finer-grained entitlements.

## Scripts and references

Scripts under sql/09_dynamic_masking/ cover inventory, fixture, entitlements, policy attachment, validation and audit. No independent execution or CI confirmation at closeout.

- https://docs.snowflake.com/en/user-guide/security-column-intro
- https://docs.snowflake.com/en/sql-reference/sql/create-masking-policy
- https://docs.snowflake.com/en/sql-reference/functions/is_role_in_session
- https://docs.snowflake.com/en/user-guide/tag-based-masking-policies

Next: Session 10 advanced context-aware policies.
