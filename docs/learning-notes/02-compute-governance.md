# Lesson 02 — Virtual warehouses and compute governance

Hands-on learning completed December 6, 2026; repository review pending.

## Concepts
Independent compute, persistent storage and cloud services. Scale up for intensive queries and out for concurrency. Gen1 example: Medium x 4 hours = 16 credits, Large x 6 = 48, X-Small x 1 = 1. Billing has a 60-second minimum per start; idle time and cache loss matter. Gen2 rates differ. Databricks SQL warehouses are analogous but compute and billing models differ.

## Implementation and discoveries
- Provisioned X-Small warehouse; inspected configuration, observed resume and suspension, investigated metering (learner report; no metering rows supplied).
- CLI wide table rendered blank; JSON worked. Root cause unconfirmed. Use `snow sql -c governance-dev --format json -q "SHOW WAREHOUSES LIKE 'GOVERNANCE_LAB_WH';"`.
- Actual STANDARD_GEN_2, single cluster, auto-suspend 60, auto-resume true; initially query acceleration enabled and monitor absent.
- Created dedicated monthly five-credit monitor, notify 50/80%, graceful suspend 100%; assigned it, added purpose comment, disabled query acceleration. JSON confirmed configuration. Zero monitor usage after creation is not proof of zero historical usage.
- Notification recipients empty; delivery and threshold-triggered suspension not tested. Do not burn credits to test them.
- Changed auto-suspend to 600 while suspended; reran CREATE IF NOT EXISTS successfully but drift persisted. Explicit ALTER restored 60 (learner confirmation).
- See [sanitized evidence](../../examples/compute-evidence.json) and [proposed standard](../../config/governance/compute.yaml). Manual baseline 7/7, drift 6/7 (85.7%), restored 7/7 assuming other fields unchanged.

## Reproduce
Review bootstrap 01 and 02; use isolated trial only, inspect existing monitor before assignment, execute statements individually. Run 03 for inspection. For drift, confirm suspended and no concurrent users, ALTER WAREHOUSE GOVERNANCE_LAB_WH SET AUTO_SUSPEND = 600; inspect, rerun 01, inspect again, then ALTER WAREHOUSE GOVERNANCE_LAB_WH SET AUTO_SUSPEND = 60; verify. Do not leave drift in place.

## Architecture and reflections
Independent standards establish desired state; successful provisioning does not prove compliance. Detection reports deviation; enforcement prevents or remediates it. Normalize field-specific string booleans, null sentinels and size names; preserve raw evidence and distinguish missing evidence from observed absent values. Missing access means UNKNOWN. Disabled query acceleration makes retained scale factor inapplicable. Use deterministic evaluation for objective facts, AI for explanation and recommendations. Risk-based agent autonomy: production suspension requires human approval; narrowly scoped noncritical automation may be authorized. Platform engineering, FinOps and governance share accountability. Workload-specific sizing, quotas and latency policies are preferable to universal defaults.

## Knowledge checks
Lifecycle 10/10; resource monitors 7.5/10; final 10/10. Corrected misconception: resource monitors do not cover serverless classification, DMFs or query acceleration. Budgets monitor supported services and alert, not hard caps.

## Open questions
ACCOUNTADMIN ownership to revisit in RBAC lessons. Confirm notification delivery if needed. Actual metering rows and local Lesson 01 checks not supplied. Proposed development profile is not enterprise policy. Existing evaluator only supports non_empty; defer new operators, normalization, applicability and absent-vs-unknown semantics. No Python changes. Committed validation script not independently executed.

## References
- https://docs.snowflake.com/en/user-guide/warehouses-overview
- https://docs.snowflake.com/en/user-guide/resource-monitors
- https://docs.snowflake.com/en/user-guide/budgets
- https://docs.snowflake.com/en/sql-reference/functions/result_scan
