# Session 20 — System Data Metric Functions

## Outcome and assessment

Learning and assessment complete; PR review pending. Learner reported the schedule dependency error and corrected UUID assignment syntax; final assessment reported no remaining exceptions. No native result rows, association inventory, actual schedule status, costs or post-remediation counts were supplied. Live measurements and committed scripts are not independently verified. Expected fixture results below are analytical predictions, not observed PASS. Session 22 will establish scheduled evidence.

| Question | Learner response | Score |
|---|---|---:|
| 1 | B | 20/20 |
| 2 | A, C, D, E, G, H | 40/40 |
| 3 | Policy-first mandatory attribute checks, systematic native discovery, domain-managed code/DMF config or dbt tests and centralized monitoring of actual configuration | 35/40 |
| Total | PASS | 95/100 |

Q3: strong federated, native-first design. Extend with explicit active schedule/threshold and cost governance, independent fresh measurement and evidence completeness, and fail-closed publication for mandatory controls. Monitoring configuration is necessary, not sufficient. Full assessment answer preserved: “I would start with the policy and determine which mandatory checks for which types of attributes, then try to find a systematic way to natively identify those and their compliance. Would also want teams to be able to add DMF configuration to their code or configure dbt tests and execute as needed, we would really just monitor from the pov of whats configured in the system.”

## Objectives and timing

10 min concepts, 25 build, 10 validate, 5 assessment, 10 closeout. Native-first measurement and association, metric semantics, deterministic reporting, configuration visibility and cost. Use system DMFs before custom DMFs; use native schedules and expectations before custom monitoring. SQL-first, isolated synthetic tables, no Terraform.

## Measurement vs expectation vs enforcement

A DMF produces a scalar measurement. An expectation checks if the value is acceptable. An association binds a metric and its arguments to an asset; a schedule defines execution cadence. A monitor or expectation is not a write constraint or publication gate: a restricted candidate must independently meet applicable required fresh controls before publication. Keep consumer access separate from measuring quality. A policy-defined attribute's applicability comes from approved canonical contracts, schema/grain, governed tags and reviewed semantic mappings; probabilistic classification alone cannot establish PLAN_ID authorization.

| System metric | Meaning and caveat |
|---|---|
| NULL_COUNT / NULL_PERCENT | Missing values / percentage of rows null; denominator matters; blank is different. |
| DUPLICATE_COUNT | Number of distinct repeated values (counts NULL as a value); for composite association, distinct repeated combinations. Single-column direct call. |
| UNIQUE_COUNT | Distinct non-null values, not necessarily values occurring once. |
| DUPLICATE_PERCENT / UNIQUE_PERCENT | Percent of non-null rows whose values repeat / occur once; not excess records. |
| BLANK_COUNT | Empty or space-only strings; excludes NULL. |
| ROW_COUNT | Total rows; association-only, use COUNT(*) for ad hoc SQL cross-check. |
| FRESHNESS | With no column, time since table DML; timestamp measure depends on argument; not proof of source SLA. |
| ACCEPTED_VALUES | Count of rows not satisfying supported lambda predicate; verify NULL behavior separately. |
| MIN / MAX | Extremes; interpret with domain/grain. |

Data Quality Monitoring requires Enterprise Edition or higher. Verify account availability and role privileges: native system usage, SELECT for direct calls, ownership and EXECUTE DATA METRIC FUNCTION for bindings where needed. Do not widen account grants or use elevated broad roles just to make a test work. Account-level default execution grant rollout may vary. Evaluate actual measurement identity and effects of row/masking policies, source coverage and aggregate sensitivity in restricted synthetic scope before production use.

## Hands-on lab

All original exercises, corrected lifecycle and supplemental evidence fixture live in [SQL directory](../../sql/20_system_dmfs/README.md). New LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_DQ table is separate from existing governed tables. Review database/schema future grants; no consumer exposure; fixture creation is intentionally not a destructive replace. Seed eight synthetic rows once. Discover system functions with SHOW and pipe operator; invoke direct calls; compare known values and set-based SQL cross-check. Add four native bindings; inspect immediately using Information Schema and optionally historical Account Usage. Run scorecard before/after fixture-only corrections with new run IDs. Distinct measurement semantics and provenance prevent false claims.

| Metric | Expected before | Expected after |
|---|---:|---:|
| Rows | 8 | 8 |
| PLAN_ID null count (DQ-001) | 2 | 0 |
| PLAN_ID null percent | 25% | 0% |
| Distinct duplicate MEMBER_ID groups (DQ-002) | 1 | 0 |
| Rows with duplicated MEMBER_ID | 3 | 0 |
| Excess MEMBER_ID rows | 2 | 0 |
| Distinct non-null MEMBER_ID | 6 | 8 |
| Blank status (DQ-003) | 1 | 0 |
| Null status (DQ-004) | 1 | 0 |

Core associations: NULL_COUNT(PLAN_ID), DUPLICATE_COUNT(MEMBER_ID), ROW_COUNT(), BLANK_COUNT(ELIGIBILITY_STATUS). DQ-004 is direct-only; ROW_COUNT provides monitoring inventory, not a scorecard threshold. Do not equate four association rows and four scorecard controls. The one-member-per-row grain is a lab assumption; real eligibility may require a composite key (plan, effective period etc.) and a separate key completeness rule.

## Learner discoveries and corrected SQL

Original exercise attempted to suspend before adding associations. Learner observed error: “Data metric schedule not found for Table MEMBER_ELIGIBILITY_DQ. Association requires a valid schedule to exist.” Correct sequence, not independently re-run:

1. Inspect existing state and visibility; set a valid schedule (1440 MINUTE chosen for lab).
2. Add only missing approved binding(s), preserving unrelated domain checks.
3. Set DATA_METRIC_SCHEDULE = '' after adding associations, including after partial failure; verify suspension as owner. Schedule changes are object-wide and may be asynchronous. A scheduled run may occur in the activation window; inspect usage.
4. UNSET schedule may restore hourly execution (2025_07 behavior change), not suspend. Re-enable by setting approved schedule. Prefer individually suspending metrics when supported if only one check needs adjustment. Do not apply lab suspension to real production tables.
5. Direct calls remain a distinct path; no scheduled result is guaranteed when suspended.

Learner explicitly confirmed the session-variable syntax to use everywhere in future runnable examples:
```sql
SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING());
```
Use one ID across requested scope, collection and evaluation; generate a new one after remediation. Do not generate UUID row-by-row or reuse stale results for a new release. Capture query IDs/evidence timestamps where useful. It is not evidence that the exact committed script ran.

## Native evidence and reusable controls

Information Schema DATA_METRIC_FUNCTION_REFERENCES for expected-scope current inspection; Account Usage DATA_METRIC_FUNCTION_REFERENCES for delayed inventory; verify owner/visibility scope, REF_ID, exact fully qualified metric/asset/argument signature and normalized REF_ARGUMENTS. Argument array shape must be inspected before mapping; keep raw references and do not guess JSON keys. If no rows, first establish expected scope and successful authorized collection. Separate required association existence, effective schedule, expectation configuration, freshness and actual value. Suspended status may reflect caller privileges. Pending schedule update means reconcile after synchronization. Session 22 adds real measurements, thresholds and usage history.

Illustrative common controls:
- DQ-001–004: value conditions on approved grain and columns.
- DQ-CFG-001: exact required association found after complete inventory.
- DQ-CFG-002: required monitoring active with approved cadence (not applicable or explicitly permitted suspension for this lab). Do not count association-level presence as observed quality.
- Future controls: approved expectation, measured evidence freshness, source/target scope, entitlement integrity.
- Generic expected-driven SQL fixture validates 12 synthetic cases: good, bad, missing, stale, duplicate, collection failure, null, wrong run, confirmed absent/present association, incomplete inventory and confirmed suspended mandatory monitor. No implicit PASS for empty results. Fixture-only synthetic rows; verify expected keys and complete scope before production. An incomplete collection must not be projected as observed absence.
- Reuse v1 results contract; centralized reporting receives only sanctioned aggregate findings, not PHI. Pass rate and evidence coverage are separate; track unknowns, required checks, configuration coverage, active schedule coverage and observed breach severity. Full native result collection remains Session 22/24.

## Cost and ownership

Direct calls incur ordinary query compute rather than separate scheduled-monitoring charges. Scheduled DMFs consume serverless credits; warehouse resource monitor does not cap them. Use DATA_QUALITY_MONITORING_USAGE_HISTORY for daily attribution, tolerate latency and verify actual usage. Start with critical elements rather than blanket fast schedules. Four daily metrics across 3,000 tables would imply 12,000 nominal metric evaluations/day before batching/skips; every five minutes would imply 3,456,000. These are schedule-count illustrations, not credit estimates. Establish cost per cohort/table/metric association, freshness SLA, risk tier, escalation and change approval. No automatic production suspension on budget breach; avoid losing required control evidence.

## Enterprise comparison and handoff

Databricks SQL/DQX/Collibra pushdown and dbt tests are useful analogues; DMFs are Snowflake-native measurements and associations, not pipeline write constraints. Data Governance sets mandatory standards and applicability; domain engineers author dbt tests or declared native bindings; stewards/owners approve thresholds and resolve source issues; platform/governance engineering own reusable mechanisms, role separation, cost and native evidence. For dbt, use restricted build, manifest intent validation, native measurements or tests, then independent gate before consumer grants. A post-hook is not atomic publication; preserve domain-owned/native approved state. See [DQ reference architecture](../architecture/native-data-quality.md).

Operating model capability alignment: DQ-01 standards/profile; DQ-02 native rule library; DQ-03 monitoring (scheduled evidence deferred); DQ-04 contracts (future gate); DQ-05 issue management (fixture correction only); DQ-06 trust (not certified). ARCH-001–013, ARCH-018–021 apply. Sessions 21–22 extend library and monitoring, 23 gates required controls, 24 collects native evidence, 25 integrates minimal scorecard, 27 reviewed change workflow, 28–30 affiliation demo, 36–38 promotion and actual target evidence. No extra checkpoint and no claim of production readiness. Continue with Session 21 while ontology sessions remain bookmarked.

## References
- https://docs.snowflake.com/en/user-guide/data-quality-intro
- https://docs.snowflake.com/en/user-guide/data-quality-system-dmfs
- https://docs.snowflake.com/en/user-guide/data-quality-working
- https://docs.snowflake.com/en/user-guide/data-quality-access-control
- https://docs.snowflake.com/en/sql-reference/functions/dmf_duplicate_count
- https://docs.snowflake.com/en/sql-reference/functions/dmf_row_count
- https://docs.snowflake.com/en/sql-reference/functions/data_metric_function_references
- https://docs.snowflake.com/en/sql-reference/account-usage/data_metric_function_references
- https://docs.snowflake.com/en/sql-reference/account-usage/data_quality_monitoring_usage_history
- https://docs.snowflake.com/en/release-notes/bcr-bundles/2025_07/bcr-2101
- https://docs.snowflake.com/en/user-guide/resource-monitors
