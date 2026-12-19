# Snowflake Native Governance Framework (NGF)

**Proposal and demonstration plan — state and publication fixtures scheduled for Sessions 36–39; integration and live validation scheduled for Sessions 23–25; not production-ready.**

## Business value

Make trusted data available faster without trading away privacy or affiliation isolation. Today, discovering missing protections after publication creates remediation work and potential exposure. NGF moves required checks before consumer access, while continuously identifying drift in existing assets. It uses Snowflake's existing security, catalog and compute capabilities rather than a new application platform.

For a healthcare affiliation, engineering maps partner data to the canonical model; governance verifies ownership, sensitive-value protection, affiliation isolation and data quality before authorized consumers gain access. This is not a claim of regulatory compliance or measured savings.

Pilot measures: time from ingestion to approved publication; percentage of required controls with fresh evidence; number of unauthorized overrides; time to remediate; credits per evaluation; number of blocked unsafe publication attempts. Establish baselines before setting targets.

## Architecture

```mermaid
flowchart TD
  A[Ingestion into restricted build schema] --> B[Native discovery and classification]
  B --> C[Native tags and policies]
  C --> D[SQL evidence collection and evaluators]
  D --> E[Shared results and readiness]
  E --> F{All required controls PASS?}
  F -->|No or unknown| G[Restricted and steward remediation]
  G --> D
  F -->|Yes| H[Authorized publication workflow]
  H --> I[Consumer access]
  T[Snowflake Tasks and pipeline calls] --> D
  J[Git reviewed SQL migrations] --> C
  J --> D
  E --> K[Snowsight reporting and steward skills]
```

Use LAB_GOVERNANCE_DB and its existing governance architecture, not a parallel framework.

| Schema | Responsibility |
|---|---|
| POLICIES | Tags, classification profiles, masking and row access policies |
| CONTACTS | Native reusable stewardship, approval, support and security contacts |
| COMPLIANCE | Control definitions, scoped native evidence, set-based evaluators, SP_EVALUATE_ASSETS, SP_PUBLISH_ASSET and tasks |
| REPORTING | Shared results contract, readiness, scorecard and remediation views |

Prefer Information Schema and SHOW for immediate evidence; Account Usage for delayed historical reconciliation. Use native classification, automatic tagging, DMFs and policy enforcement where available. Persist only evaluation results and minimal run/expected-scope metadata justified by reproducibility and gating; use temporary working evidence. No external services, Terraform, duplicate catalog or custom UI. Git and SQL migrations manage code-owned mechanisms and intent; steward-native state follows approved capture/reconciliation and derived state remains native (ARCH-020–021). Agents consume results read-only and propose reviewed remediation.

## Demonstration script (to be implemented)

1. Ingest synthetic MEMBER_ELIGIBILITY into a managed-access build schema; verify effective consumer grants (including future grants and inherited roles) do not expose it.
2. Discover the new asset using native metadata; evaluate before classification completes. Missing evidence is UNKNOWN; publication is denied.
3. Apply trusted canonical affiliation mapping and native classification/tag mappings. Verify effective row access and masking; deliberately omit a required mask or introduce an unauthorized direct override on synthetic data only.
4. Show FAIL and blocked publication, then remediate and reevaluate.
5. Run dedicated test-role positive and negative tests: Plan A/B isolation, enterprise authorized access, masked/unmasked values, unknown/null plan denial, and no consumer access before release.
6. Publish through a narrowly privileged workflow only when every expected required control has fresh PASS evidence. Demonstrate approved consumer access and continued isolation.
7. Introduce a synthetic schema/policy change; demonstrate invalidated readiness and detective reconciliation. Published assets require controlled changes; a daily scan is not preventive protection.

## Implementation and review milestones

- Sessions 14–22: reuse existing evaluators and add native inventory, metadata, classification, tagging and DMF evidence.
- Sessions 36–39: define field authority, approved state artifacts, environment bindings, reviewed three-way diff and publication test fixtures; document replication dependencies and single-account fallback.
- Session 23: implement the publication contract and a restricted publication procedure, with denied and allowed cases.
- Session 24: consolidate native evidence collection and clone lifecycle checks.
- Session 25: deliver a clean-install SQL prototype, coordinating evaluator, native scheduled task (initially suspended), reporting views, repeatable demo and teardown. Review architecture, privileges, cost and failure behavior. Keep 60-minute core; deeper deployment work is optional.
- Sessions 26–27: optional agent/reporting integration and reviewed CI/CD.
- Sessions 28–30: end-to-end affiliation demo and executive readout.

## Acceptance criteria

- SQL-first, reproducible deployment into isolated synthetic lab scope, documented prerequisites, ordered scripts and safe cleanup.
- Reuse the existing [results contract](../docs/architecture/compliance-results-contract.md); reconcile expected asset/control/column scope, versions, duplicates, collection failures and freshness. No results never means PASS.
- Separate evaluator, policy administrator, publisher and consumer privileges. Allowlist object and target-role scope; no arbitrary privileged SQL. Dedicated test contexts, not owner-rights role impersonation.
- Gate checks current object identity, policy/role dependencies and evidence freshness immediately before grant; serialize governed changes/publication through the authorized workflow and document remaining race risks. No claim of atomic DDL plus validation.
- Demonstrate PASS, FAIL, UNKNOWN, missing/duplicate/stale evidence, unauthorized override, failed collection and changed dependency cases. All non-PASS required controls block. Test actual access, not tags alone.
- Scheduled discovery plus direct pipeline invocation; full reconciliation for central policy/role changes. Do not use LAST_ALTERED alone.
- Record native feature availability, privileges, latency, actual query IDs and cost where available. Unsupported features use documented native fallback or UNKNOWN, never fabricated PASS.
- Review live execution evidence before declaring the prototype complete. Provide a business-friendly README, architecture diagram, demo runbook and known limitations.

## Production considerations

The prototype is not a production authorization system. Production rollout requires platform/security approval, a threat model, concurrency and change-control design, workload/cost testing, operational ownership, incident response and validated account-specific feature support. Classification is probabilistic and cannot establish affiliation entitlement. No real PHI is used in the lab.

## Pitch

NGF is a lightweight governance control plane inside Snowflake. It turns enterprise standards into repeatable checks, uses native policies to protect data, and gives engineering a clear path to publish trusted assets. Leaders gain evidence of coverage and remediation priorities without funding another standalone governance platform.

## Session 15 discovery and accountability extension

Reuse native ASSET_INVENTORY_V and scheduled reconciliation to discover new or unevaluated assets. Combine policy references and bidirectional column lineage for impact scope; retain unresolved edges and collection outcomes. Use native effective contacts for accountability and remediation routing; avoid custom inheritance logic. Demonstrate inherited contacts on newly ingested assets, approved direct overrides and missing/failed contact evidence. Session 16 defines requirements, 23 gates applicable required contacts, 25 integrates scoped collection and results, 30 demonstrates inherited accountability. No additional external service. Contact assignment is not access authorization. See [Session 15 notes](../docs/learning_notes/day_15_horizon_catalog_lineage.md).

## Session 16 metadata enrichment
Reuse native column inventory and deterministic completeness checks. Target deficient assets, prefer approved domain definitions, optionally generate metadata-only Cortex candidates. Route via native contacts; escalate missing stewardship. Apply reviewed changes only; native asset endorsement remains independent of current compliance. Evaluate native Business Ontology and comment propagation before custom glossary or metadata synchronization. Reconcile approved mappings and stale targets; no custom certification tag or approval ledger in MVP. AI unavailability must not disable evaluation or manual remediation. Measure completeness, approval coverage, review time and cost per accepted proposal. See [Session 16 notes](../docs/learning_notes/day_16_metadata_standards.md).

## Classification lifecycle acceptance extension (Sessions 23–30)

Demonstrate centrally managed profiles associated at database/schema scope, restricted onboarding, native classification and approved masking mappings. Reconcile expected inventory, actual tags, assignment provenance, native errors and effective policy coverage. Show a manual conflict reviewed by a steward, mapping change impact analysis, compatible numeric masking and trusted plan-level isolation. Required security FAIL/UNKNOWN blocks publication. Demonstrate positive/negative tests and evidence-backed cohort scorecard; no custom full-inventory classification loop. These are pending acceptance criteria, not completed evidence.

## Governance state and multi-account publication extension (Sessions 36–39, 23–30)

Reuse [state promotion architecture](../docs/architecture/governance-state-promotion.md); no second catalog or permanent manifest repository is required. Add approved change-set/release and resolved target identity to the existing run context (minimal evidence references). Extend publication gate to verify target bindings, complete fresh target-local controls and unresolved conflicts; block stale plans and changes to dependencies. Demonstrate a steward-owned comment and manual override, derived tags excluded from replay, guarded SET/NOOP and conflict review. Compare secure view and clone/move/rebuild patterns; enforce restricted future grants, ownership and effective behavior on the actual target. Source PASS does not authorize target release. Document account topology and native replication dependency/refresh checks separately from release workflow. Unsupported/unavailable cross-account execution remains UNKNOWN. These are planned acceptance criteria, not completed implementation.

## Session 19 discovery and protection handoff

Reuse the [accuracy and provenance benchmark](../docs/learning_notes/day_19_custom_classifier_accuracy.md) and [multi-tag masking reference](../docs/architecture/multi-tag-masking.md). Protect candidates by verified restrictive inheritance and compatible type policies. Distinguish stable activation, probabilistic semantic detection and approved steward overrides (one writer per field/scope); use one applicable policy per type, not policy-per-context tag. Optional dedicated activation fixture is unverified, not an accepted prototype control. Reconcile expected scope, native errors, provenance/approval, policy references and actual authorization independently; include false positive/negative and unknown evidence in scorecards. Integrate native broad-scope classification, targeted exception review and guarded authority migration in existing demo steps 2–5; no new mandatory milestone. Required non-PASS controls keep candidate restricted.

## Native declarative delivery (ARCH-022–023)

Reuse the [DCM governance reference](../docs/architecture/dcm-governance.md) and Session 37 project for supported code-owned framework resources. Retain guarded SQL for unsupported class instances and policy bindings, preserve domain/dbt and steward ownership, review native changesets for drops/revokes/detachments and independently validate effective target controls before publication. DCM is the proposed deployer, not another compliance layer. Existing prototype acceptance remains unverified until live evidence is collected; no extra prototype milestone.
