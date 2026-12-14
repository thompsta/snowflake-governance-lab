# Session 13 — Metadata-driven row access and enforcement assurance

## Objectives and evidence
Learner completed final assessment (8/10), no exceptions reported. Individual live test outputs, cleanup, and committed scripts are not independently verified. Expected results below are not observed evidence. Native tag-based RAP requires Enterprise Edition; verify availability in the account. Multiple tag policy composition is preview per official guide.

## Architecture
A trusted canonical PLAN_ID determines affiliation; ROW_ACCESS_PROFILE describes required protection, not the plan itself. Descriptive classification is not authorization. Schema inheritance applies to new assets, but policy resolution requires matching names and types. Alias tuples allow reuse across schemas; no match means no enforcement, multiple matches produce runtime error. Direct RAP takes precedence. Keep masking and RAP tags separate. Default deny unknown/null plans.

```mermaid
flowchart TD
 A[LAB_PLAN_A_ANALYST] --> R[LAB_MEMBER_DB.RAP_LAB_READ]
 B[LAB_PLAN_B_ANALYST] --> R
 C[LAB_ENT_ACTUARY] --> R
 D[LAB_UNENTITLED] --> R
 A --> EA[LAB_PLAN_A_ENTITLEMENT]
 B --> EB[LAB_PLAN_B_ENTITLEMENT]
 C --> EA
 C --> EB
 R --> T[ELIGIBILITY / ALIAS / NEW]
 EA --> P[RAP_PLAN_ISOLATION_V1]
 EB --> P
 G[Schema ROW_ACCESS_PROFILE] --> P
 P --> T
 X[ELIGIBILITY_MISMATCH: no consumer grant]
```

Database role supplies object privileges; functional roles compose job access and independent data entitlements. No future or all-table grants. Temporary test access only after metadata review, then revoke. Inspect inherited privileges and future grants at database and schema scope; SHOW GRANTS ON TABLE alone does not prove effective denial.

| Persona | Canonical/alias expected rows | New expected rows |
|---|---:|---:|
| Plan A | 2 | 1 |
| Plan B | 2 | 1 |
| Enterprise | 4 | 2 |
| Unentitled | 0 | 0 |

Mismatch must remain inaccessible. Verify combined email masking and row isolation with a non-unmask persona. RAP runs before masking; use separate columns. Test ambiguous signatures, wrong types, null/unknown identifiers, new assets, and direct overrides in isolated fixtures before production rollout.

## Reusable compliance
RAP-001 profile assignment; RAP-002 signature; RAP-003 effective approved policy; RAP-004 unauthorized override; RAP-005 behavioral tests. Collect native metadata once and evaluate independently. The scoped SQL example implements RAP-002 using expected fixture inventory, alias configuration and collected columns. Other controls are manual evidence inspection/test scripts, not a fully automated evaluator. For enterprise reuse, parameterize scope and alias tuples, collect fully qualified keys and run IDs, reconcile collection errors, missing inventory, duplicate keys and freshness; use the shared results contract. A successful query or tag assignment is not PASS. Partial visibility remains UNKNOWN. Account Usage is historical, not an immediate publication gate. No custom infrastructure required.

## Lifecycle and learner reflection
Q1 B correct. Q2 B,C,D,F,V (V treated as typo); correct A,B,C,D,F,H,I. Q3 learner proposed updating aliases and validation together and maintaining repeatable regression fixtures for every signature. Add explicit publication hold and continuous protection during migration. Inventory affected assets and confirm trusted semantics; quarantine 40 mismatches; version policy and alias configuration; test old/new signatures and collision cases; review replacement and rollback; use documented single-statement FORCE replacement where supported and validated, rather than unset/set exposure window. Revalidate all affected assets and release only on PASS. Roll back safely or keep access blocked. Tag value changes can also require coordinated policy removal; never do so on exposed assets.

## Execution order
01 setup, 02 policy, 03 signature, 05 evidence, 04 controlled grants, 06 behavioral tests, 07 cleanup. Stop on errors. Existing lab objects should be inspected rather than recreated. Direct fallback is commented and must not be mixed with native experiment. Combined masking and override/ambiguity tests require additional manual setup; record UNKNOWN until verified.

## Architecture alignment
ARCH-001/002 native SQL; ARCH-003/004 deterministic checks and evidence; ARCH-005 versioned aliases; ARCH-006 agents explain results only; ARCH-007/008 common reporting and native metadata; ARCH-009 no external services; ARCH-010 least privilege; ARCH-011–013 scope-independent design, separate collection/evaluation, coverage reconciliation. Databricks comparison: centralized row filters and tag-driven controls share the intent/enforcement distinction, but platform-specific signature and precedence semantics must be tested.

## References
- https://docs.snowflake.com/en/user-guide/tag-based-row-access-policies
- https://docs.snowflake.com/en/sql-reference/sql/create-row-access-policy
- https://docs.snowflake.com/en/user-guide/tag-based-policies
