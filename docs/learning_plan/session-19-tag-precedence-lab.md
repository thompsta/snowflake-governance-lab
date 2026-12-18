# Session 19 extension — Tag assignment precedence and propagation conflicts

Status: optional SQL-first deep dive; reference fixtures with selected learner-reported observations; implementation not independently executed. This extends Session 19 without changing the 39 core lessons or assessment cadence. Allow 35–45 minutes for metadata tests; optional masking and scheduled tests are separate. Read the [reference architecture](../architecture/tag-precedence-reference.md) and [cheat sheet](../reference/tagging-cheat-sheet.md). Use VS Code with synthetic data and no general consumer access.

## Why

During Session 19, the learner observed SYSTEM$CLASSIFY fail on EMAIL_ADDRESS with MANUALLY_APPLIED_VALUE_PRESENT for LAB19_DETECTION_STATUS. The corrected run-ID assignment SET LAB19_RUN_ID = (SELECT UUID_STRING()); also worked. These observations are learner-reported, not independently executed. Test what happens when classification, inheritance, manual assignment and propagation act on the same tag. Distinguish resolution of two upstream propagated values from competition with a directly assigned target tag.

## 19.10 — Preparation and known expectations (5 min)

- Run [09 setup](../../sql/19_custom_classifier_accuracy/09_tag_precedence_setup.sql) section by section. Existing LAB_CLASSIFICATION_BENCH_DB, fresh managed-access TAG_PRECEDENCE schema and dedicated central test tags. Stop at preflight if database/schema future grants or consumer access are present. ACCOUNTADMIN is for isolated trial only; production uses scoped roles.
- Propagation and precedence tags are descriptive, no masking policy. Separate optional masking demo is the only policy-bearing fixture. Never modify the existing MEMBER_PROFILE or prior policy-bearing tags.
- Do not run every file as an unbroken batch; expected errors and verified pre-states require separate statements. On rerun use fresh dedicated names or explicitly review and remove prior synthetic objects.
- Record run ID (SET LAB19_PRECEDENCE_RUN_ID = (SELECT UUID_STRING());), account/role, before/after query IDs, object/column, tag FQN, before/after value, APPLY_METHOD, timestamps and error reason. No raw values.

## 19.11 — Two upstream sources and ON_CONFLICT (10–15 min)

Run [10 propagation conflicts](../../sql/19_custom_classifier_accuracy/10_propagation_conflicts.sql) section by section. SOURCE_A and SOURCE_B directly use the same four table tags with different values CONFIDENTIAL vs INTERNAL. A view (dependency) and CTAS (data movement) combine the sources; another tag is assigned directly at EMAIL_ADDRESS on both sources for column propagation.

| Test | Rule / operation | Expected (verify live) |
|---|---|---|
| C1 | No ON_CONFLICT | CONFLICT |
| C2 | Fixed RESTRICTED | RESTRICTED, even though neither source has that value |
| C3 | Allowed list RESTRICTED, CONFIDENTIAL, INTERNAL | CONFIDENTIAL (highest ranked present) |
| C4 | Reversed allowed list INTERNAL, CONFIDENTIAL, RESTRICTED | INTERNAL (unsafe illustrative ordering) |
| C5 | Two equal source values after update | No value conflict; one agreed value in dependency view |
| C6 | Direct target override then source update | MANUAL retained; no propagation conflict |
| C7 | Source changes | Dependency view follows change; CTAS snapshot does not continuously update |
| C8 | Change fixed conflict setting; new CTAS | Old value not retroactively changed; new movement uses new rule |
| C9 | Explicit column-level source tags into shared target column | Highest ranked present value when propagated; verify lineage and APPLY_METHOD |
| C10 | Multi-value MERGE (optional 15) | Both source values on target, if supported |

Collect each phase before next mutation. If a tag has not arrived, inspect source assignment, target lineage, propagation scope, permissions and timing; record UNKNOWN when missing. Do not infer column propagation from inherited table tags. The reversed tag is deliberately not an enforcement tag.

## 19.12 — Classifier vs tag provenance (10–15 min)

Run [11 classification precedence](../../sql/19_custom_classifier_accuracy/11_classification_precedence.sql) in same synthetic schema. Execute each CALL separately; some may error. Profile is unassociated, auto_tag true for tests then false. Verify pre-state on EMAIL_ADDRESS using TAG_REFERENCES_ALL_COLUMNS; if missing/wrong provenance, stop that case and record UNKNOWN.

| Test | Before | Next operation | Expected or open question |
|---|---|---|---|
| P1 | REDACT / INHERITED | Classify EMAIL → EMAIL_MASK | Email classified; opaque attribute stays inherited |
| P2 | STEWARD_REVIEW / MANUAL | Classify EMAIL → EMAIL_MASK | Manual retained; tagging error |
| P3 | STEWARD_REVIEW / PROPAGATED | Classify EMAIL → EMAIL_MASK | Observed: classification overwrote propagated value (learner report); revalidate in target environments |
| P4 | EMAIL_MASK / CLASSIFIED | INSERT from source with STEWARD_REVIEW directly on source column | Observed: EMAIL_MASK / CLASSIFIED retained (learner result screenshot) |
| P5 | EMAIL_MASK / CLASSIFIED | Change same profile map to REDACT and reclassify | Observed: REDACT / CLASSIFIED (learner result screenshot), not inherited fallback |

For this synthetic data-movement fixture, learner observations support classified precedence in both operation orders. P3 was reported in chat; P4 and P5 display EMAIL_ADDRESS with EMAIL_MASK / CLASSIFIED and REDACT / CLASSIFIED respectively in the learner's result screenshot. Query IDs, source/target pre-state screenshots, complete ON_CONFLICT test results, dependency propagation, scheduled runs, policy-bearing tests and independent execution are not confirmed. Do not extrapolate to a universal priority order or apply ON_CONFLICT as universal precedence. P5 confirms explicit classified state migration on reclassification; changing the map alone does not establish the same outcome. A successful classification recommendation is not proof all tags applied. On failure inspect sibling columns and actual state; no promise of atomic tagging. Return profile auto_tag false in separate statement regardless of failure.

## 19.13 — Native telemetry and evidence (5 min)

Run [12 diagnostics](../../sql/19_custom_classifier_accuracy/12_precedence_telemetry.sql). Inspect active event tables on tag's database vs classified object's database and INFO/WARN severity. Account logging is not changed by this lab. Manual calls may not emit automatic events. Account Usage is delayed. Reconcile fresh TAG_REFERENCES with historical telemetry and expected inventory. No event does NOT prove success.

Suggested record: run ID, test ID, account + asset name/type + column, tag FQN, before value/APPLY_METHOD, intended operation, after value/APPLY_METHOD, observed error, query ID, evidence timestamp, result PASS/FAIL/UNKNOWN or OPEN test outcome, remediation. OPEN is not a production control PASS. Reuse shared results contract; only sanitized metadata.

## Optional deeper branches (separate core timing)

- [13 inherited masking demo](../../sql/19_custom_classifier_accuracy/13_inherited_masking_demo.sql): actual string/numeric policies, one schema-level restrictive tag, email semantic refinement, unmapped attribute and numeric default. Dedicated synthetic masked/raw roles, secondary roles disabled, positive/negative counts before/after; no general consumer grants. Revoke test SELECT and disable auto_tag after use. Other types need independent coverage. Required FAIL/UNKNOWN blocks publication.
- [14 scheduled conflict](../../sql/19_custom_classifier_accuracy/14_scheduled_conflict_optional.sql): two tables/two EMAIL columns; only one manual conflict. Associate isolated profile; DO NOT manually classify; inspect native background results later (initial delay and retry/telemetry latency expected). Compare clean table, conflict table, and sibling column. Disable association and auto_tag when finished or deferred; no result = UNKNOWN.
- [15 multi-value MERGE](../../sql/19_custom_classifier_accuracy/15_multivalue_merge_optional.sql): separate descriptive tag, both source values on downstream view; verify feature status and functions; converting a single-value tag is irreversible.

- [Classifier authority migration reference](../architecture/classifier-ownership-migration.md): proposed expand–migrate–contract approach for legacy manual tags under inherited protection, including policy-integrated restrictive steward override. Review only in Session 19; optional behavioral fixture and guarded promotion rehearsal are future work.

- [16 dedicated activation and steward override](../../sql/19_custom_classifier_accuracy/16_dedicated_activation_and_override_optional.sql): proposed isolated behavioral test, single activating tag with distinct semantic/override tags, fresh per-type tests at each guarded handoff/reclassification. See [reference](../architecture/multi-tag-masking.md). Not learner-executed; keep restricted and record actual results before adoption.
- [17 bulk evaluator](../../sql/19_custom_classifier_accuracy/17_bulk_gate_evaluator_fixture.sql): deterministic synthetic evidence fixture for known, violating, missing, stale, failed and duplicate outcomes. Not actual assurance.

## Closeout handoff

Use existing three-question Session 19 assessment; no added core checkpoint. Capture actual observations, query IDs, cleanup and deferred evidence at closeout. Carry rule ordering, provenance, cross-scope and target behavior into 23, 27, 36–38 and capstone. Native scorecards/Trust Center and thin SQL over custom orchestration. No scripted removal of real manual or propagated protection.

Cleanup: stop optional schedule and auto-tag, revoke dedicated test grants, drop only explicitly created disposable objects/schemas after evidence captured, then dedicated profiles/tags/policies in dependency order (detach policies only after protected test objects gone). Do not drop LAB_CLASSIFICATION_BENCH_DB, LAB_GOVERNANCE_DB, prior fixtures or shared tag/policy. Cleanup DDL not automatic.
