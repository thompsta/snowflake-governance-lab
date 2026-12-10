# Session 05 — Database roles and grants

## Outcome and evidence
Hands-on complete (34/34 exercises; checkpoint 05.5 completion assumed from no exceptions reported). Learner-reported security tests: 23/23 PASS (3 native boundaries, 9 migration, 11 effective access). Assessment: 9.5/10, 9/10, 8.5/10, 8/10, final 10/10; cumulative 45/50 (90%). No independent execution of committed SQL or raw query evidence. Exception-free reporting does not establish formal compliance; evidence freshness and completeness remain unverified.

## Reference guide
Account roles are activatable, assignable to users, and can compose cross-database and warehouse access. Database roles cannot be independently activated or granted directly to users; their privileges are scoped to their containing database. Database roles automatically receive database USAGE. Schema USAGE does not imply SELECT. Existing-table grants do not cover future tables.

| Role | Purpose |
|---|---|
| FR | Business persona (who) |
| AR | Reusable access composition and compute |
| CORE_USAGE | Namespace access |
| CORE_READ | SELECT plus inherited namespace |
| CORE_WRITE | INSERT, UPDATE, DELETE plus inherited namespace; unattached |
| ER (planned) | Policy visibility entitlement |

```mermaid
flowchart TD
  C[Claims analyst] --> CA[Claims access role]
  E[Enterprise analyst] --> CA
  E --> MA[Member access role]
  M[Member analyst] --> MA
  CA --> CR[Claims CORE_READ]
  MA --> MR[Member CORE_READ]
  CA --> W[Warehouse USAGE]
  MA --> W
  CR --> CU[Claims CORE_USAGE]
  MR --> MU[Member CORE_USAGE]
  CR --> CT[Claims SELECT]
  MR --> MT[Member SELECT]
  CW[Claims CORE_WRITE] --> CU
  MW[Member CORE_WRITE] --> MU
```
Arrows point from receiving role to inherited role or privilege. READ and WRITE do not inherit one another. WRITE roles remain unassigned; inventory them without treating their existence as unauthorized analyst access.

## Migration and rollback
```mermaid
flowchart LR
  A[Capture direct grants] --> B[Attach replacement database roles]
  B --> C[Isolated test role]
  C --> D{Positive and negative tests pass?}
  D -->|Yes| E[Revoke redundant direct grants]
  E --> F[Validate existing consumers]
  D -->|No| G[Stop and investigate]
  F -->|Failure| H[Restore baseline grants]
  F -->|Success| I[Remove temporary role]
```
Disable secondary roles and inspect PUBLIC. Existing direct grants can conceal a broken replacement path. Grant changes are not an atomic migration: restore baseline with compensating GRANT statements, validate, then optionally detach replacement. Run SQL individually in VS Code; intentional denials are not script failures to remediate by broadening access.

## Context and validation
Use CURRENT_ROLE(), CURRENT_SECONDARY_ROLES(), IS_ROLE_IN_SESSION and IS_DATABASE_ROLE_IN_SESSION. For direct database-role context tests set USE DATABASE explicitly and use the relative role name. Secondary ALL may activate administrative roles in the trial identity, so it is not an isolated test.

| Consumer (secondary NONE) | Claims SELECT | Member SELECT | Modification |
|---|---|---|---|
| Claims analyst | Yes | No | Denied |
| Member analyst | No | Yes | Denied |
| Enterprise analyst | Yes | Yes | Denied |

Native boundary tests denied cross-database privilege grants, warehouse grants to database roles and cross-database database-role inheritance. READ naming restrictions are organizational controls, not native constraints.

## Evidence and recursive governance
```mermaid
flowchart TD
  A[Declared versioned standard] --> E[Deterministic evaluator]
  B[SHOW GRANTS / ACCOUNT_USAGE] --> C[Normalize typed role edges]
  C --> D[Recursive closure and object grants]
  D --> E
  E --> P[PASS / FAIL / UNKNOWN]
  P --> S[Scorecard and steward assistant]
```
Observed grants are not effective session access. Traverse parent grantee to child granted role, matching role name and type. Preserve paths for remediation; deduplicate privileges for inventory. Account Usage can lag up to 120 minutes. Depth cap 20 is a lab safeguard; detect truncation. PUBLIC, secondary roles, policy context and other authorization paths are outside this prototype. Verified violations can establish FAIL; no violations plus incomplete evidence is UNKNOWN. AI explains findings rather than inventing compliance outcomes.

RBAC-004 prohibits direct table grants on account access roles; RBAC-005 prohibits direct modification grants on database READ roles; RBAC-006 checks inherited modification privileges in the primary analyst role closure. Existing RBAC-001–003 remain applicable; 004 further restricts direct table SELECT. These are draft scoped controls, not a complete write-capability detector.

## Affiliation design (future)
```mermaid
flowchart TD
  A[Plan A analyst] --> EA[Plan A visibility entitlement]
  B[Plan B analyst] --> EB[Plan B visibility entitlement]
  E[Enterprise actuary] --> EA
  E --> EB
  EA --> P[Row access policy]
  EB --> P
  P --> T[Canonical claims table]
```
Separate object SELECT from row visibility. A plan analyst sees only its plan; approved actuaries see both. Separate visibility entitlements avoid inheriting unrelated persona privileges. Test entitlement aggregation and masking context in later sessions. No policies deployed here.

## References
- [Access control overview](https://docs.snowflake.com/en/user-guide/security-access-control-overview)
- [CREATE DATABASE ROLE](https://docs.snowflake.com/en/sql-reference/sql/create-database-role)
- [GRANT DATABASE ROLE](https://docs.snowflake.com/en/sql-reference/sql/grant-database-role)
- [IS_DATABASE_ROLE_IN_SESSION](https://docs.snowflake.com/en/sql-reference/functions/is_database_role_in_session)
- [GRANTS_TO_ROLES](https://docs.snowflake.com/en/sql-reference/account-usage/grants_to_roles)
- [Recursive CTEs](https://docs.snowflake.com/en/user-guide/queries-cte)

## Reproduction
SQL files 05–10 under sql/02_roles are reconstructed reference scripts. They use explicit known table grants rather than bulk grants to avoid scope expansion. Run 05, then 06 interactively with the exact lab username and readiness gate, then 07 and temporary role cleanup, then 08–09. File 10 is only for rollback. Future grants and managed access are deferred to Session 06.
