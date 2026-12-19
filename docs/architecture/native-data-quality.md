# Native-first enterprise data quality — proposed reference architecture

Educational reference, not deployed or employer-approved. Extend ARCH-001–021 and existing compliance results contract; no new engine, registry or orchestration by default.

```mermaid
flowchart TD
  A[Versioned enterprise requirements and applicability] --> B[Approved canonical contract and native attribute inventory]
  C[Domain dbt models and tests / declared DMFs] --> D[Reviewed change and restricted build]
  B --> D
  D --> E[Native DMF bindings and on-demand tests]
  E --> F[Fresh deterministic required-control evidence]
  F -->|PASS only| G[Controlled publication]
  F -->|FAIL or UNKNOWN| H[Remain restricted and route to owner]
  G --> I[Native scheduled metrics and expectations]
  I --> J[Native results and association inventory]
  J --> K[Thin shared compliance projection]
  K --> H
  H --> D
```

## Policy-first, federated authority

Central governance defines applicability predicates, metric semantics, approved thresholds, cadence/freshness and severity; identify required critical attributes through approved logical IDs, canonical metadata and verified native inventory. For example PLAN_ID must be present and belong to a trusted affiliation mapping; a non-null value is not proof of correct authorization. Grain determines uniqueness. Domain engineers manage additional DMFs and dbt tests as code or in approved native workflows; business owners approve semantics. Stewards route findings, producers fix them, platform/governance engineering maintain shared library, roles and deployment. One writer per binding/expectation and scope; do not overwrite domain-owned checks. Native state is execution evidence, not a separate desired-state registry.

| Evidence plane | Source | Separate assurance |
|---|---|---|
| Applicability | Approved contract + native inventory | Expected keys, versions and scope |
| Configuration | DATA_METRIC_FUNCTION_REFERENCES, expectation metadata | Exact metric + type + arguments, effective schedule, ownership and provenance |
| Measurement | Direct call / dbt result / native scheduled result | Actual value, run/candidate identity, timestamp and coverage |
| Operational | Native results, usage history and steward issue workflow | Latency, failure, remediation and cost |
| Gate | Shared deterministic results plus behavior tests | All mandatory current target controls PASS; no empty result PASS |

Do not infer actual compliance from association presence or infer absence from incomplete collection. Verify scope and owner visibility, native reference IDs and raw argument arrays, normalize only documented/observed shapes. Deduplicate exact run/asset/control/version keys; separate config, active schedule, expectation and value controls. Reconcile missing/extra input. Direct or dbt tests may meet a value requirement if equivalent scope/semantics and freshness approved, but not a requirement for persistent native monitoring. Treat stale/error/missing evidence as UNKNOWN. Use the v1 results contract; expose pass rate, evidence coverage, configuration and active coverage, violations and exceptions separately.

## dbt integration without a parallel execution engine

Use model/column metadata and native dbt tests where appropriate; optional thin approved macro/package reconciles explicit DMF intent. Illustrative metadata only (not a dbt adapter feature or tested macro):
```yaml
models:
  - name: member_eligibility
    config:
      meta:
        governance:
          quality:
            - control_id: DQ-001
              metric: SNOWFLAKE.CORE.NULL_COUNT
              columns: [PLAN_ID]
              threshold: 0
              schedule: "1440 MINUTE"
              mandatory: true
              authority: enterprise
```
Use approved versioned policy definitions rather than duplicating thresholds in thousands of files; the sample shows resolved intent. dbt not_null/unique tests can express equivalent zero-breach checks if grain, null semantics and row visibility match; do not equate duplicate-group count with dbt failure-row count. Record test definition, artifact/run ID, target identity and fresh status; do not treat skipped/warned tests as mandatory PASS without an explicit policy. A manifest declaration is not Snowflake attachment. Compare expected vs actual native bindings and approved baseline with reviewed diff and explicit environment mappings. Use least privilege; no broad execution/ownership grants for all model authors. Keep models restricted during build, reconcile, measure, validate independent security tests and publish only after required PASS. dbt post-hooks aren't atomic security boundaries; replacements/refresh/clone need fresh target verification.

### Dependency-aware reconcile

Inspect actual schema, owner, existing bindings, effective schedule and domain-owned checks before mutation. Confirm feature, privileges and actual argument types. If adding an association requires a schedule, use an approved valid cadence; never blindly change a table-wide schedule because other checks are affected. Apply minimal diff in dependency order (definitions, schedule, associations, expectations); revalidate active state and restore approved cadence/suspension after partial failure. Do not replay derived metadata; actual target evidence must be fresh. Use reviewed rollback/compensation, not assumption of transactional DDL. Lab suspend = SET DATA_METRIC_SCHEDULE = ''; UNSET may restore 60 MINUTE. Individual suspension if supported can isolate changes; check account/version and approval.

## Scale and operating model

Prefer native built-ins, custom DMFs only documented gaps; no custom scheduler if native scheduling meets requirements. Risk-tier schedule based on SLA, scan cost, data changes and criticality, native usage history for billing and attribution. Warehouse resource monitor does not cap serverless; review budget alerts where supported and avoid silently disabling required checks. Use native Snowsight quality views/dashboard where available; thin views over native evidence only for consolidated v1 projection. Agents interpret results and route proposals, not set compliance status or approve exceptions.

DQ-01/02/03/04/05/06 from the [operating model](enterprise-governance-operating-model.md); 21 native custom gap, 22 actual scheduling/expectations, 23 required gate, 24 evidence collection, 25 scorecards, 27 review, 28–30 onboarding, 36–38 environment promotion/rebuild. Refer to [dbt reference](dbt-ai-governance.md) and [Session 20](../learning_notes/day_20_system_dmfs.md). All integration patterns proposed; no deployed framework or live validation claimed.

## DCM delivery of quality resources (ARCH-022–023)

Prefer [DCM governance](dcm-governance.md) for the central versioned custom DMF library and designated code-owned expectations/attachments. Source table ownership remains with dbt/domain producers; external relation attachments can use a scoped execution role where supported. Require a valid schedule and a single schedule/binding owner; no schema-level DCM attachment support. Verify multi-table binding and reference access in the actual account and retain native SQL fallback. Reconcile actual association and schedule after dbt replacement, clone or DCM deployment; distinguish expectation configuration from current measurement and coverage. DCM TEST is preview and only evaluates attached DMFs with expectations; no implied scheduled monitoring or publication PASS. Respect Session 20 schedule/cost controls and Session 21 equivalence semantics; no parallel mandatory tests without policy justification.

## Expectation completeness and developer enablement (Session 22)

Proposed DQ-007: every applicable required monitored association has at least one verified approved expectation, except explicitly approved scoped observational use cases. Distinguish expectation presence, approved predicate, ordered binding, active schedule, measurement and freshness. Account Usage association/expectation join on REF_ID is set-based triage; complete authorized current inventory needed for FAIL absence, otherwise UNKNOWN. Empty required scope is not a PASS. Evaluate approved exception ID and expiry separately; no arbitrary no-expectation bypass. Native SYSTEM$EVALUATE_DATA_QUALITY_EXPECTATIONS measures configured expectations on demand, not ongoing coverage or effective entitlement. Use [macro library](dcm-governance-macros.md) to expose standard defaults and fixed mandatory checks, plus rendered gate and native evidence. DCM TEST ALL skips expectation-free attachments. [Session 22 SQL](../../sql/22_dmf_scheduling_monitoring/10_expectation_coverage.sql) is an illustrative scoped presence check and account-wide triage, not a complete policy engine.
