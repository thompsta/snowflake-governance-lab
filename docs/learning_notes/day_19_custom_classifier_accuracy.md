# Session 19 — Custom classifiers, bulk enrichment and accuracy validation

**Learning and assessment complete: 95/100.** Reference implementation reconstructed from the session exercises, with the learner-confirmed run ID correction. The learner reported no remaining exceptions in final assessment; during the session the manual tagging error and run-ID limitation were observed, and P3–P5 were reported separately. No claim that committed SQL was independently executed, that all optional tests ran, or that a production asset is protected. Assessment completed December 18, 2026 (Pacific).

## Core objectives and execution order

10 min concepts / 25 min build / 10 min validation / 5 min assessment / 10 min closeout. The precedence, policy integration and scheduling deep dives were optional and separate from the 60-minute core. Use the VS Code Snowflake extension, one worksheet/session for temporary evidence and variables, isolated synthetic schemas, and account/role checks. No general consumer access; preflight future grants and effective access paths. Enterprise Edition or higher for classification/masking; verify native feature availability, privileges, Cortex region/model and credits. ACCOUNTADMIN appears only for synthetic trial setup, not enterprise automation.

| Step | SQL | Purpose |
| --- | --- | --- |
| 19.2 | [01](../../sql/19_custom_classifier_accuracy/01_restricted_benchmark_setup.sql) | Restricted benchmark, 1,000 synthetic rows and known labels |
| 19.3 | [02](../../sql/19_custom_classifier_accuracy/02_regex_baseline.sql), [03](../../sql/19_custom_classifier_accuracy/03_custom_classifier_versions.sql) | Regex coverage, V1/V2 custom classifiers and unassociated discovery-only profile |
| 19.4 | [04](../../sql/19_custom_classifier_accuracy/04_capture_classification_runs.sql) | Native SYSTEM$CLASSIFY results with run ID; no automatic tag mutation |
| 19.5 | [05](../../sql/19_custom_classifier_accuracy/05_accuracy_evaluator.sql) | Expected inventory, predictions, confusion matrix and coverage |
| 19.6 | [06](../../sql/19_custom_classifier_accuracy/06_manual_tag_conflict.sql) | Isolated descriptive tag conflict; inspect actual assignments |
| 19.7 | [07](../../sql/19_custom_classifier_accuracy/07_metadata_enrichment.sql) | Optional metadata-only AI descriptions; candidates for review |
| 19.8 | [08](../../sql/19_custom_classifier_accuracy/08_bulk_compliance_review.sql) | Native scoped inventory and candidate review |
| Optional | [09–15 precedence extension](../learning_plan/session-19-tag-precedence-lab.md) | Propagation rules, provenance, native telemetry, actual masking fixture, scheduled failure, multi-value tags |
| Optional future validation | [16 activation/override](../../sql/19_custom_classifier_accuracy/16_dedicated_activation_and_override_optional.sql), [17 bulk gate fixture](../../sql/19_custom_classifier_accuracy/17_bulk_gate_evaluator_fixture.sql) | Proposed multi-tag policy behavior, guarded manual authority migration, reusable deterministic gate semantics |

Run individually; expected errors and review gates require stopping. If original objects already exist, inspect settings and reuse when appropriate or use a fresh isolated name; do not blindly replace classifications, create duplicate regexes, or overwrite steward assignments.

## 1. Classification accuracy is not protection

A native profile supports built-in categories, custom classifiers and optional AI mode. A custom classifier adds an enterprise semantic category using value pattern, optional column-name regex, privacy category and threshold. Test patterns against labeled data before ADD_REGEX; adding regexes is additive, and SET_CUSTOM_CLASSIFIERS takes the LIST snapshot. Use separate classifier versions, complete intended profiles/maps using supported SET methods, and inspect DESCRIBE/LIST. CREATE OR REPLACE on an associated profile can remove associations; never use it as routine CI/CD. A profile setter configures the mechanism; actual classification requires a targeted call or native scheduled execution.

Ground truth: the target category LAB19_MEMBER_IDENTIFIER, not a universal definition of sensitivity. EMAIL_ADDRESS is a negative for this custom category and separately sensitive as EMAIL.

| Column | True member identifier? | Pattern share in generator | Lesson |
| --- | --- | ---: | --- |
| MEMBER_ID | Yes | 100% | True positive candidate |
| SUBSCRIBER_KEY | Yes | 100% | Alias support |
| BATCH_REFERENCE | No | 100% | Same format, different business meaning; decoy |
| LEGACY_MEMBER_ID | Yes | 70% | Mixed legacy format; recall gap at 0.8 |
| STATUS_CODE | No | 0% | Negative |
| EMAIL_ADDRESS | No (for target category) | 0% | Native category may apply |

V1 uses anchored ^MBR-[0-9]{8}$ with threshold 0.8. V2 adds ^(MEMBER_ID|SUBSCRIBER_KEY|LEGACY_MEMBER_ID)$ on column names. A name regex can reduce decoy detections, but overfitting known aliases can create new false negatives. Hold out new aliases/domains, mixed populations and numeric identifiers; test threshold/sample sensitivity, confidence, repeated runs and costs; compare AI modes only with equivalent frozen fixture/configuration and measured outputs. No probabilistic detection is proof of access authorization.

| Metric | Formula | Interpretation |
| --- | --- | --- |
| Precision | TP/(TP+FP) | Reliability of emitted target recommendations |
| Recall | TP/(TP+FN) | Coverage of known target-positive columns |
| Accuracy | (TP+TN)/(TP+FP+FN+TN) | All known classifications correct; can hide rare-positive gaps |
| Evidence coverage | Known outcomes / expected labels | Report UNKNOWN independently |

Hypothetical benchmark (based on regex and fixture, **not learner-reported scores**):

| Version | TP | FP | FN | TN | Precision | Recall | Accuracy |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| V1 | 2 | 1 | 1 | 2 | 66.7% | 66.7% | 66.7% |
| V2 | 2 | 0 | 1 | 3 | 100% | 66.7% | 83.3% |

Actual classifier results may differ; the documented output includes primary recommendation and alternate candidates and sampled coverage. The evaluator counts primary category recommendation emission, not alternate detections. A complete, valid successful benchmark call with no target recommendation is a negative prediction, not evidence that a field lacks sensitivity. Missing/duplicate/invalid capture, missing expected labels or scope disagreement are UNKNOWN; zero denominators are NULL. Re-run precision/recall after tuning; record before/after version, query ID, actual result and cost. Do not lower threshold globally just to improve recall (potential FP, policy changes and review workload).

## 2. SQL evidence capture

The learner's initial `SET LAB19_RUN_ID = UUID_STRING();` failed with "Unsupported feature 'assignment from non-constant source expression'". `SET LAB19_RUN_ID = (SELECT UUID_STRING());` worked. Use pipe operator to capture CALL return in a temporary run-scoped table, not an implicit last-query ID vulnerable to intervening extension statements. Inspect the native result shape and output label; use explicit query ID if necessary. JSON paths: classification_result → exact column name → recommendation → semantic_category. Keep raw classifier result temporary and sanitized; no sample values in durable findings. Native classification/cost evidence may lag. Reconcile expected scope, run/asset/version and collection errors; a successfully executed setter is not evidence that the mapping was applied.

## 3. Provenance and conflict experiments

The reported error on EMAIL_ADDRESS: `MANUALLY_APPLIED_VALUE_PRESENT` for LAB_GOVERNANCE_DB.TAGS.LAB19_DETECTION_STATUS. Native classification can report tagging error when a manual assignment is present. Snowflake advises deciding whether to retain the manual assignment or unset it before classifying again. A successful recommendation does not prove every sibling column was tagged. Do not assume atomic rollback or that an error necessarily aborts all scheduled tables. Scheduled fixture 14 tests clean and conflict tables/siblings; no learner results supplied for it. Native CLASSIFICATION_ERROR and TAGGING_ERROR events and DATA_CLASSIFICATION_LATEST aid reconciliation; event configuration/scope and Account Usage latency matter. Empty event results are not success; historical errors may no longer be active.

| Source interaction | Documented or expected operating rule |
| --- | --- |
| Inherited vs direct/classification/propagation | Effective assignment may refine inherited default; verify actual reference and behavior |
| Manual vs classification | Tagging conflict possible; keep or guarded removal before reclassification; no ON_CONFLICT workaround |
| Manual vs propagation | Direct target assignment retained; inspect skipped propagation events |
| Multiple propagated sources | ON_CONFLICT chooses fixed value, ordered allowed list, default CONFLICT, or multi-value MERGE where supported |
| Classified vs propagated | P3/P4 findings below; not universal precedence |
| Classified vs revised map | P5 observed after reclassification; setter alone not proof of convergence |

ON_CONFLICT is **not** a general precedence configuration. It resolves conflicting upstream propagation values. ALLOWED_VALUES_SEQUENCE picks highest listed present value, not an intrinsic sensitivity ranking. Fixed restrictive fallback is only safe when actual policies cover it; CONFLICT is not a policy by itself. Rule updates do not retroactively resolve every prior value. Dependency propagation tracks qualifying upstream changes; data movement (CTAS/INSERT) does not provide continuous dependency updates. Inherited and system tags are not propagated. Clones, views, moves, rebuilds require destination-specific evidence. Multi-value MERGE is not a scalar enforcement solution and conversion is irreversible; SYSTEM$GET_TAG_ON_CURRENT_COLUMN can error with multiple assigned values; membership function is appropriate for multi-value tags.

Observed during extended lesson (metadata-only descriptive fixture):
- P3: classification overwrote propagated STEWARD_REVIEW on EMAIL_ADDRESS (learner report).
- P4: after reverse INSERT scenario, learner screenshot shows EMAIL_ADDRESS / EMAIL_MASK / CLASSIFIED.
- P5: after SET_TAG_MAP and targeted classify, screenshot shows EMAIL_ADDRESS / REDACT / CLASSIFIED. This is reclassified state, **not** inherited fallback despite the same value.
- Learner stated P4 and P5 executed successfully and appreciated the inherited masking demo. Screenshot does not provide query IDs/full pre-state or all sibling/type-policy behaviors. No comprehensive ON_CONFLICT C1–C10, scheduled two-table or independent behavioral evidence provided.

Do not extrapolate P3/P4 to dependency propagation or policy-bearing tags. See [precedence reference](../architecture/tag-precedence-reference.md), [cheat sheet](../reference/tagging-cheat-sheet.md) and [optional lab](../learning_plan/session-19-tag-precedence-lab.md).

## 4. Risk-based enforcement, stewardship and one writer

Protect by inheritance, refine by classification, preserve steward intent, publish by validation. Schema/database inheritance can activate compatible masking for new columns, but only if effective tag and compatible policy exist. Default restricts non-entitled users; unknown category/value does not return raw. Entitlement roles, row/plan isolation, delegated agents and contextual requirements remain independently enforced. Multiple applicable tag-based masking policies on a column/type may collide; a directly applied policy may override tag-based policy. Validate actual policy references and behavior, not count of tags alone.

Separate raw detection from approved enforcement: learner proposed DETECTED_ for ambiguous/false-positive review. Prefer a descriptive classifier-owned detection tag (or native system categories/result) and targeted review queue; no policy attachment to descriptive candidate. Keep the restrictive baseline during review. Stewards approve meaning and overrides; security approves any weakening. Do not automatically classify false positives as harmless, or rely on inference to grant raw access.

Legacy manual tag predating automation: inventory exact value and provenance, compare discovery-only recommendation with approved map, restrict candidate and verify inherited fallback, approve exact handoff, re-read expected before state, unset only that manual column tag, confirm fallback/behavior, classify, inspect CLASSIFIED and independent security tests, retire old writer. DDL can commit independently; compensation preserves protection and records temporary manual state if required. If deliberate exception, install/test separate steward override before UNSET. No per-tag per-column exclusion switch assumed: exclusion suppresses discovery for the column, use sparingly with approval.

Two designs:
1. Policy-bearing MASKING_PROFILE classifier-owned at column level; platform-owned restrictive inherited default; separate non-policy-bearing steward MASKING_OVERRIDE. One policy per applicable data type reads both.
2. Proposed preferred-to-evaluate stable DATA_PROTECTION activation tag, platform-owned inherited ENFORCE, with separate classifier semantic/sensitivity context, optional steward override and regulatory obligations. No policy attachments on contextual tags. One compatible policy reads each via SYSTEM$GET_TAG_ON_CURRENT_COLUMN (or membership function for multi-value); independent raw-entitlement rules. Policy need not be attached to every referenced tag. Missing activation/compatible policy cannot be remedied by a CASE fallback. Test full composition in isolated fixture 16; not executed. Example FORCE_REDACT restricts non-entitled personas, while raw entitlement deliberately bypasses it; all-persona deny requires distinct approved precedence and tests.

Reference: [authority migration](../architecture/classifier-ownership-migration.md) and [multi-tag masking](../architecture/multi-tag-masking.md).

## 5. Enterprise onboarding of 400 tables

- Inventory expected objects/columns and security types in restricted managed-access schemas with no premature consumer future grants. Organize native profile associations at schema/database scope; preserve local overrides and profile ownership. Avoid per-table schedules or custom classifier platform; use bounded iteration only for required collection interfaces or reviewed targeted corrections.
- Sample labeled strata across partner/domain/format, tune regex/threshold and custom taxonomy, compare frozen versions including FN/FP, measure coverage/credit cost, promote approved profile/map with compatible policy signatures. Detect missing classifications via expected inventory and freshness, not absent event rows.
- Route detection candidates, unresolved categories, manual conflicts, propagated/default discrepancies to accountable stewards. Use approved native contacts and existing review references; business meaning remains steward-owned, not agent-certified. For repeated FP, record approved review evidence, adjust classifier tests, never grant raw based on candidate tag. Security-sensitive exceptions require security approval and review/expiry.
- Use metadata-only AI description candidates for missing comments (use_table_data FALSE), approved domain definitions first, steward reviews in native UI or reviewed SQL/code-owned path where permissions/authority dictate. Never infer nonsensitivity from absent policies or auto-certify generated descriptions. Cortex unavailable/unrun means UNKNOWN; no broad enablement required.
- CI/CD: centrally manage reusable definitions in each environment; deploy tag allowed values, UDF/entitlement dependencies, compatible policies and attachment, classifier snapshot, full profile/map and scope associations in dependency order. Reconcile target approved authority and fresh actual provenance before mutation. Git carries mechanisms and approved intent, not replay of native classifications or blanket grants. Use guarded three-way promotion/compensation (Sessions 36–39).
- Gate restricted-to-consumer publication: evaluate all applicable expected controls on actual target, native references, positive/negative masks per type, row and cross-plan isolation, agent context, future grants and current role paths; required FAIL/UNKNOWN blocks. Re-check after release. Classifier precision and coverage are separate quality metrics, not authorization. Use native telemetry/Information Schema/current collector and Account Usage for historical, thin deterministic SQL and shared run contract. No custom orchestration/catalog.

Reuse CLASS-001–008 and AUTO-001–015 from previous lessons. Distinguish discovery, mapping accuracy, tag provenance, approval, compatible policy, current actual behavior and readiness. Fixture 17 shows PASS/FAIL/UNKNOWN for complete fresh evidence, observed violation, stale, failed, missing and duplicate evidence. It is synthetic input, not actual policy assurance. Metrics: review backlog, conflict age, accuracy and coverage, unresolved/UNKNOWN, time to approval, native costs, blocked publication. Portfolio META-04 classification and its SEC-03/04 protection handoff; steward/metadata lead, security, platform, producers and authorized publisher have separate accountability. See [enterprise operating model](../architecture/enterprise-governance-operating-model.md).

## 6. Final assessment and closeout

1. B — 25/25. Perfect precision can coexist with low recall.
2. A, C, D, F, G, H, I — 35/35. Correct separation of authority, native scope, restrictive baseline, lifecycle and independent behavior.
3. Scenario — 35/40. Learner answer (verbatim as submitted, with Markdown escaping normalized):

> I would tune classifiers for the proprietary sensitive identifiers and false positives, for repeated false positives may map it to a tag thats "DETECTED_" and have a review process easily focused on those. For the conflicts, I would manually resolve and ensure that the manual tag use cases have their own "writer" tag. Meaning the classifier and steward use case do not conflict but may ultimately be used in the same masking policy, if it's a masking use case. For missing column descriptions I would generate them and have them reviewed by stewards. We would want business metadata authored by stewards in the native UI or if role permissions did not allow that have them author it via CICD approved configurations or SQL. We would manage our governance resources via SQL and use the appropriate CICD and environment promotion. Data being onboarded would ultimately need to demonstrate compliance before being published.

Strong answer: one authoritative writer, detection review, native stewardship, policy composition and environment-aware release. Five points deducted for not explicitly re-running labeled precision/recall benchmarks, describing native scope-level scheduling/targeted iteration for 400 tables, and specifying independently tested positive/negative behavior with required FAIL/UNKNOWN blocking publication. Exception report: none remaining reported. **Total 95/100.**

Evidence status: confirmed learner-reported UUID correction, manual classification error, P3 response and P4/P5 screenshot values. Actual comparative precision/recall, complete ON_CONFLICT outcomes, Cortex enrichment, scheduled classification and query IDs, full behavior, new dedicated-activation test and synthetic bulk fixture execution are unverified/UNKNOWN. No data publication, cleanup, CI or live Snowflake assurance is inferred. Cleanup only after capture; disable isolated apply/scheduled profiles and revoke dedicated test SELECT; do not remove policies protecting existing objects. Do not drop shared databases or objects. See per-fixture scripts.

ARCH-001–013, 014–017 where applicable, 018–021 apply. Reinforce separation of activation/context/writers, restrictive inherited defaults and scope-first lifecycle. 31 native ontology domains next; 36–38 guarded migration/state and publication; 23–25 gate/current evidence and MVP; 26–30 steward, CI/CD and affiliation capstone. Keep V12 core ordering/length and optional tracks.

## Official references

- [Custom classifier ADD_REGEX](https://docs.snowflake.com/en/sql-reference/classes/custom_classifier/methods/add_regex)
- [Classification profiles and tags](https://docs.snowflake.com/en/user-guide/classify-auto)
- [SET_CUSTOM_CLASSIFIERS](https://docs.snowflake.com/en/sql-reference/classes/classification_profile/methods/set_custom_classifiers)
- [SYSTEM$CLASSIFY](https://docs.snowflake.com/en/sql-reference/stored-procedures/system_classify)
- [Classification troubleshooting](https://docs.snowflake.com/en/user-guide/classify-troubleshooting)
- [AI_GENERATE_TABLE_DESC](https://docs.snowflake.com/en/sql-reference/stored-procedures/ai_generate_table_desc)
- [Propagation](https://docs.snowflake.com/en/user-guide/object-tagging/propagation)
- [Tag-based masking](https://docs.snowflake.com/en/user-guide/tag-based-masking-policies)
- [SYSTEM$GET_TAG_ON_CURRENT_COLUMN](https://docs.snowflake.com/en/sql-reference/functions/system_get_tag_on_current_column)
- [Multi-value tag membership](https://docs.snowflake.com/en/sql-reference/functions/system_tag_value_contains_on_current_column)
