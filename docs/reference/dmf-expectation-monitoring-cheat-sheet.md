# DMF expectations, monitoring and compliance cheat sheet

Reference for Sessions 20–22, 23 and 37. Verify current Snowflake support and role access. Native metadata schema below was observed by the learner in Session 22; actual scheduled measurement and deployment remain unverified.

## Core semantics

| Aspect | Key rule |
|---|---|
| Definition | Measure returns a number; policy defines acceptable value |
| Association | Fully qualified metric, exact ordered source/reference binding, unique REF_ID |
| Expectation | Named Boolean expression over VALUE; presence does not prove approved semantics |
| Cadence | Table/view-wide schedule shared by DMFs; set valid schedule before ADD |
| Suspend | SET DATA_METRIC_SCHEDULE = ''; verify actual status after lag; do not UNSET to suspend |
| STARTED | Native scheduling status; not proof of actual result |
| PENDING / SUSPENDED | Verify owner visibility, actual approved intent and freshness; role-limited status may be misleading |
| Measurement | Fresh scheduled result or approved equivalent direct/dbt test; separate persistent monitoring requirement |
| Cost | Scheduled serverless credits; Account Usage can lag; no empty result implies free usage |
| Entitlement | PLAN_ID completeness and referential/temporal checks do not prove row access enforcement |

## Common syntax

```sql
SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING());

-- Native SQL, synthetic fixture only; inspect scope and existing bindings.
ALTER TABLE LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_MONITOR_DQ
    SET DATA_METRIC_SCHEDULE = '5 MINUTE';

-- Use ADD only when exact binding absent. For existing association:
ALTER TABLE LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_MONITOR_DQ
    MODIFY DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_COUNT
    ON (PLAN_ID) ADD EXPECTATION PLAN_ID_REQUIRED (VALUE = 0);

-- Suspend lab even on partial setup failure; verify final schedule.
ALTER TABLE LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_MONITOR_DQ
    SET DATA_METRIC_SCHEDULE = '';
```

Review current expectations before ADD/MODIFY; avoid duplicate or unintended changes. DCM equivalents and macro override patterns: [DCM macro cheat sheet](dcm-governance-macros-cheat-sheet.md).

## Native source normalization

| Logical field | Information Schema functions (learner-observed association schema) | Account Usage views (documented) |
|---|---|---|
| Signature | METRIC_SIGNATURE | ARGUMENT_SIGNATURE |
| Return type | METRIC_DATA_TYPE | DATA_TYPE |
| Ref database | REF_ENTITY_DATABASE_NAME | REF_DATABASE_NAME |
| Ref schema | REF_ENTITY_SCHEMA_NAME | REF_SCHEMA_NAME |
| Binding identity | REF_ID | REF_ID |
| Arguments | REF_ARGUMENTS | REF_ARGUMENTS |
| Expectation identity | EXPECTATION_ID on expectation inventory | EXPECTATION_ID on expectation inventory |

Inventory: DATA_METRIC_FUNCTION_REFERENCES and DATA_METRIC_FUNCTION_EXPECTATIONS; join by REF_ID within account and verified scope. Query local native expectation status for history, order by MEASUREMENT_TIME and match current association and expectation IDs. Inspect exact raw argument shape and scope before normalization. Account Usage expectation latency can be up to 30 min; usage history up to 3 hours. Never interpret missing metadata without current completeness and authorized visibility.

## Compliance matrix

| Control | PASS | FAIL | UNKNOWN |
|---|---|---|---|
| Required binding | Exact approved binding | Confirmed absent/incorrect | Incomplete inventory or mapping |
| Proposed DQ-007 expectation presence | Applicable binding and verified expectation | Confirmed missing | Stale, incomplete or invisible metadata |
| Expectation correctness | Approved predicate/threshold | Unapproved weakening | Ambiguous semantic equivalence |
| Active monitoring | Approved effective schedule | Confirmed missing/disabled against policy | Pending or role-limited |
| Quality result | Fresh scoped measurement meets requirement | Fresh scoped breach | Missing/error/stale/duplicate/inadequate scope |

Approved scoped, unexpired exceptions are separate EXEMPT results, never generic PASS. Scope and required checks derive from policy, not only actual returned rows. On-demand SYSTEM$EVALUATE_DATA_QUALITY_EXPECTATIONS is useful for release checks but does not prove ongoing monitoring or that every required expectation exists. DCM TEST ALL skips DMFs without expectations. Use [coverage exercise](../../sql/22_dmf_scheduling_monitoring/10_expectation_coverage.sql), [native DQ architecture](../architecture/native-data-quality.md), [results contract](../architecture/compliance-results-contract.md), [macro architecture](../architecture/dcm-governance-macros.md).
