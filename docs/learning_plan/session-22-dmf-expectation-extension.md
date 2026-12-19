# Session 22 — expectation coverage and DCM macro handoff

This extends the existing assessment/closeout without changing the 60-minute core or marking it complete. Use current Session 22 monitoring fixture, synthetic only, and guard cost by suspending the schedule before leaving. Record learner-observed Information Schema output and corrected aliases; do not infer Account Usage has same columns. Study native expectation coverage and on-demand evaluation; use [SQL exercise](../../sql/22_dmf_scheduling_monitoring/10_expectation_coverage.sql) after inspecting actual bindings. If access/availability/latency blocks evidence, record UNKNOWN; no synthetic PASS.

- Distinguish generic metric, requirement, approved predicate, configured expectation, runtime value, freshness and active monitoring.
- DQ-007 proposed: for required monitored associations, verify at least one approved expectation is present; presence alone is not semantic compliance. Approved observational exceptions are scoped and expiring.
- Native on-demand expectation function may return a current evaluation even when suspended if allowed; verify behavior in actual account, record role and scope. Missing expectation not detected via result-only function.
- Compare recommended defaults, delegated overrides, mandatory fixed controls and authorized exceptions using [macro reference](../architecture/dcm-governance-macros.md) and [cheat sheet](../reference/dcm-governance-macros-cheat-sheet.md). DCM TEST ALL omits DMFs without expectations; native PLAN does not enforce the standard.
- Session 37 consumes starter and fixtures, runs macro/PLAN positive and negative tests, checks raw bypass and unapproved weakening, deploys only valid approved bindings and independently reconciles native state. No full DCM deployment required in 22.

Keep the existing three-question assessment. At Session 22 PR closeout include coverage, native on-demand results/limitations, actual schema drift and corrected Session 21 inventory query, macro principles and future Session 37 validation handoff. No live evidence or assessment completion claimed by this curriculum PR.
