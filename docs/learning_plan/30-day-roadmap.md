# Snowflake governance lab — 30-lesson roadmap (V7)

This is a self-paced curriculum, not a calendar commitment. Budget roughly 45–60 minutes per lesson, but take longer for deep dives or complete multiple lessons in one day. Request the next lesson when ready. Understanding and validated outcomes matter more than elapsed time.

## How to work through a lesson

1. Learn the concepts and compare relevant Databricks patterns.
2. Build or inspect the implementation in an isolated trial using SQL-first tooling.
3. Validate behavior and record evidence; distinguish offline tests from live execution.
4. Capture learning notes: objectives, concepts, implementation, platform comparisons, enterprise implications, discoveries, reflections, open questions and references.
5. Complete a knowledge check and submit a lesson-specific pull request for review. Merge after review; record any deferred checks explicitly.

Use a branch such as `lab/02-compute-governance`. Keep all lesson notes under `docs/learning_notes/` using `day_XX_topic.md` filenames. Track progress in [learning-progress.md](learning-progress.md). Ask for the next lesson, resume, deep dive, capture notes or finalize the current lesson as needed.

## Direction and scope

Automated enterprise data governance is the primary focus. Healthcare affiliation is the business context: assume an established fictional canonical model into which engineering maps incoming partner data, regardless of source technology. Use synthetic data only.

Preserve completed lessons 01–06 and lesson 07. Target 60 minutes per lesson: 10 minutes concepts, 25 implementation, 10 validation, 5 assessment, 10 notes and PR. Use three final questions (conceptual multiple choice, applied multiple choice/select-all, architecture judgment); avoid routine intermediate reporting. Prefer pipe operators for immediate SHOW-result evaluation where applicable. One primary objective and deliverable per lesson. Optional deep dives do not expand the core curriculum. SQL-first; no Terraform. Use CoCo where available, with SQL-based alternatives and explicit evidence gaps when features or privileges are unavailable.

## Native-first architecture (applies to lessons 08–30)

Leverage native Snowflake capabilities wherever they adequately satisfy enterprise governance control objectives. Introduce custom infrastructure only when a demonstrated functional, scalability, operational, or regulatory gap justifies the additional complexity. Evaluate native coverage, latency, retention, privileges, cost and operational burden before extensions. Use SHOW and Information Schema for immediate checks; Account Usage for historical evidence. Custom history, SCD2, ledgers, procedures and persisted scorecards are conditional on documented gaps, not mandatory infrastructure. Keep deterministic evaluation of unmet control objectives lightweight; prefer native monitoring and reporting. Record evidence gaps as UNKNOWN.

## Curriculum

| Lesson | Focus |
| ---: | --- |
| 1 | Trial, Snowflake CLI, VS Code, uv |
| 2 | Warehouses, credits, auto-suspend/resume, resource monitors and compute governance |
| 3 | Databases, schemas, ownership |
| 4 | Account role hierarchy |
| 5 | Database roles and grants |
| 6 | Managed access and RBAC validation (including future grants) |
| 7 | CoCo setup and fundamentals — Configure interface, permissions and safe SQL assistance; SQL fallback. |
| 8 | Direct row access and plan entitlements — Native entitlement roles and context-aware policies first; mapping-table comparison, common isolation tests, Account Usage audit and gap analysis. |
| 9 | Dynamic masking and unmasking entitlements — Direct masking, generic versus domain-specific unmask roles, PHI/PII, separation of privileges. |
| 10 | Advanced context-aware access policies — Compare CURRENT_ROLE, INVOKER_ROLE, IS_ROLE_IN_SESSION, IS_GRANTED_TO_INVOKER_ROLE and database-role equivalents where applicable; AND/OR paths, views and inherited roles. |
| 11 | Enterprise tag taxonomy and lifecycle management — Descriptive versus enforcement tags; ownership, allowed values, inheritance, propagation, conflicts, dependency inventory and retirement. |
| 12 | Collision-resistant tag-based masking — Authoritative enforcement tags, type coverage, direct overrides, deliberate collision tests, safe migration and effective masking validation. |
| 13 | Metadata-driven row access and enforcement assurance — Verify native tag-based row access availability and syntax; signatures, aliases, inheritance, new assets, direct-policy fallback, lifecycle impact and combined security regression. |
| 14 | Composable ABAC and enforcement validation — Verify restrictive/permissive composition and direct overrides; synthetic negative tests and preventive publication design. |
| 15 | Horizon Catalog, discovery and lineage — Inventory, discovery, lineage and governance visibility. |
| 16 | Metadata standards and AI-generated descriptions — Generate and review table/column descriptions against standards. |
| 17 | Automated sensitive data classification — Native semantic/privacy categories, classification profiles, new/existing tables, scheduling, coverage and cost. |
| 18 | Automatic tagging and policy activation — Classification-to-tag mapping, automatic/manual/inherited/propagated tags, conflicts, masking activation, trusted affiliation metadata and exposure-window tests. |
| 19 | Custom classifiers, bulk enrichment and accuracy validation — Synthetic healthcare identifiers, false positives/negatives, bulk AI metadata, steward corrections and coverage scorecard. |
| 20 | System Data Metric Functions — Implement system metrics. |
| 21 | Custom Data Metric Functions — Evaluate native metrics first; implement a custom metric only for an unmet quality objective. |
| 22 | DMF scheduling, expectations and monitoring — Include entitlement and PLAN_ID quality checks. |
| 23 | Affiliation contracts and security publishing gates — Versioned standards; block consumer access until signatures, tags, effective policies and negative tests pass; FAIL/UNKNOWN block. |
| 24 | Native RBAC, RAP and ABAC evidence and targeted deterministic checks — PASS/FAIL/UNKNOWN; effective access, policy coverage, overrides and entitlement drift. |
| 25 | Automated governance and effective policy coverage scorecard — Use native evidence and reporting first; persist only where retention, provenance or control requirements justify it. |
| 26 | Built-in and custom CoCo governance skills — Evidence-backed interpretation and recommendations; human review. |
| 27 | SQL automation and CoCo steward assistant — SQL change management, CI, stewardship workflow, review and activity reporting. |
| 28 | Capstone: onboard a new affiliation partner — Canonical conformance, contracts, roles, entitlements and automated discovery. |
| 29 | Capstone: cross-plan isolation, sharing and security testing — Negative tests, masking, row access, lineage and sharing including non-Snowflake partner considerations. |
| 30 | Capstone: enterprise architecture and executive readout — Evidence-backed scorecard, operating model, ownership and remediation. |

## Mandatory tag enforcement architecture (lessons 11–13)

Follow the [tag enforcement and lifecycle curriculum](tag-enforcement-lifecycle.md). Separate descriptive metadata from authoritative enforcement assignments; demonstrate collision behavior and safe lifecycle transitions with synthetic fixtures. Require native policy comments describing architectural intent. Treat unverified protection as UNKNOWN and block publication until required security checks pass.

## Mandatory cumulative automation exercise

Create a synthetic MEMBER_ELIGIBILITY table with member ID, name, SSN, date of birth, PLAN_ID and status, without manually applying column tags. Discover, classify, automatically tag, validate masking and resolve affiliation scope from trusted contracts (not probabilistic classification), verify effective row isolation, then publish only after required protections pass. Capture asynchronous exposure-window tests and classification accuracy. Keep consumer grants off unvalidated build assets. Preview features must be verified against official documentation and account availability; use GA direct policies and controlled metadata-driven attachment if unavailable. Never infer protection from a tag alone.

## Capstone

Use a synthetic newly affiliated claims dataset already mapped to a simplified canonical model. Discover assets, classify sensitive columns, apply approved tags, propose metadata, inspect protection controls, attach quality metrics, and generate an evidence-backed compliance scorecard and stewardship recommendations. AI-generated definitions and remediation require human review; deterministic controls determine compliance. Missing evidence remains UNKNOWN.

Full ETL, production IAM, multi-account sharing deployments, clean rooms, autonomous remediation and custom applications are optional extensions, not core deliverables. Validate feature availability, cost and privileges before live execution.

The engineer builds, the architect evaluates scale/security, and the manager identifies ownership and metrics.
