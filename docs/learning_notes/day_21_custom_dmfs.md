# Session 21 — Custom Data Metric Functions

## Objectives and outcome (2026-12-19)

Design scalar, reusable Snowflake SQL metrics for healthcare eligibility; distinguish native referential integrity from business temporal validity; attach and inspect multi-table DMFs, apply least privilege, manage versions and reconcile policy with evidence. 60-minute core: concepts 10, build 25, validation 10, assessment 5, closeout 10. Optional native FK and evaluator deep dives are extensions. Synthetic data only.

Learner reported no exceptions. Assessment: **94/100** (20/20 conceptual, 40/40 applied, 34/40 architecture). Answers: B; A/C/D/E/G/I; architecture favors outcomes/evidence rather than forcing a framework, central versioned domain-specific DMFs and templates, CI/CD and column-name classifiers to help resolve aliases. Strong direction. Improve with steward-reviewed semantic mapping, explicit ambiguity handling, parallel breaking-version migration, and publication gates based on independently sufficient evidence. No individual live SQL outputs, query IDs, actual schedule state, usage costs or privilege tests were supplied. These are unverified; the expected results below are not actual measurements.

## Concepts and semantics

A system DMF is a Snowflake-provided metric; a custom DMF defines SQL over one or more TABLE arguments and returns a single NUMBER. Treat that number as a measure, not a policy decision. Policy supplies scope, threshold, cadence and freshness; one count can inform several approved requirements. DMFs do not repair or automatically reject records. Direct evaluation is useful for deterministic release tests; associations drive native scheduled monitoring and inventory. Data quality expectations can express a threshold where supported; verify platform/edition support and do not confuse evaluation with write-time enforcement. Native result/history visibility and latency differ by source. A DMF is not a general-purpose row-returning test or a procedural remediation engine.

Use stable names, ordered typed table arguments, explicit NULL/boundary semantics, deterministic statements, no broad sensitive sample logging. The V1 date check counts missing start, end before start or inactive without end. It does not enforce every possible status or complete-date contract. The cross-table check counts records without a matching plan interval at the eligibility effective date; inclusive start/end and NULL reference end means open-ended. A missing member effective date or plan fails matching deliberately. It does not validate the entire member interval, overlap, reference uniqueness, or temporal gaps by itself. Add separate controls if those are required. Duplicate reference matches must not inflate a count; use existence logic, with separate duplicate/overlap controls. Use explicit as-of inputs or business dates rather than clock-dependent definitions where possible.

## Implementation and expected validation

All SQL exercises: [session folder](../../sql/21_custom_dmfs/README.md). Review inputs first, run 01–06, then optional 07–09. Set the run identifier with `SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING());` exactly. Keep identifiers and query IDs with evidence. Session 20 observation applies: a valid schedule is required before adding an association. For cost control set an infrequent valid schedule, attach, then suspend with an empty schedule and verify the actual status even if a statement failed. Do not leave recurring lab runs enabled. An empty schedule is not ongoing monitoring evidence. Validate direct calls separately from scheduling.

| Record | Period violation | Affiliation at effective date violation | Non-null FK orphan |
|---|---|---|---|
| 1 | no | no | no |
| 2 | no | no | no |
| 3 | yes | no | no |
| 4 | yes | no | no |
| 5 | yes | yes | no |
| 6 | no | yes | yes |
| 7 | no | yes | no |
| 8 | no | yes | no (NULL key separately) |
| Total | 3 | 4 | 1 |

One null key, 8. At least one valid affiliation is enough for the custom temporal check, so overlapping references need independent controls. Reference master has 2 rows. Empty source can produce zero violations without assurance; empty reference can indicate failed ingestion instead of business-data defects. The guarded evaluator returns UNKNOWN for either until scope/coverage is established. Test positive/negative subsets, same-day boundaries, open-ended ranges, NULLs, missing key, reference duplicates, invalid reference ranges, overlapping intervals and empty scope; extended cases not executed here. For privacy use only sanitized aggregate counts outside the synthetic lab.

## Native referential integrity comparison

Standard Snowflake table PK/FK constraints are generally informational rather than enforced (hybrid tables differ); NOT NULL and other supported enforced constraints must be considered independently. Native REFERENTIAL_INTEGRITY_COUNT measures non-null orphan keys against a referenced set; a separate NULL_COUNT covers mandatory keys. The native metric's supported association syntax takes a referenced table; it is not a directly callable metric. It cannot substitute for a domain rule involving effective dates, plan mappings or interval validity. Prefer native checks for straightforward key existence; use custom DMF only to fill the temporal gap. The optional native metric exercise has a SQL independent comparator, not a claimed result. See current docs before relying on support in a trial.

## Native association inventory and compliance

SHOW DATA METRIC FUNCTIONS/DESC FUNCTION reveal definitions and signatures. Information Schema DATA_METRIC_FUNCTION_REFERENCES provides object-scoped association metadata; Account Usage supports historical/account-scale reconciliation, with latency and access constraints. Retain REF_ID, exact metric database/schema/name, signature, ordered REF_ARGUMENTS including reference table/columns, schedule and status, collection role and freshness; inspect actual multi-table argument structure before writing a normalizer. Never infer coverage from name alone or string matching across unrelated tables. A configured metric with bad columns, wrong version, or disabled schedule does not prove required operational coverage.

Start from policy-required scope, left join inventory and measurements. Separate configuration, scope evidence, scheduled freshness, and measured quality. The SQL fixtures show PASS/FAIL/UNKNOWN behavior and duplicate/wrong-run guards; they are a normalized reference adapter, not a deployed native account-wide parser. A complete inventory with an absent required binding is FAIL; incomplete or invisible inventory is UNKNOWN. For stale, duplicate, missing, incorrect-run or empty evidence, quality is UNKNOWN. A proven threshold breach is FAIL and zero with valid evidence is PASS. Aggregate per contract; zero denominators are NULL; keep evidence coverage separate from compliance rate. Applicable mandatory gates block FAIL and UNKNOWN; exemptions require explicit approval and expiry. Empty policy scope must be reported as a scope-level evidence gap unless explicitly not applicable.

## Enterprise DQ architecture and evidence-first operating model

Policy council owns mandatory outcomes and exception criteria; governance engineering maintains central catalog, versioned custom DMFs, standard controls and templates; domain teams choose native DMF or approved equivalent dbt tests, deploy and operate their checks; stewards approve semantic mappings and own resolution with engineers; platform security manages grants. Governance monitors whether requirements are satisfied, not whether every team calls the same script. Align checks with canonical model/affiliate rules and use ordinary native metrics before new definitions.

1. Define control ID, version, applicability, severity, threshold, cadence, valid implementations, evidence freshness and ownership.
2. Resolve canonical semantic inputs against real columns plus verified reference data identity. Column-name dictionary/classifier or metadata/AI may suggest candidate tags; sensitivity classification is not a reliable business semantic mapping on its own. Keep candidate separate from approved values; require steward approval, test precision/recall, multi-match and no-match, and avoid conflict with other tag writers. Never turn unresolved mappings into an exemption.
3. Publish shared versioned library and implementation guides; domain CI chooses appropriate implementation. For example PLAN_ID and HEALTH_PLAN_CODE may serve PLAN_IDENTIFIER after validation.
4. Collect live associations and results plus authorized dbt test evidence, normalize to common contract, verify freshness/source and run scope.
5. Reconcile and report missing/incorrect configuration separately from quality failures; route to accountable domain and block publication for mandatory failed/unknown controls. Require revalidation after fix or schema/reference changes.

For new affiliations, keep canonical reference centrally governed; each partner can use a mapping approved for its source, without duplicating every control or forcing shared raw data visibility. Restrict reference SELECT; validate semantics and data isolation before publication. Native monitor first; add custom adapter only where native inventory cannot establish the requirement. Do not introduce a second metrics infrastructure just to render reports.

## RBAC and version lifecycle

Create DMFs under a governance-owned schema with a narrowly authorized deployer. Grant parent USAGE and exact-signature USAGE on shared DMFs to domain owners; grant CREATE DATA METRIC FUNCTION only to deployer; EXECUTE DATA METRIC FUNCTION on account to appropriate authorized owner execution roles for scheduled use as required. Direct calls require access to inputs; associations require appropriate owner authority and reference privileges. Managed access grant rules still apply. No broad ACCOUNTADMIN practice or granting raw PHI to reviewers; report aggregate evidence. Review effective secondary roles and policy-filtered visibility; test runtime and deny paths before release.

Version metric implementation and control independently. Create V2 alongside V1, grant, test positive/negative cases, inventory all references and affected domain owners, establish schedule before adding, dual-run on identical scope and compare, migrate associations deliberately, verify actual bindings/measurements, approve switch, retire V1 only after zero remaining references and retention review. Rollback reuses V1 if retained. Avoid CREATE OR REPLACE for shared metric lifecycle. Promote same reviewed SQL through environments with target-specific binding and grants. Schedule/resume changes are operational configuration, not a code semantic version.

## dbt integration

Prefer a dbt singular or generic data test returning violating rows (not a count row) using equivalent SQL for release gates. For example:

```sql
-- tests/member_affiliation_valid_at_effective_date.sql
select m.record_id
from {{ ref('member_eligibility') }} m
where not exists (
    select 1 from {{ ref('plan_affiliation_reference') }} p
    where p.plan_id = m.plan_id
      and m.effective_date >= p.affiliation_start_date
      and (p.affiliation_end_date is null
           or m.effective_date <= p.affiliation_end_date)
)
```

Tag test metadata with control ID/version; preserve dbt invocation ID, test unique_id, compiled SQL/hash or version, model/reference identities, environment, completion time, severity, threshold, actual failures and status from artifacts. A skipped/error or unrun test is UNKNOWN, not PASS. Verify equivalence on shared fixtures; enforce source/reference coverage independently. For scheduled monitoring use managed DMF associations in model deployment SQL or a reviewed idempotent post-deploy macro that inspects existing associations and schedule, avoids destructive replacement and rebinds after relation recreation. Do not blindly append ADD to every dbt run. Avoid redundant scheduled scans when equivalent freshness is met. dbt tests are release/run checks, DMFs are native ongoing monitoring; complementary rather than forced duplicates. Never upload failed PHI rows to artifact storage.

## Cost, security and validation limitations

Scheduled DMFs use Snowflake-managed compute and may incur serverless charges; direct calls and dbt typically use query compute. Budget serverless separately from warehouse resource monitors, set schedule based on risk/change/freshness, use selective scope and measure actual native usage. Monitor reference scans, metric cardinality, duplicate checks, frequency and ownership. Report actual costs only from usage evidence. Restricted fixture publication, runtime roles, schedule suspension, direct outputs, native result ingestion, tests and cost are learner follow-up items not independently verified. No report of domain/ontology unblocking; bookmarks remain unchanged.

## References

- [Custom DMFs](https://docs.snowflake.com/en/user-guide/data-quality-custom-dmfs)
- [CREATE DATA METRIC FUNCTION](https://docs.snowflake.com/en/sql-reference/sql/create-data-metric-function)
- [Working with DMFs](https://docs.snowflake.com/en/user-guide/data-quality-working)
- [REFERENTIAL_INTEGRITY_COUNT](https://docs.snowflake.com/en/sql-reference/functions/dmf_referential_integrity_count)
- [Constraints](https://docs.snowflake.com/en/sql-reference/constraints-overview)
- [Native association inventory](https://docs.snowflake.com/en/sql-reference/functions/data_metric_function_references)
- [Results contract](../architecture/compliance-results-contract.md)
