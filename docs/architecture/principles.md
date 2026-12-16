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
