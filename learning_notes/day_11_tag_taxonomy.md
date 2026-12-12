# Session 11 — Enterprise tag taxonomy and lifecycle

Learner reported checkpoints 11.1–11.5 complete without unexpected exceptions after corrections. Assessment: 9/10; Q1 B, Q2 A/C/D/E/F (E incorrect: one run ID per execution), Q3 full credit. No raw query results retained; account-wide extension pending live validation.

## Concepts
Descriptive tags differ from enforcement-driving tags. Inheritance follows object hierarchy; propagation follows dependencies or data movement. Manual assignments can override propagated values. Allowed-value ordering can resolve propagation conflicts. Use TABLE for table-like objects including views in SYSTEM$GET_TAG and TAG_REFERENCES. TAG_REFERENCES_WITH_LINEAGE belongs to SNOWFLAKE.ACCOUNT_USAGE, not INFORMATION_SCHEMA.

## Finding TAG-FINDING-001
Learner observed that removing an allowed value preserves existing assignments and renaming the tag preserves the association, including the deprecated value. Assignment-time validation is not continuous compliance. TAG-004 detects this gap. Account Usage is delayed and direct assignment coverage differs from effective inherited coverage.

## Enterprise governance configuration changes — expand–migrate–contract
Derived from the learner's Q3 architecture response.
1. Inventory impacted assets, direct and inherited assignments, dependent policies and consumers.
2. Expand policy compatibility to safely support old and new values; default to protection for missing or unknown values.
3. Add replacement allowed values while retaining old values.
4. Run positive and negative security tests for both values and unexpected values.
5. Migrate assignments with reviewed, version-controlled SQL.
6. Verify migration completeness using fresh evidence and control concurrent assignments.
7. Remove deprecated allowed values and obsolete policy logic only after verification.
8. Repeat compliance checks and security regression tests.

Require rollback instructions, impact analysis, reviewed PR and pre/post evidence. FAIL or UNKNOWN required protection blocks publication. Account Usage alone is not an immediate deployment gate. Apply the pattern to RBAC, row access, contracts and clone lifecycle where native semantics permit. Successful configuration deployment does not establish continued compliance.

## Framework
See [logical architecture](../docs/architecture/native-compliance-framework.md). Prefer native metadata joins, one run ID per execution, and distinct assignment versus effective asset coverage. No external infrastructure required for this pilot.

## Optional extension — daily compliance execution
See [07_daily_compliance_execution.sql](../sql/11_enterprise_tag_taxonomy/07_daily_compliance_execution.sql). Deploy after validating the account-wide evaluation view. The SQL procedure generates a shared run ID, records execution state, persists findings transactionally, and rethrows failures after logging them. The task uses the existing warehouse at 5 AM Pacific and is created suspended; manually test before resuming. Latest successful results and trend views preserve history, including zero-row runs. Native Task History provides operational evidence. A successful run is not a compliance PASS. Account Usage freshness and inventory completeness remain limitations. This optional example is not live-tested; Session 25 remains the full multi-control execution framework.
