# Learning progress

This tracker records the reference implementation, not every learner's progress. Fork and update it for your own course. A merged PR alone does not prove a live control works.

| Lesson | Status | PR | Evidence / remaining checks |
| --- | --- | --- | --- |
| 01 — Environment and authentication | Substantially complete; local validation pending | [#1](https://github.com/thompsta/snowflake-governance-lab/pull/1) (merged) | OAuth connection confirmed in session notes; uv.lock committed; [merge CI passed](https://github.com/thompsta/snowflake-governance-lab/actions/runs/47544037049). Local uv sync, pytest, CLI example and VS Code setup not yet confirmed. |
| 02 — Compute governance | Hands-on complete; PR review pending | Lesson 02 branch | [Learning notes](../learning_notes/day_02_wh_compute_gov.md); final assessment 10/10; drift and remediation observed by learner. CI, notification delivery and committed validation script execution not confirmed. |
| 03–30 | Not started | — | See [roadmap](30-day-roadmap.md). |

## Lesson 01 closeout

From the repository root, run `uv sync --locked`, `uv run pytest -q` and `uv run python -m governance.cli`. Confirm local editor setup. The encoding warning is non-blocking unless it affects execution. No live DDL is required for Lesson 01.

## Lesson 02 scope

Understand virtual warehouses, sizing, credit consumption, auto-suspend/resume, resource monitors and their limitations. Review and validate the existing warehouse SQL in an isolated trial. Record actual observations, cost guardrails, Databricks comparisons and enterprise implications before submitting the lesson PR.
