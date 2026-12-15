# Session 14 — Composable ABAC and enforcement validation

Assessment: 10/10 (B; A,B,C,D,F,G,H; architecture judgment 4/4). Learner reported no exceptions. Individual query results and committed SQL execution have not been independently verified.

## Concepts and RBAC

RBAC grants object access; RAP restricts rows; masking transforms values. Tags activate native policies but tag coverage is not effective enforcement coverage. Direct masking takes precedence over tag-based masking; RAP evaluates before masking. Table and view RAPs can both restrict access. Restrictive AND and permissive OR are explicit Boolean choices inside policy logic, not automatic stacking of same-type policies. Default deny unknown/null affiliation. Session 13 tag-based RAP requires matching signature and supported feature; direct RAP is a documented fallback.

```mermaid
flowchart TD
 A[Plan A analyst] --> EA[Plan A entitlement]
 B[Plan B analyst] --> EB[Plan B entitlement]
 E[Enterprise actuary] --> EA
 E --> EB
 E --> U[LAB14_PHI_UNMASK]
 A --> R[ABAC_LAB_READ database role]
 B --> R
 E --> R
 N[Unentitled test role] --> R
 R --> T[MEMBER_ELIGIBILITY SELECT]
 EA --> P[Row access policy]
 EB --> P
 U --> M[Email masking policy]
 T --> P --> M --> Q[Authorized result]
```

Arrows from functional roles indicate inherited roles. Database role grants object access, not affiliation entitlement. Secondary roles ALL can add entitlements; NONE isolates primary role inheritance. Use dedicated test identities, inspect actual session roles, and never infer ALL results from primary role alone.

## Runbook

Scripts in sql/14_composable_abac. Use synthetic data only. Run 01, 02, then 04 before 03; inspect inherited and future grants at schema and database levels before granting test access. Run 05, 06, 04 again and 07. Stop on unexpected access or missing policy evidence. Do not rerun CREATE blindly. Feature status, edition and privileges require live verification. Test roles require authorized user assignments from earlier sessions.

| Context (secondary NONE) | Rows | Masked | Unmasked | Plans |
|---|---:|---:|---:|---|
| Plan A | 2 | 2 | 0 | A |
| Plan B | 2 | 2 | 0 | B |
| Enterprise | 4 | 0 | 4 | A,B |
| Unentitled | 0 | 0 | 0 | none |
| Plan A with direct override | 2 | 0 | 2 | A |
| Plan A after override removal | 2 | 2 | 0 | A |

All cases must deny Plan C and NULL. These are expected outcomes, not observed results. Override deliberately exposes synthetic email only; remove immediately, verify restored protection. If interrupted, remove direct override before any further test access. Inspect policy references and effective tag before/during/after override. Tag presence can remain unchanged despite insecure direct policy. For production, use expand–migrate–contract, dependency inventory, approved exceptions and regression before rollout.

## Reusable evaluators

Separate native evidence collection (Information Schema, SHOW, policy/tag references; delayed Account Usage for history) from deterministic set-based controls and reporting. Use fully qualified identities, run IDs, control versions, expected scope and evidence timestamps. Reconcile missing/invisible assets and collection failures. No empty-result PASS. Preserve shared compliance-results-contract v1; never log sensitive values.

| Control | Requirement |
|---|---|
| ABAC-001 | Effective RAP and signature |
| ABAC-002 | Effective masking per required column |
| ABAC-003 | No unauthorized direct override |
| ABAC-004 | Affiliation isolation regression |
| ABAC-005 | Sensitive value regression |
| ABAC-006 | Role composition validation |
| ABAC-007 | Restricted prepublication grants |

07 is a self-contained gate decision fixture (PASS, FAIL, UNKNOWN, missing, duplicate, stale). It is not a deployed evaluator. Aggregate column evidence only after reconciling expected columns; reject stale, duplicate, incomplete and mismatched-version evidence. Exemptions do not implicitly pass security gates.

## Preventive architecture and prototype

```mermaid
flowchart TD
 I[Ingest canonical synthetic asset] --> B[Restricted managed access build schema]
 B --> C[Native discovery and classification]
 C --> P[Native tags RAP masking DMFs]
 P --> E[SQL evaluator and shared results]
 E --> G{All required controls fresh PASS?}
 G -->|No| R[Restricted and steward remediation]
 R --> E
 G -->|Yes| A[Authorized publication procedure]
 A --> U[Approved consumer grants]
 T[Native scheduled task and pipeline calls] --> E
 E --> S[Scorecards and steward actions]
```

Managed access does not automatically prevent future grants; explicitly inspect effective privileges. No general consumer access before publication. Use native classification mappings where appropriate; trusted canonical contracts determine affiliation and semantic tokenization. Classification is asynchronous and probabilistic. No custom DDL listener or external service; scheduled metadata discovery plus pipeline calls, daily full reconciliation. LAST_ALTERED alone misses central dependency changes.

Reuse LAB_GOVERNANCE_DB: POLICIES for enforcement; COMPLIANCE for evidence, set-based evaluators, SP_EVALUATE_ASSETS, SP_PUBLISH_ASSET and native tasks; REPORTING for shared results, readiness and scorecards. Temporary evidence tables preferred; persist justified run and result metadata. Git reviewed SQL migrations, no Terraform or required Python. Owner-rights procedures cannot impersonate arbitrary consumer roles; use dedicated test execution contexts. Publisher must allowlist assets and roles, verify current identity/dependencies/freshness and serialize governed changes; validation plus grant is not atomic. Published assets require preventive change controls as well as detective reconciliation.

Business value: faster trusted data delivery, repeatable affiliation onboarding, reduced exposure risk, actionable stewardship and minimal infrastructure. Measure publication lead time, effective coverage, evidence freshness, remediation time, blocked attempts and credits per evaluation; baseline before targets. No claim of measured savings or regulatory compliance. Prototype plan in PR #24; Session 23 publication, 24 evidence, 25 deployment/review, 30 end-to-end demo. No prototype deployment yet.

## Learner assessment and operating model

Learner proposed SQL inspection of actual policies and failed standards, DG Consultant remediation coordination with stewards and engineers, restricted ingestion schema, classification, test-role entitlements before consumer grants, positive/negative and regression tests for policy changes. Full credit. Refinements: separate UNKNOWN from observed FAIL; use dependency-driven regression plus periodic full reconciliation; segregate evaluator, policy administrator and publisher privileges. Consultants coordinate findings, stewards confirm semantic requirements, engineers implement approved changes, security/platform authorize sensitive enforcement and release. AI explains authoritative evidence, not authorization.

## References for live verification

- https://docs.snowflake.com/en/user-guide/tag-based-masking-policies
- https://docs.snowflake.com/en/user-guide/security-row-intro
- https://docs.snowflake.com/en/sql-reference/functions/policy_references
- https://docs.snowflake.com/en/sql-reference/functions/is_role_in_session

No independent live execution or feature-status verification in closeout. Keep synthetic fixtures restricted and remove test grants when finished.
