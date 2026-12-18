# Optional dbt + AI governance extension (D1–D4)

Four self-paced one-hour sessions after the core capstone (30), or by explicit learner request after prerequisites. Preserve V12's 39 core lessons, P1–P4 and existing progress. Use SQL-first native controls; dbt is the integration layer. Read [reference architecture](../architecture/dbt-ai-governance.md), principles and results contract. Synthetic data only.

Each session: 10 min concepts, 25 build, 10 validation, 5 assessment, 10 closeout. Three final questions immediately above submission (conceptual MC, applied select-all, architecture judgment). Separate PR per session with implementation, validation and notes under docs/learning_notes/day_DN_topic.md; record exceptions and deferred evidence, no routine intermediate reporting.

| Session | Primary objective | Build | Acceptance evidence |
|---|---|---|---|
| D1 — dbt governance intent | Integrate existing dbt workflow | Minimal synthetic claims project, model YAML, persist_docs, manifest and approved taxonomy; compare DGAC CLI with native dbt validation | Valid and invalid metadata fixtures; metadata-only diff detected; documented source of truth |
| D2 — local Cortex Code skills | Shift governance left | Three project skills, reviewed YAML proposals using SQL/lineage/glossary; evaluate optional dbt MCP and central distribution | Diff with rationale, approved vocabulary, no raw data access, ambiguous terms flagged; manual fallback and UNKNOWN if Cortex unavailable |
| D3 — thin governance package | Deploy and reconcile explicit tags | Pinned package; apply/reconcile macros and evaluator invocation; environment registry, restricted roles | SET/NOOP/REVIEW cases, inherited and automatic assignments preserved, invalid values rejected, rebuild and metadata-only update tested |
| D4 — secure publication capstone | Demonstrate end-to-end lifecycle | Restricted build, native classification, effective policy checks, approved promotion and drift feedback | Positive/negative role and affiliation matrix, missing evidence blocks publication, failed deployment remains restricted, previous approved version preserved |

Prerequisites: Sessions 11–18, ontology 31–32, agent security 34–35, state promotion 36–39, publication 23 and prototype 25; preferably finish 30. Reuse existing native evaluator and evidence contracts; no separate governance engine. Verify dbt adapter, Cortex availability, privileges, cost and feature status before live work. Never claim live success from fixture tests.

## Progress

| Session | Status |
|---|---|
| D1 | Not started |
| D2 | Not started |
| D3 | Not started |
| D4 | Not started |

Deliverable: a demonstrable reference implementation for a dbt-based healthcare governance workflow, not production software. Document adoption tradeoffs and remaining gaps.

D1–D4 reuse ARCH-020–021 and the reviewed target-specific release plan; dbt is not the authority for steward-native fields unless explicitly designated. State artifacts must be sanitized, conflicts reviewed and fresh local evidence required. The all-track path is 47 hours.
