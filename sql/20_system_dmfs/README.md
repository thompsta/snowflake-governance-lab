# Session 20 — System Data Metric Functions

Use the Snowflake VS Code extension and review statements one section at a time.
Synthetic data only. Confirm isolated schema/role and grants. No production use.

1. `01_fixture.sql`: create and seed once; stop if existing fixture or consumer grants.
2. `02_discover_and_measure.sql`: discover library and inspect baseline directly.
3. `03_associations.sql`: inspect bindings, set valid schedule, add missing bindings, then suspend even on partial failure.
4. `04_native_inventory.sql`: inspect immediate and historical associations.
5. `05_direct_scorecard.sql`: capture baseline; one run ID per execution.
6. `06_remediate_fixture.sql`: known synthetic corrections; rerun 05 for a new run.
7. `07_reusable_evaluator_fixture.sql`: independent normalized PASS/FAIL/UNKNOWN fixture (not live evidence).
8. `08_cost_and_fallback.sql`: optional cost history and deterministic SQL fallback.

Core expected baseline: eight rows, two null PLAN_ID values, 25% null PLAN_ID,
one duplicated member group (three affected records, two excess records),
six distinct non-null member IDs, one blank status and one null status.
Expected post-remediation four direct controls PASS. Native association inventory
has four bindings, including ROW_COUNT but not status NULL_COUNT (direct only).
Scheduled measurement and expectations are Session 22. The fixture is intended
to remain suspended after this lesson. No actual counts or final schedule were
supplied by learner, so verify on resume. See [learning notes](../../docs/learning_notes/day_20_system_dmfs.md).
