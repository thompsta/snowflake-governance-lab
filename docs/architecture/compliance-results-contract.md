# Compliance results contract v1

A logical SQL output contract, not a mandatory physical table or custom engine. One row per control version, scoped asset and evaluation run. Native results may be projected into this shape.

| Field | Snowflake type | Meaning |
|---|---|---|
| run_id | VARCHAR | Evaluation identifier |
| control_id | VARCHAR | Stable requirement ID |
| control_version | VARCHAR | Version of requirement |
| asset_id | VARCHAR | Stable scoped identifier (include account/object type as needed) |
| asset_name | VARCHAR | Qualified display name |
| domain | VARCHAR | Accountable domain; nullable if unknown |
| status | VARCHAR | PASS, FAIL, UNKNOWN, EXEMPT, NOT_APPLICABLE |
| expected_value | VARCHAR | Required condition |
| observed_value | VARCHAR | Sanitized observation; nullable |
| evidence_source | VARCHAR | Native source and query/reference |
| evidence_as_of | TIMESTAMP_LTZ | Source freshness; nullable if unavailable |
| evaluated_at | TIMESTAMP_LTZ | Evaluation timestamp |
| reason | VARCHAR | Finding or evidence gap |
| exception_id | VARCHAR | Approved exception reference, if applicable |
| remediation_guidance | VARCHAR | Safe corrective guidance |

PASS requires sufficient evidence; FAIL requires observed violation; UNKNOWN means missing/stale/incomplete evidence. EXEMPT requires valid approved scoped exception and expiry; NOT_APPLICABLE requires explicit scope logic. Never hide underlying violations in exception reporting. Required security controls must PASS before publication unless an explicitly approved security policy permits otherwise; lab gates block FAIL/UNKNOWN and do not treat exemptions as PASS.

Report pass rate = PASS/(PASS+FAIL), evidence coverage = (PASS+FAIL)/(PASS+FAIL+UNKNOWN), plus separate counts for UNKNOWN, EXEMPT and NOT_APPLICABLE. Zero denominators return NULL. Publish scope, freshness, denominator and control versions; avoid comparing unlike scopes. Report asset-level compliance separately from control-level rates.

Illustrative SQL (proposed evidence view, not deployed):
```sql
SELECT
    'CLONE-001' AS control_id,
    '1.0.0' AS control_version,
    asset_id,
    CASE
        WHEN NOT COALESCE(evidence_complete, FALSE) THEN 'UNKNOWN'
        WHEN business_owner IS NULL THEN 'FAIL'
        ELSE 'PASS'
    END AS status
FROM governance_inventory.cloned_assets_v;
```

Project remaining contract fields when implementing. Validate known pass/fail/unknown fixtures, duplicate keys, stale evidence and exception scope. Do not include sensitive values in findings. Agents consume results read-only by default; reporting and agents share the same semantics.

## Session 11 extension
Use one run ID per execution; distinguish asset identity from tag association identity (TAG_ID). Snapshot findings must not be represented as live assurance; unknown evidence freshness blocks immediate publication. Report assignment coverage separately from effective asset coverage.

## Session 12 extension
Use fully qualified database/schema/table/column identity and run-scoped joins. Keep collection outcomes independent from control outcomes. Reconcile requested assets against collected inventory and logs, including zero-row scopes; missing or failed evidence is UNKNOWN, not PASS. Profile assignment, type coverage, effective policy and behavioral tests are separate controls. Snapshot freshness must be evaluated at publication time.

## Agent assurance extension
Use existing fields with scoped identity/session-policy/asset/control identifiers; retain sanitized query IDs, observed activation context, effective role context, expected operation and outcome in evidence references. Distinguish configuration presence from behavioral enforcement. Reconcile expected test matrix and audit latency; unsupported agent activation or missing evidence is UNKNOWN. Never store raw PHI or sensitive prompts in findings. Required agent security controls gate applicable agent-enabled publication.
