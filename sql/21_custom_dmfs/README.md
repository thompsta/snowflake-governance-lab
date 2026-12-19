# Session 21 — Custom DMFs

Run in the isolated synthetic lab. Review role/warehouse/schema existence and grants first. Do not execute blindly on existing assets; creation and association are intentionally one-time steps. Use direct measurements when scheduled monitoring is unavailable.

| Script | Purpose | Expected synthetic result |
|---|---|---|
| 01_fixture | Restricted synthetic inputs | 8 member rows, 2 affiliation rows |
| 02_custom_library | Versioned count DMFs | two definitions |
| 03_direct_measurement | Direct calls, positive/negative subsets | invalid periods 3; invalid plan effective dates 4 |
| 04_associations_and_inventory | Schedule, bind, suspend, inspect | two exact associations; no continued lab schedule |
| 05_independent_validation | Row diagnostics and native FK comparison | periods 3/4/5; temporal 5/6/7/8; FK 6; null key 8 |
| 06_direct_scorecard | Normalize core results | both fail against zero |
| 07_optional_native_fk | Optional native FK DMF | expected 1 non-null orphan, not a live observed result |
| 08_reusable_compliance_evaluator | Normalized fixture adapter and guards | expected PASS/FAIL/UNKNOWN matrix at script end |
| 09_semantic_alias_reconciliation | Reviewed aliases and ambiguous scope | A/B resolved; C/D unknown |

## RBAC and lifecycle template (review before use)

Central governance owns versioned definitions; platform security grants privileges; domain owner deploys bindings on its own asset. Use existing roles and database roles, not ACCOUNTADMIN for routine work.

```sql
-- Templates: substitute approved existing roles and grant through object owners.
-- GRANT USAGE ON DATABASE LAB_GOVERNANCE_DB TO ROLE <domain_role>;
-- GRANT USAGE ON SCHEMA LAB_GOVERNANCE_DB.DMFS TO ROLE <domain_role>;
-- GRANT USAGE ON DATA METRIC FUNCTION
--     LAB_GOVERNANCE_DB.DMFS.INVALID_ELIGIBILITY_PERIOD_COUNT_V1(
--          TABLE(VARCHAR, DATE, DATE)) TO ROLE <domain_role>;
-- GRANT CREATE DATA METRIC FUNCTION ON SCHEMA LAB_GOVERNANCE_DB.DMFS
--     TO ROLE <dmf_deployer_role>;
-- GRANT EXECUTE DATA METRIC FUNCTION ON ACCOUNT TO ROLE <asset_owner_role>;
-- Grant only scoped SELECT and parent USAGE for direct measurement/reference.
-- Association operations require authorized asset ownership; confirm
-- managed access, owner rights and secondary-table access.
```

Do not distribute ownership of the library to all consumers. Test allowed direct calls, denied creation/replacement, denied unauthorized source access, and permitted owner association. Check reference access as the effective execution role. Do not log row identifiers from real PHI.

For a breaking change create V2, grant scoped usage, validate direct results and reference semantics, set valid schedule, bind V2, compare, remove V1 using its original exact ordered binding, then retire V1 after all references are reconciled. Never replace a shared V1 in place. On lab completion suspend with empty schedule (not UNSET before ADD); inspect schedule status. Do not delete evidence or fixture data merely to make results pass.

See [learning notes](../../docs/learning_notes/day_21_custom_dmfs.md).
