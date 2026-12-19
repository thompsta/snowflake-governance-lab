# Learning progress

This tracker records the reference implementation, not every learner's progress. Fork and update it for your own course. A merged PR alone does not prove a live control works.

| Lesson | Status | PR | Evidence / remaining checks |
| --- | --- | --- | --- |
| 01 — Environment and authentication | Substantially complete; local validation pending | [#1](https://github.com/thompsta/snowflake-governance-lab/pull/1) (merged) | OAuth connection confirmed in session notes; uv.lock committed; [merge CI passed](https://github.com/thompsta/snowflake-governance-lab/actions/runs/47544037049). Local uv sync, pytest, CLI example and VS Code setup not yet confirmed. |
| 02 — Compute governance | Hands-on complete; merged | [#2](https://github.com/thompsta/snowflake-governance-lab/pull/2), [#3](https://github.com/thompsta/snowflake-governance-lab/pull/3) | [Learning notes](../learning_notes/day_02_wh_compute_gov.md); final assessment 10/10; drift and remediation observed by learner. CI, notification delivery and committed validation script execution not confirmed. |
| 03 — Databases, schemas and ownership | Hands-on complete; PR review pending | Lesson 03 branch | [Learning notes](../learning_notes/day_03_databases_schemas_ownership.md); 21/21 tasks, final 18/20; partial architecture 7/12 PASS; committed scripts and CI not independently verified. |
| 04 — Account role hierarchy | Hands-on complete; PR review pending | Session 04 branch | [Learning notes](../learning_notes/day_04_account_role_hierarchy.md); 8/8 behavioral PASS, 8/8 inspection tasks, assessment 23.5/30; three exception queries empty, evidence completeness unconfirmed. |
| 05 — Database roles and grants | Hands-on complete; PR review pending | Session 05 branch | [Learning notes](../learning_notes/day_05_database_roles_and_grants.md); 34/34 exercises, 23/23 reported security tests, final 10/10, cumulative 45/50; formal compliance evidence unverified. |
| 06 — Managed access and RBAC validation | Hands-on and assessment complete; merged | [#9](https://github.com/thompsta/snowflake-governance-lab/pull/9) | [Learning notes](../learning_notes/day_06_managed_access.md); learner reported 6/6 managed access tests, future grant behavior, RBAC-004–008 and drift remediation passed; assessment 9.5/10. Pipe operator worked; implicit and captured query IDs failed, explicit ID worked. Root cause unconfirmed; committed scripts and live evidence not independently verified. |
| 07 — CoCo setup and fundamentals | Blocked — external dependency | Session 07 bookmark PR | [Learning notes](../learning_notes/day_07_cortex_code.md); CLI installed, account enablement and AWS_US observed; CLI and Snowsight authorization fail. Trial entitlement unverified; security validation, cleanup and assessment pending. |
| 08 — Direct row access and plan entitlements | Hands-on and assessment complete; PR review pending | Session 08 branch | [Learning notes](../learning_notes/day_08_row_access_entitlements.md); 10/10; learner-reported native and mapping behavioral PASS; historical evidence partially UNKNOWN due to latency; native baseline restored; scripts not independently executed. |
| 09 — Dynamic masking | Hands-on and assessment complete; PR review pending | Session 09 branch | [Learning notes](../learning_notes/day_09_dynamic_masking.md); 10/10; A1–A5 learner-marked PASS; revocation, cross-domain and audit evidence not separately confirmed. |
| 10 — Context-aware masking | Learning and assessment complete; cleanup pending | Session 10 branch | [Learning notes](../learning_notes/day_10_context_aware_policies.md); 9/10; Plan B NONE/ALL matrices observed; owner direct entitlement revocation confirmed; consumer denial unconfirmed; Account Usage pending; scripts not independently executed. |
| 11 — Enterprise tag taxonomy | Hands-on and assessment complete; PR review pending | [#16](https://github.com/thompsta/snowflake-governance-lab/pull/16) | [Notes](../learning_notes/day_11_tag_taxonomy.md); 9/10; learner reported core complete; account-wide extension pending live validation. |
| 12 — Semantic-aware tag-based masking | Learning and assessment complete; PR review pending | Session 12 branch | [Notes](../learning_notes/day_12_tag_based_masking.md); 9/10; no learner-reported exceptions; dynamic SQL adaptation supplied; generalized collector and committed scripts pending live validation. |
| 13 — Metadata-driven row access | Learning and assessment complete; PR review pending | Session 13 branch | [Notes](../learning_notes/day_13_metadata_driven_row_access.md); 8/10; no learner-reported exceptions; individual live evidence and committed scripts unverified. |
| 14 — Composable ABAC | Learning and assessment complete; PR review pending | Session 14 branch | [Notes](../learning_notes/day_14_composable_abac.md); 10/10; no learner-reported exceptions; individual live evidence and committed scripts unverified. Prototype deployment deferred to Sessions 23–25. |
| 15 — Horizon Catalog, discovery, lineage and contacts | Learning and assessment complete; PR review pending | Session 15 branch | [Notes](../learning_notes/day_15_horizon_catalog_lineage.md); 9/10; no learner-reported exceptions; individual live evidence and committed scripts unverified. |
| 16 — Metadata standards and AI descriptions | Learning and assessment complete; PR review pending | Session 16 branch | [Notes](../learning_notes/day_16_metadata_standards.md); 8.5/10; Cortex unavailable, AI generation/accuracy/cost UNKNOWN; learner corrected GET_CONTACTS EMAIL; live scripts unverified. |
| 17 — Automated sensitive data classification | Learning and assessment complete; PR review pending | Session 17 branch | [Notes](../learning_notes/day_17_automated_sensitive_data_classification.md); 95/100; learner reported additive custom classification and auto-tagging, no exceptions; AI, cost, background evidence and committed SQL execution unverified. |
| 18 — Automatic tagging and policy activation | Learning and assessment complete; PR merged | [#33](https://github.com/thompsta/snowflake-governance-lab/pull/33) | [Notes](../learning_notes/day_18_automatic_tagging_policy_activation.md); 95/100; SHOW PARAMETERS corrected; background classification and committed SQL unverified. |
| 19 — Custom classifiers, bulk enrichment and accuracy validation | Learning and assessment complete; PR review pending | [#36](https://github.com/thompsta/snowflake-governance-lab/pull/36) (open) | [Notes](../learning_notes/day_19_custom_classifier_accuracy.md); 95/100; learner-confirmed UUID correction and manual conflict; P3 reported, P4/P5 screenshot; no remaining exceptions reported. Actual benchmark scores, scheduled, complete behavioral, optional multi-tag and committed SQL execution unverified. |
| 20 — System Data Metric Functions | Learning and assessment complete; PR review pending | Session 20 branch | [Notes](../learning_notes/day_20_system_dmfs.md); 95/100; learner observed schedule prerequisite for association and corrected UUID syntax; no remaining exceptions reported. Direct results, final schedule, actual cost and committed scripts not independently verified. |
| 21 — Custom Data Metric Functions | Learning and assessment complete; PR review pending | Session 21 branch | [Notes](../learning_notes/day_21_custom_dmfs.md); 94/100; no learner-reported exceptions. Synthetic expected counts, live outputs, privileges, schedules, native evidence and costs not independently verified. |
| 22–30 | Not started | — | Session 22 next; 31–32 remain bookmarked. See [V12 roadmap](30-day-roadmap.md). |
| 31 — Native ontology domains | Blocked — feature unavailable (bookmarked) | Bookmark PR | [Conceptual notes](../learning_notes/day_31_ontology_domains.md); learner reports Business Ontology absent from trial UI. SQL, grants, behavioral tests and assessment deferred; live evidence UNKNOWN. |
| 32 — Business ontology lifecycle | Deferred — Session 31 dependency (bookmarked) | Bookmark PR | Resume after native ontology availability and Session 31 validation; live evidence UNKNOWN; assessment not started. |
| 33 — Cortex Sense and ontology | Not started | — | After 26; context security and capstone handoff. |
| 34 — Agent identity, RBAC and RSS | Not started | — | After 22; test-user session restrictions. |
| 35 — Agent-aware protection and assurance | Not started | — | After 34; before 36. |
| 36 — Governance state capture and authority | Not started | — | After 35; approved manifest and provenance. |
| 37 — Environment-aware promotion and CI/CD | Not started | — | After 36; three-way plan and guarded apply. |
| 38 — Governed publication and metadata lifecycle | Not started | — | After 37; target-specific protection and publication tests. |
| 39 — Multi-account architecture, replication and failover | Not started | — | After 38; before 23; topology/preflight and live evidence only if available. |

## Lesson 01 closeout

From the repository root, run `uv sync --locked`, `uv run pytest -q` and `uv run python -m governance.cli`. Confirm local editor setup. The encoding warning is non-blocking unless it affects execution. No live DDL is required for Lesson 01.

## Lesson 02 scope

Understand virtual warehouses, sizing, credit consumption, auto-suspend/resume, resource monitors and their limitations. Review and validate the existing warehouse SQL in an isolated trial. Record actual observations, cost guardrails, Databricks comparisons and enterprise implications before submitting the lesson PR.

## Interactive workflow

Use the Snowflake VS Code extension for interactive SQL; CLI is optional for interactive lessons and retained for automation and CI.

## Optional dbt extension

Track D1–D4 separately in [dbt extensions](dbt-extensions.md). All four are planned, not started; no live evidence yet.
