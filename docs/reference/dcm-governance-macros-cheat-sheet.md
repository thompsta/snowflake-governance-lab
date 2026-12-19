# DCM governance macro and expectation cheat sheet

Proposed educational examples; verify native DCM availability, Jinja rendering and privileges in Session 37 before applying. Use restricted synthetic scopes.

| Need | Approach |
|---|---|
| Generic DMF check | attach_dmf(metric, table, columns, expectation_name, expectation_expression) |
| Recommended default | completeness_check(table, column) -> VALUE <= 0 |
| Delegated override | completeness_check(table, column, max_nulls=10, expectation_name='OPTIONAL_VALUE_TOLERANCE') |
| Fixed mandatory | required_plan_id(table) -> PLAN_ID_REQUIRED (VALUE = 0) |
| Other fixed requirement | required_not_null(table, column), required_unique(table, column) with approved grain |
| Environment mapping | member_db ~ '.CORE.MEMBER_ELIGIBILITY' via manifest target configuration |
| Missing / blank / invalid | PLAN rejects explicit invalid sentinel; never silently omit attachment |
| Exception | explicit separately reviewed scoped policy exception with expiry, not unrestricted macro toggle |
| Raw bypass | inspect rendered definitions, approved intent and native state; PLAN alone insufficient |
| Runtime result | native expectation status or on-demand evaluation, distinct from config/active schedule |

Global macros live in sources/macros/*.sql. Definition files in sources/definitions/*.sql can call them without import. Definitions contain only supported DEFINE, GRANT, ATTACH. Do not use dbt exceptions.raise_compiler_error() by assumption. No untrusted identifiers/expressions in rendered SQL. See [starter](../../examples/dcm_governance_macros/README.md) and [architecture](../architecture/dcm-governance-macros.md).

## Native SQL syntax

```sql
-- DCM file (not standalone):
ATTACH DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_COUNT
    TO TABLE MEMBER_DB.CORE.MEMBER_ELIGIBILITY
    ON (PLAN_ID) EXPECTATION PLAN_ID_REQUIRED (VALUE = 0);

-- Native SQL fallback, existing association:
ALTER TABLE MEMBER_DB.CORE.MEMBER_ELIGIBILITY
    MODIFY DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_COUNT
    ON (PLAN_ID) ADD EXPECTATION PLAN_ID_REQUIRED (VALUE = 0);
```

Valid schedule is prerequisite for ADD; one owner per schedule/binding; use empty schedule to suspend lab, not UNSET. Before release review DCM PLAN and rendered definitions, detect omission/deletion/weakening and role/scope changes, replan on drift, then scoped DEPLOY and actual target checks. TEST ALL (preview) skips attachments without expectations.

## Evidence source map

| Purpose | Native source |
|---|---|
| Object-local association | INFORMATION_SCHEMA.DATA_METRIC_FUNCTION_REFERENCES |
| Object-local expectation | INFORMATION_SCHEMA.DATA_METRIC_FUNCTION_EXPECTATIONS |
| Account-wide reconciliation | ACCOUNT_USAGE.DATA_METRIC_FUNCTION_REFERENCES and DATA_METRIC_FUNCTION_EXPECTATIONS, join on REF_ID |
| On-demand result | TABLE(SYSTEM$EVALUATE_DATA_QUALITY_EXPECTATIONS(...)) |
| Historical result | SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_EXPECTATION_STATUS |

Info Schema observed METRIC_SIGNATURE, METRIC_DATA_TYPE, REF_ENTITY_DATABASE_NAME, REF_ENTITY_SCHEMA_NAME differ from Account Usage ARGUMENT_SIGNATURE, DATA_TYPE, REF_DATABASE_NAME, REF_SCHEMA_NAME. Inspect actual output; normalize verified fields. DQ-007 configuration PASS does not establish quality PASS. No result, insufficient privileges or stale collection UNKNOWN; complete confirmed missing requirement FAIL. Actual threshold, semantic binding, monitoring and freshness are separate.

```sql
SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING());

SELECT *
FROM TABLE(SYSTEM$EVALUATE_DATA_QUALITY_EXPECTATIONS(
    REF_ENTITY_NAME => 'LAB_MEMBER_DB.DQ_LAB.MEMBER_ELIGIBILITY_MONITOR_DQ',
    SKIP_SUSPENDED_DMF => FALSE
));
```

See [Session 22 coverage SQL](../../sql/22_dmf_scheduling_monitoring/10_expectation_coverage.sql).
