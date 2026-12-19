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

## State promotion and cross-account extension (ARCH-020–021)

Retain the v1 logical contract. Use account-qualified asset_id (organization/account identifier, object type, database/schema/object, column and available object identity); logical asset keys and environment bindings support correlation but do not replace physical identity. For release evaluation, associate the run with target account/scope, resolved target identity, approved change-set/release and control versions; record expected inventory, source capture run and source-as-of separately from target collection and evaluation. Store these as run metadata/evidence references when justified; no mandatory new physical result columns.

Distinguish desired explicit state from actual direct/derived assignment, provenance, approval and effective behavior. A reconciliation plan/receipt (NOOP, SET, REVIEW, etc.) is not a control status. Target missing/ambiguous identity, incomplete evidence, unresolved dependencies, stale refresh/plan or unknown provenance is UNKNOWN unless an explicit observed violation establishes FAIL. Unsupported cross-account or replication behavior remains UNKNOWN for live evidence, not fixture PASS. Require independently collected fresh target results and behavioral regression for publication. Correlate historical source results for audit only; do not copy them into current target readiness. Reconcile expected scope and duplicate run keys across account boundaries. Never include raw sensitive data, credentials or unapproved business metadata.

## Classification accuracy and policy-composition extension (Session 19)

Reuse CLASS/AUTO controls and v1 fields. Benchmark predictions (TP/FP/FN/TN/UNKNOWN) and precision/recall are quality evidence, not access assurance or a new PASS vocabulary. Version expected labels, sample scope, classifier/profile/map and run ID; separate no target recommendation on valid completed benchmark from missing/malformed/duplicate capture. Keep benchmark metrics and evidence coverage distinct from effective control results; null denominators, missing scope and stale evidence remain visible. For protection reconcile expected activation, compatible type policy, actual semantic/override provenance and approval, independent positive/negative behavior, applicable row/agent context and target currentness. Native errors are routing evidence, not proof of current violations or success. Unknown activation or behavior blocks publication. [Synthetic bulk evaluator](../../sql/19_custom_classifier_accuracy/17_bulk_gate_evaluator_fixture.sql) illustrates status semantics only; no live PASS or new physical registry.

## Session 20 — data quality evidence

Use `SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING());` for a new evaluation; share across scoped collection and evaluation. Separate exact approved DMF binding, active effective schedule, approved expectation, fresh measurement and applicable publication control. Use account-qualified asset ID with column/argument scope and native REF_ID as evidence reference; reconcile raw argument arrays using verified shape. Missing association is FAIL only when complete authorized inventory establishes absence; missing, stale, duplicate, failed, wrong-run or role-limited evidence is UNKNOWN. A configured check is not a passing measurement. A direct or dbt test may satisfy an approved equivalent value control but not mandatory persistent monitoring. Keep intended suspension separate from required-active monitoring; no empty scope PASS. See [reference architecture](native-data-quality.md) and [synthetic evaluator](../../sql/20_system_dmfs/07_reusable_evaluator_fixture.sql). No mandatory additional physical results tables.


## Session 21 — Custom DMF and equivalent dbt evidence

Keep metric implementation version distinct from control version. Expected applicability derives from approved semantic mappings and policy scope, never merely from detected names. Reconcile exact ordered source/reference bindings, signature, schedule and status; collect native IDs, freshness and role visibility. Missing required association in complete inventory is FAIL, incomplete inventory or unresolved semantic mapping UNKNOWN. Measurement is separate: missing, stale, errored, ambiguous, duplicate, wrong-run or inadequately scoped evidence is UNKNOWN. An empty source/reference cannot silently certify a mandatory control. For dbt alternatives validate equivalent predicates and evidence scope, test version, invocation and freshness; never equate skipped with PASS. An applicable publication gate requires sufficient evidence for both binding or equivalent implementation and quality, subject to approved policy. See [Session 21](../learning_notes/day_21_custom_dmfs.md).

## DCM deployment evidence (ARCH-022–023)

Retain sanitized Git commit, DCM project/target identity, plan/change receipt and deployment status as evidence references where appropriate; bind to run ID and actual target scope. Do not turn successful deploy or DCM TEST into a generic PASS. Evaluate expected configuration, native effective protection, behavioral tests and required quality/freshness separately using existing contract. Unsupported or opaque preview changes, lost associations, unverified post-deploy state and missing target evidence remain UNKNOWN; observed policy breaches FAIL. No new mandatory table or duplicated deployment history.

## Expectation presence, delegated defaults and exceptions

Proposed DQ-007 applies to approved required monitored associations. Scope/role/account, native REF_ID and actual expectation ID, approved control/implementation versions and fresh collection are required evidence; retain missing/stale/ambiguous/wrong-scope as UNKNOWN, confirmed missing expectation as FAIL, presence PASS only for the presence subcontrol. Independently validate approved predicate/threshold, semantic binding, schedule and latest result. Approved exception ID must be scoped and unexpired; report underlying violation and expiry. DCM rendered policy checks and deployment receipts are separate from effective native state; macro use, successful PLAN and TEST ALL never imply coverage. See [DCM macros](dcm-governance-macros.md) and [Session 22 extension](../learning_plan/session-22-dmf-expectation-extension.md).
