# Day 02 — Warehouse and compute governance

**Date:** December 6, 2026  
**Status:** Hands-on complete; PR review pending.

## Learning objectives
- Understand virtual warehouses, sizing, scaling, credit consumption and lifecycle.
- Configure cost guardrails and distinguish warehouse from serverless consumption.
- Detect configuration drift against an independent governance standard.

## 1. Compute fundamentals
Snowflake separates persistent storage, compute and cloud services. Warehouses provide independent compute; scaling up increases resources per cluster, scaling out adds clusters for concurrency. Suspension releases warehouse compute and its local data cache. Billing is per second with a 60-second minimum each time compute starts.

Gen1 single-cluster illustrative daily consumption:

| Warehouse | Size | Hours | Credits |
| --- | --- | --- | --- |
| Engineering | Medium | 4 | 16 |
| Analytics | Large | 6 | 48 |
| Governance | X-Small | 1 | 1 |

Analytics accounts for 74% of the example total; investigate query profiles, workload patterns and idle time before resizing. Auto-suspend should be workload-specific. The actual lab warehouse is Gen2, so these Gen1 rates are not its measured consumption.

## 2. Provision and inspect
```sql
CREATE WAREHOUSE IF NOT EXISTS GOVERNANCE_LAB_WH
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE;
SHOW WAREHOUSES LIKE 'GOVERNANCE_LAB_WH';
SELECT "name", "state", "size", "auto_suspend", "auto_resume"
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));
```

Run RESULT_SCAN immediately after SHOW in the same session. SHOW column names are lowercase and require quoted identifiers.

Windows CLI wide table output rendered blank. JSON worked; root cause remains unconfirmed.

```powershell
snow sql -c governance-dev --format json -q "SHOW WAREHOUSES LIKE 'GOVERNANCE_LAB_WH';"
```

Observed automatic resume and suspension. Example workload for reproducing the lifecycle:
```sql
USE WAREHOUSE GOVERNANCE_LAB_WH;
ALTER SESSION SET USE_CACHED_RESULT = FALSE;
SELECT SUM(SEQ4()) FROM TABLE(GENERATOR(ROWCOUNT => 100000));
SHOW WAREHOUSES LIKE 'GOVERNANCE_LAB_WH';
-- Wait 60–90 seconds without compute activity, then inspect again.
ALTER SESSION SET USE_CACHED_RESULT = TRUE;
```

Metering investigation completed by learner; actual metering rows not supplied. ACCOUNT_USAGE can lag and requires appropriate privileges.
```sql
SELECT WAREHOUSE_NAME, START_TIME, CREDITS_USED,
       CREDITS_USED_COMPUTE, CREDITS_USED_CLOUD_SERVICES
FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE WAREHOUSE_NAME = 'GOVERNANCE_LAB_WH'
ORDER BY START_TIME DESC;
```

## 3. Resource monitors
In an isolated trial with appropriate administrative privileges:
```sql
CREATE RESOURCE MONITOR IF NOT EXISTS GOVERNANCE_LAB_RM
  WITH CREDIT_QUOTA = 5
  FREQUENCY = MONTHLY
  START_TIMESTAMP = IMMEDIATELY
  TRIGGERS ON 50 PERCENT DO NOTIFY
           ON 80 PERCENT DO NOTIFY
           ON 100 PERCENT DO SUSPEND;
SHOW RESOURCE MONITORS LIKE 'GOVERNANCE_LAB_RM';
-- Inspect existing quota and thresholds before assignment.
ALTER WAREHOUSE GOVERNANCE_LAB_WH
  SET RESOURCE_MONITOR = GOVERNANCE_LAB_RM;
ALTER WAREHOUSE GOVERNANCE_LAB_WH
  SET COMMENT = 'Dedicated compute for governance learning and evidence collection.';
ALTER WAREHOUSE GOVERNANCE_LAB_WH
  SET ENABLE_QUERY_ACCELERATION = FALSE;
```

NOTIFY alerts configured recipients; SUSPEND allows running statements to finish; SUSPEND_IMMEDIATE cancels them. Thresholds are not hard spending caps. Resource monitors do not cover serverless classification, data metric functions or query acceleration; use budgets for supported services and alerts, plus feature-specific controls.

## 4. Observed evidence
| Property | Initial | After controls |
| --- | --- | --- |
| Size / generation | X-Small / Gen2 | unchanged |
| Auto-suspend / resume | 60 / true | unchanged |
| Maximum clusters | 1 | 1 |
| Comment | empty | documented |
| Resource monitor | absent | GOVERNANCE_LAB_RM |
| Query acceleration | true | false |
| Owner | ACCOUNTADMIN | ACCOUNTADMIN |

Monitor: monthly 5 credits, 50% and 80% notify, 100% suspend, warehouse scope. Reported used credits 0.00 after monitor creation; this does not establish historical usage. Notification recipients empty; delivery and actual quota suspension not tested. Acceleration scale factor remained 8 even when disabled, illustrating conditional applicability.

## 5. Drift experiment
```sql
ALTER WAREHOUSE GOVERNANCE_LAB_WH SET AUTO_SUSPEND = 600;
-- Rerun original bootstrap and inspect: value remains 600.
ALTER WAREHOUSE GOVERNANCE_LAB_WH SET AUTO_SUSPEND = 60;
SHOW WAREHOUSES LIKE 'GOVERNANCE_LAB_WH';
```

Run only on suspended, isolated lab compute with no concurrent users; restore immediately. Learner observed successful CREATE IF NOT EXISTS execution without correcting drift, then confirmed explicit remediation. A separate restored JSON snapshot was not supplied.

## 6. Governance as code
The proposed [COMPUTE-STD-001](../../config/governance/compute.yaml) development profile defines seven requirements: purpose, approved size, auto-suspend 1–300 seconds, auto-resume, monitor assignment, disabled acceleration and single cluster. Manual assessment: baseline 7/7, drift 6/7 (85.7%), restored 7/7 assuming other fields unchanged.

Raw metadata includes string booleans, string null sentinels, actual nulls and numeric values. Normalize field-aware values (e.g. X-Small to XSMALL, "true" to true), preserve original evidence, distinguish observed absence from inaccessible evidence. Missing permissions imply UNKNOWN, not PASS or FAIL.

Architecture: policy → versioned standard → SQL implementation → evidence collection → normalization → deterministic evaluation → agent explanation and scorecard. The current Python evaluator only supports non_empty; other operators and normalization are deferred. This is a manual assessment, not an automated certification.

## 7. Enterprise implications
- Independent standards establish desired state; successful provisioning does not prove compliance.
- Detection identifies drift; enforcement prevents or corrects it.
- Platform engineering owns provisioning, FinOps consumption targets, governance standards and reporting; actual ownership must be agreed.
- Production suspension should require human approval; narrowly scoped noncritical automation may be authorized.
- Databricks SQL warehouses are analogous, but billing, governance controls and compute models differ.

## 8. Knowledge assessment
Warehouse lifecycle: 10/10. Resource monitors: 7.5/10 (incorrectly assumed serverless coverage). Final: 10/10, correcting that misconception. Equal-session average: 91.7%.

## 9. Open items and references
ACCOUNTADMIN ownership deferred to RBAC. Notification delivery, quota enforcement, actual metering rows and committed validation script execution remain unverified. Lab quota and profile are proposed, not enterprise policy.

- [Sanitized evidence](../../examples/compute-evidence.json)
- [Warehouse overview](https://docs.snowflake.com/en/user-guide/warehouses-overview)
- [Resource monitors](https://docs.snowflake.com/en/user-guide/resource-monitors)
- [Budgets](https://docs.snowflake.com/en/user-guide/budgets)
- [RESULT_SCAN](https://docs.snowflake.com/en/sql-reference/functions/result_scan)
