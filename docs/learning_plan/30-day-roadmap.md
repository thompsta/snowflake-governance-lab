# Snowflake governance lab — 30-lesson roadmap

This is a self-paced curriculum, not a calendar commitment. Budget roughly 45–60 minutes per lesson, but take longer for deep dives or complete multiple lessons in one day. Request the next lesson when ready. Understanding and validated outcomes matter more than elapsed time.

## How to work through a lesson

1. Learn the concepts and compare relevant Databricks patterns.
2. Build or inspect the implementation in an isolated trial using SQL-first tooling.
3. Validate behavior and record evidence; distinguish offline tests from live execution.
4. Capture learning notes: objectives, concepts, implementation, platform comparisons, enterprise implications, discoveries, reflections, open questions and references.
5. Complete a knowledge check and submit a lesson-specific pull request for review. Merge after review; record any deferred checks explicitly.

Use a branch such as `lab/02-compute-governance`. Keep notes under `docs/learning-notes/` for new lessons; retain existing notes in their original location. Track progress in [learning-progress.md](learning-progress.md). Ask for the next lesson, resume, deep dive, capture notes or finalize the current lesson as needed.

## Curriculum

| Lesson | Focus |
| ---: | --- |
| 1 | Trial, Snowflake CLI, VS Code, uv |
| 2 | Warehouses, credits, auto-suspend/resume, resource monitors and compute governance |
| 3 | Databases, schemas, ownership |
| 4 | Account role hierarchy |
| 5 | Database roles and grants |
| 6 | Managed access, future grants |
| 7 | RBAC testing |
| 8 | Horizon discovery |
| 9 | Metadata and descriptions |
| 10 | Object tagging and ownership |
| 11 | Sensitive data classification |
| 12 | Dynamic masking |
| 13 | Row access policies |
| 14 | Security validation |
| 15 | Data metric functions |
| 16 | Quality monitoring and costs |
| 17 | Lineage |
| 18 | Access history |
| 19 | ACCOUNT_USAGE and INFORMATION_SCHEMA |
| 20 | Evidence normalization |
| 21 | Governance compliance scorecard |
| 22 | Versioned standards YAML |
| 23 | Deterministic PASS/FAIL/UNKNOWN |
| 24 | Scoring and provenance |
| 25 | Agent skill for explanation |
| 26 | SQL change management and CI |
| 27 | Cortex Analyst and semantic views |
| 28 | Operating model and KPIs |
| 29 | End-to-end capstone |
| 30 | Architecture walkthrough |

The engineer builds, the architect evaluates scale/security, and the manager identifies ownership and metrics. Feature availability depends on trial edition/privileges.
