# Reference architecture — Migrating legacy manual tags to classifier authority

Status: proposed design and operational runbook under ARCH-010–013 and ARCH-018–021. The Session 19 precedence fixture demonstrated selected metadata behavior, not this complete migration or dual-tag policy. SQL below is illustrative and not a batch to run against existing assets. Validate in an isolated synthetic fixture before production adoption.

## 1. Decision and context

**Protect by inheritance, refine by classification, preserve steward intent, publish by validation.**

As automated sensitive data classification is introduced, legacy manually assigned masking-profile tags may conflict with the classifier's tag map. Snowflake documents `MANUALLY_APPLIED_VALUE_PRESENT` and advises deciding whether to retain the manual assignment or unset it before classifying again. Neither changing the tag map nor changing propagation's ON_CONFLICT rule transfers assignment authority. Do not assume the classifier will overwrite a direct manual value, even if the intended value matches.

"Transfer ownership" in this document means transferring **authority over a particular tag assignment** from a manual workflow to native classification. It is not a GRANT OWNERSHIP operation on the tag, profile or data object. Governance continues to own taxonomy and mapping definitions; security owns policy semantics and entitlements; Snowflake applies the mapped tag; stewards own approved exceptions.

| Tag / mechanism | Authoritative writer | Responsibility |
| --- | --- | --- |
| Policy-bearing MASKING_PROFILE, schema default | Platform/security | Restrictive inherited baseline in restricted schemas, compatible policy per data type |
| MASKING_PROFILE, automatically mapped column refinement | Approved classification profile | Semantic profile selection; no authorization decision |
| MASKING_OVERRIDE, optional scalar non-policy-bearing tag | Authorized steward workflow | Approved restrictive exception, not included in classification map |
| Masking policy and raw-access roles | Security, reviewed Git releases | One applicable policy per column/type; evaluate both tags and independent entitlements |
| Approval and expiry | Existing native steward/change-management workflow | Accountable decision, reason, scope, review date/expiry; no duplicate approval catalog |
| Effective protection and evidence | Snowflake + deterministic SQL tests | Fresh target-account behavior, policy references, provenance and completeness |

Do not migrate every MANUAL tag. Business domain, ownership, contacts, deliberate legal restrictions and code-owned metadata can legitimately remain steward- or code-owned. Only migrate assignments mapped by a profile whose authority has actually been approved for that asset and field.

## 2. Determine the remediation

| Current assignment and reviewed intent | Decision |
| --- | --- |
| Legacy MANUAL EMAIL_MASK; classifier recommends EMAIL_MASK, protection and authority approved | Candidate for controlled authority migration |
| Legacy MANUAL differs from recommendation; reason unknown | REVIEW; no mutation |
| Manual tag intentionally requires stronger masking | Preserve protection; optionally migrate intent to separate restrictive override, then hand semantic tag to classifier |
| Manual value is required by a rule not covered by the classifier | Retain manual authority; redesign map/scope or use a discovery-only profile for that scope; no documented per-column/per-mapped-tag skip switch |
| Classifier finds no category, wrong category, or output is incomplete | REVIEW; retain approved protection; tune and validate classifier/map |
| Already CLASSIFIED with approved effective value | NOOP; verify behavior and current evidence |
| INHERITED or PROPAGATED, legacy NULL/NONE provenance, or conflicting/unknown authority | Reconcile actual provenance and scope; never flatten derived values to manual or blindly unset |

A semantic tag value is not evidence of comparable protection. Assess policy execution and authorization, not value names or propagation allowed-value ordering. A classification exclusion at column scope removes discovery for that column; it is not a per-tag override switch. See [tag precedence](tag-precedence-reference.md) and [tagging cheat sheet](../reference/tagging-cheat-sheet.md).

## 3. Expand–migrate–contract

```mermaid
flowchart TD
    A[Scoped inventory: current value and provenance] --> B[Discovery-only classification and impact review]
    B --> C{Approved classifier authority?}
    C -->|No or unknown| R[Preserve protection and steward review]
    C -->|Yes| D[Restrict access and verify inherited protective baseline]
    D --> E{Intentional stronger exception?}
    E -->|Yes| F[Install and verify restrictive steward override]
    E -->|No| G[Re-read expected before state]
    F --> G
    G --> H[Unset only approved legacy manual assignment]
    H --> I[Confirm inherited or otherwise approved effective protection]
    I --> J[Targeted native classification with approved map]
    J --> K[Validate classified provenance, full coverage and behavior]
    K --> L{Fresh required controls PASS?}
    L -->|No or unknown| R
    L -->|Yes| M[Controlled publication and retire manual writer]
```

### Expand: establish protection before removing anything

1. Inventory asset/column identity and type, actual direct and effective assignments with provenance, policy dependencies and compatible signatures, schema/profile associations, relevant grants/role paths, lineage and downstream access. Reconcile against expected inventory. Record current account, role, run ID, source queries and approved baseline.
2. Run a separately configured, unassociated discovery-only profile with equivalent custom classifiers, AI settings and other relevant criteria, but auto-tagging disabled. Compare its recommendations using the approved tag map to current intent and all affected columns, not only the conflict named in the error. A recommendation is not a tag assignment or proof of enforcement. Capture sanitized evidence and classifier/map revision.
3. Steward and security approve the exact expected-before assignment, desired classifier authority, effective protection, allowed scope and remediation/compensation. If the candidate differs materially from the legacy approved behavior, require explicit impact review; no automatic weakening.
4. Establish a restricted migration candidate or controlled maintenance window: no unintended consumer access through direct/future grants, shares, derived views or inherited role privileges. Confirm compatible policy attachments and restrictive inherited baseline on the actual target; validate separate type signatures and independent entitlement/row-access requirements. A clone or move is not automatically protected.
5. Where needed, deploy the optional override mechanism below and verify it produces the intended behavior **before** removing the legacy assignment. Keep profile schedules and competing writers coordinated during the maintenance window (do not casually change a shared schema/database profile for a single column).

### Migrate: perform a guarded handoff

1. Re-read actual state immediately before mutation. If value, provenance, object identity, policy dependencies, approval or target account differs from reviewed plan, stop.
2. Unset the *specific* approved column tag assignment, not the schema default, policy attachment or whole tag definition. Confirm fallback value/provenance and effective protection while access remains restricted.
3. Targeted reclassification using the approved auto-tagging profile should apply the mapped value in native classified provenance. Inspect all applicable assignments and tagging/classification errors; a successful call alone is insufficient. Do not assume table-wide atomicity or that unaffected sibling columns were tagged.
4. Independently test policy references and positive/negative behavior in the actual target, with appropriate secondary roles, raw/consumer personas, affiliation/row isolation and agent context where required. Validate fallback for unmapped/unknown columns and non-string data types. Do not interpret empty error queries or delayed Account Usage as PASS.

### Contract: retire competing authority

Publish only when all required controls are fresh PASS, restore only approved access, and recheck effective behavior after release. Remove the legacy manual write path for the classifier-owned field (including dbt/manual replay jobs); maintain separate steward exception authority. Resume intended scope-first native automation and monitor drift and tag errors. Keep approved migration receipts and rollback history under existing retention rules. No direct replay of CLASSIFIED, INHERITED or PROPAGATED values.

## 4. Example: legacy manually tagged email

Illustrative target `LAB_MEMBER_DB.RESTRICTED.MEMBER_PROFILE`, central single-value tag `LAB_GOVERNANCE_DB.TAGS.MASKING_PROFILE`, schema inherited value REDACT, approved EMAIL → EMAIL_MASK. Names are illustrative; resolve and assert actual environment, role and object identities. The example assumes the matching string masking policy is already attached and both profile instances are preconfigured and unassociated. Do not alter existing Session 19 fixtures or shared profiles merely to run this reference. See the [isolated inherited masking fixture](../../sql/19_custom_classifier_accuracy/13_inherited_masking_demo.sql) for the related baseline design.

Inspect effective assignment and provenance:

```sql
SELECT COLUMN_NAME, TAG_VALUE, APPLY_METHOD, LEVEL
FROM TABLE(LAB_MEMBER_DB.INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS(
    'LAB_MEMBER_DB.RESTRICTED.MEMBER_PROFILE', 'TABLE'
))
WHERE TAG_DATABASE = 'LAB_GOVERNANCE_DB'
  AND TAG_SCHEMA = 'TAGS'
  AND TAG_NAME = 'MASKING_PROFILE';
```

Run separately configured review profile (auto_tag is FALSE; same effective detection criteria as approved enforcement profile):

```sql
CALL SYSTEM$CLASSIFY(
    'LAB_MEMBER_DB.RESTRICTED.MEMBER_PROFILE',
    'LAB_GOVERNANCE_DB.CLASSIFICATION.MIGRATION_REVIEW_PROFILE'
);
```

Compare the recommendation to the map and review it against the inventory. The following is the ordinary **no-exception** path. Execute one step at a time only after approval, fresh expected-before check, containment and verified compatible baseline. If there is an intentional restrictive exception, complete section 5 first.

```sql
ALTER TABLE LAB_MEMBER_DB.RESTRICTED.MEMBER_PROFILE
    MODIFY COLUMN EMAIL_ADDRESS
    UNSET TAG LAB_GOVERNANCE_DB.TAGS.MASKING_PROFILE;
```

Repeat the tag query and inspect actual references:

```sql
SELECT *
FROM TABLE(LAB_MEMBER_DB.INFORMATION_SCHEMA.POLICY_REFERENCES(
    REF_ENTITY_NAME => 'LAB_MEMBER_DB.RESTRICTED.MEMBER_PROFILE',
    REF_ENTITY_DOMAIN => 'TABLE'
));
```

Verify inherited REDACT and restrictive masked-role behavior; only then continue. Enable tagging on the **isolated, unassociated** migration profile whose versioned tag map and detection criteria were approved:

```sql
CALL LAB_GOVERNANCE_DB.CLASSIFICATION.MIGRATION_APPLY_PROFILE!SET_AUTO_TAG(TRUE);

CALL SYSTEM$CLASSIFY(
    'LAB_MEMBER_DB.RESTRICTED.MEMBER_PROFILE',
    'LAB_GOVERNANCE_DB.CLASSIFICATION.MIGRATION_APPLY_PROFILE'
);
```

In a separate statement regardless of outcome, reset this isolated migration profile:

```sql
CALL LAB_GOVERNANCE_DB.CLASSIFICATION.MIGRATION_APPLY_PROFILE!SET_AUTO_TAG(FALSE);
```

Repeat the evidence checks. Expected transitions (not observed results):

| Checkpoint | MASKING_PROFILE effective value | APPLY_METHOD | Required protection for non-entitled role |
| --- | --- | --- | --- |
| Legacy | EMAIL_MASK | MANUAL | Approved email masking |
| After guarded UNSET | REDACT | INHERITED | Restrictive full redaction |
| After native classify | EMAIL_MASK | CLASSIFIED | Approved email masking |
| Classification fails or is incomplete | Inspect actual state; do not assume | Inspect | Restricted; verify baseline and compensate if needed |

Use a known synthetic fixture to test masked values/counts without exporting raw data. An entitled test persona must see expected authorized values, and a non-entitled persona must not see raw values. Record actual versus expected, including test role context; do not treat tag provenance as a behavioral test.

## 5. Preserve intentional overrides without competing writers

For a deliberate exception, separate automated semantic classification from manual enforcement intent using **one policy-bearing tag plus an optional scalar steward tag**. Do not attach another masking policy to the override tag. Neither tag authorizes raw access.

Example: a prior manual REDACT is an approved requirement; classification recognizes EMAIL. Preserve the stronger behavior while allowing automatic semantic refinement.

```sql
-- Illustrative new definition. Create once in the governed environment.
CREATE TAG LAB_GOVERNANCE_DB.TAGS.MASKING_OVERRIDE
    ALLOWED_VALUES 'FORCE_REDACT';
```

Expand existing compatible masking policy logic through a reviewed migration (use SET BODY on a stable policy where supported, review all dependent assets before changing a shared policy, and test in isolation first). Illustrative VARCHAR policy expression, using the actual policy argument VAL and a hypothetical approved raw-access entitlement role:

```sql
CASE
    WHEN VAL IS NULL THEN NULL
    WHEN IS_ROLE_IN_SESSION('APPROVED_RAW_ENTITLEMENT') THEN VAL
    WHEN SYSTEM$GET_TAG_ON_CURRENT_COLUMN(
        'LAB_GOVERNANCE_DB.TAGS.MASKING_OVERRIDE'
    ) IS NOT NULL THEN '***REDACTED***'
    WHEN SYSTEM$GET_TAG_ON_CURRENT_COLUMN(
        'LAB_GOVERNANCE_DB.TAGS.MASKING_PROFILE'
    ) = 'EMAIL_MASK' THEN '***@***'
    ELSE '***REDACTED***'
END
```

Here any non-null override value restricts non-entitled access; unknown profile values use the restrictive branch. Raw entitlement logic deliberately remains independent and precedes the override: this is **not** an absolute all-persona redaction rule. If an exception must restrict even raw-entitled users, adopt separately approved policy semantics and test that case. This example only covers VARCHAR and simplified entitlement checks; retain approved contextual, data-type, row-access and agent restrictions. An absent policy attachment is not protected by the CASE fallback. Keep both tags single-value and verify function/privilege compatibility. Snowflake documents SYSTEM$GET_TAG_ON_CURRENT_COLUMN for masking/projection policy logic, not standalone SELECT.

Before unsetting the legacy manual MASKING_PROFILE=REDACT, apply the approved override:

```sql
ALTER TABLE LAB_MEMBER_DB.RESTRICTED.MEMBER_PROFILE
    MODIFY COLUMN EMAIL_ADDRESS SET TAG
    LAB_GOVERNANCE_DB.TAGS.MASKING_OVERRIDE = 'FORCE_REDACT';
```

Verify attachment, provenance and restrictive behavior, then perform the guarded handoff in section 4.

| Checkpoint | MASKING_PROFILE | MASKING_OVERRIDE | Non-entitled output |
| --- | --- | --- | --- |
| Legacy | REDACT / MANUAL | Absent | Full redact |
| Expand (override installed and tested) | REDACT / MANUAL | FORCE_REDACT / MANUAL | Full redact |
| Migrate (legacy assignment removed) | REDACT / INHERITED | FORCE_REDACT / MANUAL | Full redact |
| Classifier reapplied | EMAIL_MASK / CLASSIFIED | FORCE_REDACT / MANUAL | Full redact |
| Later reclassification/map update | Approved classified value | FORCE_REDACT / MANUAL | Full redact |
| Exception withdrawn after explicit approval | Approved classified value | Absent | Approved semantic mask or restrictive default |

These are design expectations, not live test results. Retest both positive and negative behavior for each stage. Restrict APPLY privileges and override placement scope; never put this tag in the classification map or automatic propagation. Track the approval/expiry in an existing steward workflow, since a tag alone does not provide an expiry mechanism. Expiry triggers review rather than automatic removal that could weaken protection. Do not grant stewards unrestricted tag mutation or raw access.

### Alternative: stable dedicated activation tag

If the policy-bearing masking profile itself is being refactored, consider the [dedicated activation and multi-tag masking architecture](multi-tag-masking.md). Keep platform-owned inherited activation stable and hand only the scalar semantic context to classification; steward override remains independent. This is an alternative to the two-tag example above, not a direction to attach a second competing policy. Fixture 16 rehearses guarded manual-to-classified migration on a fresh synthetic target and tests fallback, reclassification and approved override removal; live results remain UNKNOWN. Existing production assets require separate impact review and containment before changing activation strategy.

## 6. Enterprise-scale migration and CI/CD

Use scope-first inventory and bulk set-based evaluation to group legacy assignments by account, domain, schema, tag, provenance and intended protection. Account Usage supports historical inventory at its documented latency; immediate supported Information Schema functions verify approved targeted objects. Use bounded collectors for interfaces requiring per-object calls and record collection failures, duplicates and missing scope. Never infer eligibility from absent rows. Keep normal ongoing classifier associations at database/schema scope; targeted iteration is for reviewed exceptions/migrations only.

Suggested plan states: NOOP, ELIGIBLE, REVIEW, BLOCKED, and UNKNOWN. ELIGIBLE is not authorization to execute. Separate approval, target guards, apply receipts and effective security results. The reviewed manifest references the actual asset identifier/type, expected old value and MANUAL provenance, expected fallback, desired classifier/profile/map revision, override intent/approval if any, expected policy signature, target binding, evidence timestamps and compensation intent. Only allowlist approved operations and safely quote identifiers. Recheck expected-before immediately prior to UNSET; if the assignment has already converged to the approved classified state, skip the write and validate.

Deploy reusable definitions via Git SQL per account/environment, in dependency order (tags/allowed values, policy dependencies and body, attachments/baselines, profiles/maps, associations). Use supported setters/ALTER for stable instances. Promote approved semantic/override intent and approved legacy handoff plan, not snapshots of every effective classification assignment. Local stewards remain responsible for approved exceptions; do not overwrite divergent target decisions without review. See [state promotion](governance-state-promotion.md).

Apply in small restricted cohorts, with a canary and fresh independent evidence. Inventory and classify/reconcile at native scope, apply only reviewed targeted deltas, stop on unexpected errors or protection failure. DDL may commit independently. On failure: keep access restricted, suspend affected conflicting writers safely if necessary, inspect actual state, preserve or reinstate the approved restrictive protection using reviewed compensating SQL. Recreating a manual assignment as compensation can reintroduce the conflict; record it as temporary and reopen review. Never detach a policy or remove a baseline to make a classification error disappear.

| Control | Required evidence before release |
| --- | --- |
| Authority and approval | Approved candidate/exception and expected-before verified |
| Baseline and dependency integrity | Present effective tag and compatible policy for every required type; no unresolved collisions |
| Native provenance | Expected classified value, approved manual override if applicable, no unresolved conflicts |
| Coverage | All expected assets/columns reconciled, including unmapped and newly added columns |
| Effective security | Fresh independent authorized/unauthorized, row/plan, context and fallback tests as applicable |
| Operational handoff | Valid target account/role/scope, old writer retired, native automation monitored, compensation plan recorded |

Any required security FAIL or UNKNOWN blocks publication. Use the existing [compliance results contract](compliance-results-contract.md); no custom classifier orchestration/approval engine is implied.

## 7. Curriculum handoff

Session 19 introduces precedence, inherited masking and conflict remediation; this runbook is an architecture extension, not completed execution. Sessions 36–37 capture authority and rehearse a guarded migration with a synthetic fixture; 38 retests candidate-specific protection; 23–25 consume current target evidence; 27 and 30 revisit release lifecycle and capstone. Optional dual-tag lab: test baseline, approved manual REDACT, override expansion, guarded UNSET, CLASSIFIED outcome, reclassification and approved override removal, including a failure path. Capture positive/negative persona tests and native provenance at each transition. No additional mandatory checkpoint or change to core session timing.

## Official references

- [Classification troubleshooting: manual assignments and tagging errors](https://docs.snowflake.com/en/user-guide/classify-troubleshooting)
- [Automatic classification and tag maps](https://docs.snowflake.com/en/user-guide/classify-auto)
- [SYSTEM$CLASSIFY](https://docs.snowflake.com/en/sql-reference/stored-procedures/system_classify)
- [SET_AUTO_TAG](https://docs.snowflake.com/en/sql-reference/classes/classification_profile/methods/set_auto_tag)
- [TAG_REFERENCES_ALL_COLUMNS](https://docs.snowflake.com/en/sql-reference/functions/tag_references_all_columns)
- [Tag inheritance](https://docs.snowflake.com/en/user-guide/object-tagging/inheritance)
- [Tag-based masking policies](https://docs.snowflake.com/en/user-guide/tag-based-masking-policies)
- [SYSTEM$GET_TAG_ON_CURRENT_COLUMN](https://docs.snowflake.com/en/sql-reference/functions/system_get_tag_on_current_column)
- [ALTER TABLE column](https://docs.snowflake.com/en/sql-reference/sql/alter-table-column)
- [ALTER MASKING POLICY](https://docs.snowflake.com/en/sql-reference/sql/alter-masking-policy)

Sensitive data classification and masking require Enterprise Edition or higher. Verify supported features, privileges, policy context, dependencies, latency and cost in each target. The preceding learner observations on non-policy-bearing tags (P3–P5) do not establish dual-tag policy behavior or migration safety.
