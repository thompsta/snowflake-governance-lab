# Governance architecture principles

| ID | Principle | Required practice |
|---|---|---|
| ARCH-001 | Native first | Evaluate built-in Snowflake capabilities before extensions. |
| ARCH-002 | SQL first | Prefer views, functions, policies and tasks; no Terraform. |
| ARCH-003 | Deterministic by design | Objective assertions are reproducible SQL or native measurements. |
| ARCH-004 | Evidence driven | Capture source, scope, freshness and limitations. |
| ARCH-005 | Policy as code | Version requirements separately from implementation. |
| ARCH-006 | Agent enabled | Skills interpret authoritative results and assist reviewed stewardship. |
| ARCH-007 | Standardized reporting | Shared result contract and metric semantics. |
| ARCH-008 | Native experience | Evaluate Horizon and Snowsight before custom UI. |
| ARCH-009 | Minimal infrastructure | Document gaps, alternatives, cost and ownership before extensions. |
| ARCH-010 | Security by design | Least privilege, separation of duties and behavioral tests. |
| ARCH-011 | Scope-independent evaluation | Reuse control logic across database, schema and explicit asset scopes. |
| ARCH-012 | Separate collection and evaluation | Collect native evidence once; evaluate with deterministic set-based SQL. |
| ARCH-013 | Evidence completeness | Reconcile expected inventory, failures, duplicate keys and freshness; missing evidence is UNKNOWN. |

| ARCH-014 | Agent least privilege | Native session restrictions complement RBAC; restrict indirect execution and role paths. |
| ARCH-015 | Context-aware authorization | Human entitlements do not automatically authorize delegated agent access to sensitive values. |
| ARCH-016 | Reusable agent protection | Centralize approved policy logic and validate function context before reuse. |
| ARCH-017 | Agent assurance | Verify identity, effective privileges, data visibility and audit evidence before approval. |

## Decision hierarchy

1. Built-in native controls, monitoring and reporting.
2. Thin SQL views over native metadata and deterministic checks; native tasks only when needed.
3. Agent skills for interpretation, recommendations and approved workflows, not objective control evaluation.
4. Snowflake-hosted application only for a demonstrated interface gap; Streamlit still requires custom code.
5. External services only by documented exception.

Assess feature availability (GA/preview), edition, permissions, coverage, latency, retention, cost and operational ownership. Persist evidence only for justified audit, reproducibility or retention needs. Avoid duplicate catalogs and custom orchestration. Use immediate SHOW/Information Schema where appropriate and Account Usage for historical evidence. Missing evidence is UNKNOWN.

At PR closeout identify applicable principle IDs, evidence and exceptions; no extra learner checkpoint required.

## Classification lifecycle and scale

| ID | Principle | Required practice |
|---|---|---|
| ARCH-018 | Provenance-aware governance reconciliation | Compare desired configuration, actual assignments, approved overrides and effective protection; expand–migrate–contract; never silently weaken security. |
| ARCH-019 | Scope-first governance automation | Prefer native database/schema associations and set-based evidence; iterate only for targeted remediation or documented gaps. |

Centralize reusable mechanisms per environment with distributed accountability and separated administration. Validate cross-database dependencies. Native classification is discovery, not authorization. Required security FAIL/UNKNOWN blocks publication.

## Governance state and promotion

| ID | Principle | Required practice |
|---|---|---|
| ARCH-020 | Explicit governance state authority | Designate one authoritative writer per field and asset scope; separate versioned mechanisms/code-owned intent, approved steward-native business state, derived runtime classifications/tags, effective evidence and environment bindings. Preserve provenance and approval; do not recreate a catalog or promote every effective assignment as direct. |
| ARCH-021 | State-aware governance promotion | Resolve logical identity into verified target account/scope; reconcile last approved baseline, desired change and fresh actual state. Apply reviewed explicit deltas in dependency order; preserve local approved state and effective protections; verify destination behavior before controlled publication. Use replication only for authorized data/DR use cases, not as ordinary metadata CI/CD. |

Follow [governance state promotion](governance-state-promotion.md) and [Sessions 36–39](../learning_plan/governance-state-sessions.md). No raw data, secrets or sensitive metadata in portable artifacts. Unknown provenance, stale plan, unresolved dependencies or unauthorized drift prevent automatic mutation; required security FAIL/UNKNOWN blocks publication. Source evidence never establishes current destination PASS. Prefer native capabilities; a thin export/reconciliation helper is permitted only for documented gaps. Separate account/role credentials and approvals; single-account fixtures do not prove multi-account behavior.

## Session 19 — Separation of activation, discovery and stewardship

Extend ARCH-010–013 and ARCH-018–021 rather than create duplicate principles: validate labeled classifier precision/recall and evidence coverage by version; treat detection as probabilistic, not authorization. Protect by verified restrictive inheritance, refine through reviewed native classification, and preserve steward intent under one authoritative writer per field/scope. Prefer evaluating one stable activating tag with independently owned semantic and restrictive exception context tags, and one compatible masking policy per type; no competing policy attachments. See [multi-tag masking](multi-tag-masking.md), [tag precedence](tag-precedence-reference.md) and [guarded classifier authority migration](classifier-ownership-migration.md). Missing activation/signature, unresolved conflict/unknown evidence or failed authorization blocks publication. The dedicated activation composition is a proposed pattern pending actual behavioral tests; use validated baseline alternatives when unsupported. Do not change protected assets simply to clear classifier errors.

## Native declarative deployment

| ID | Principle | Required practice |
|---|---|---|
| ARCH-022 | Native declarative governance deployment | Prefer Snowflake DCM Projects for supported code-owned desired state; version SQL definitions, grants and attachments with environment-scoped targets; use guarded supplemental native SQL for unsupported class objects, properties or associations; keep dbt, stewards and classification as their designated authorities. Preview requires explicit validation and approval. |
| ARCH-023 | Plan-reviewed, evidence-backed deployment | Review native PLAN plus expected-before target checks, ownership and destructive/security effects; pin approved release and target, replan on drift, use least privilege and verify actual post-deploy behavior. A removed managed declaration is potentially destructive; use supported unmanage/handoff or reviewed migration rather than omission. No PLAN/DEPLOY success or stale source evidence substitutes for current destination PASS. |

See [DCM governance reference](dcm-governance.md) and mandatory Sessions 36–39. These extend ARCH-020–021, not a new custom state engine. Protect restricted candidates through partial failures; preserve provenance and unrelated writers.

## Governance developer enablement — ARCH-005, ARCH-022–023

Prefer thin, centrally reviewed native Jinja macros that make compliant deployment easy. Distinguish recommended defaults, delegated override scope, fixed mandatory requirements and approved scoped exceptions (expiry and provenance). Version macro and policy independently; no hidden override of mandatory values via deployment variables. Macro use is not itself compliance; check rendered intent for bypass/semantic weakening and reconcile actual native state regardless of writer. Invalid input stops the plan rather than silently omitting a managed definition. See [macro reference](dcm-governance-macros.md).
