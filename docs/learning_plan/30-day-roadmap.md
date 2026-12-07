# Snowflake governance lab — 30-lesson roadmap (V5)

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

Keep the first three lessons unchanged. Target 60 minutes per lesson: 10 minutes concepts, 25 implementation, 10 validation, 10 assessment, 5 notes and PR. One primary objective and deliverable per lesson. Optional deep dives do not expand the core curriculum. SQL-first; no Terraform. Use CoCo where available, with SQL-based alternatives and explicit evidence gaps when features or privileges are unavailable.

## Curriculum

| Lesson | Focus |
| ---: | --- |
| 1 | Trial, Snowflake CLI, VS Code, uv |
| 2 | Warehouses, credits, auto-suspend/resume, resource monitors and compute governance |
| 3 | Databases, schemas, ownership |
| 4 | Account role hierarchy |
| 5 | Database roles and grants |
| 6 | Managed access and RBAC validation (including future grants) |
| 7 | CoCo setup and fundamentals |
| 8 | Horizon Catalog and discovery |
| 9 | Metadata standards and descriptions |
| 10 | Enterprise tag taxonomy and ownership |
| 11 | Native sensitive data classification |
| 12 | Automated classification profiles |
| 13 | Automatic tagging and tag propagation |
| 14 | Custom classifiers and accuracy testing |
| 15 | AI-generated metadata |
| 16 | Bulk metadata enrichment |
| 17 | CoCo built-in governance skills |
| 18 | Custom CoCo governance skill |
| 19 | Tag-based masking and row access overview |
| 20 | System Data Metric Functions |
| 21 | Custom Data Metric Functions |
| 22 | DMF scheduling, expectations and monitoring |
| 23 | Affiliation contracts and versioned governance standards |
| 24 | Deterministic compliance engine: PASS/FAIL/UNKNOWN |
| 25 | Automated governance scorecard and evidence provenance |
| 26 | CoCo-assisted stewardship workflow |
| 27 | SQL change management and CI |
| 28 | Affiliation conformance, sharing and lineage overview |
| 29 | Automated governance onboarding capstone |
| 30 | Executive architecture and operating model |

## Capstone

Use a synthetic newly affiliated claims dataset already mapped to a simplified canonical model. Discover assets, classify sensitive columns, apply approved tags, propose metadata, inspect protection controls, attach quality metrics, and generate an evidence-backed compliance scorecard and stewardship recommendations. AI-generated definitions and remediation require human review; deterministic controls determine compliance. Missing evidence remains UNKNOWN.

Full ETL, production IAM, multi-account sharing deployments, clean rooms, autonomous remediation and custom applications are optional extensions, not core deliverables. Validate feature availability, cost and privileges before live execution.

The engineer builds, the architect evaluates scale/security, and the manager identifies ownership and metrics.
