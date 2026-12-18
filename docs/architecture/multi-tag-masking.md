# Reference architecture — Dedicated activation and multi-tag masking

Status: proposed evaluation pattern extending ARCH-010–013 and ARCH-018–021. Not a production decision or live test result. The official documentation supports policy-context tag reads and tag-based policy attachment; the exact multiple-distinct-tag composition and behavior must be validated in each target. See [optional synthetic fixture 16](../../sql/19_custom_classifier_accuracy/16_dedicated_activation_and_override_optional.sql). It is separate from the completed Session 19 descriptive P3–P5 evidence.

## Decision

Separate **activation, context, authorization and stewardship**. Prefer evaluating a stable policy-bearing activation tag at the restricted schema/database boundary, with classifier and steward assignments to different scalar context tags. Keep one applicable masking policy per data type within the security boundary. Use native policy predicates and existing entitlement roles; no second policy on a context tag or custom policy engine. This extends the [dual-tag migration runbook](classifier-ownership-migration.md), which remains a valid pattern when the classifier-owned masking-profile tag itself activates protection. Adopt dedicated activation where its extra tag and intentionally broad coverage are justified and verified.

| Field | Writer | Purpose / policy attachment |
| --- | --- | --- |
| DATA_PROTECTION = ENFORCE | Platform/security | Stable activation; compatible masking policy per type, inherited restrictive baseline |
| SEMANTIC_TYPE | Native classification using approved map | Semantic mask choice, no attached policy |
| SENSITIVITY / DETECTED_* if justified | Native classification | Risk/detection candidates; no policy attachment; review ambiguity |
| MASKING_OVERRIDE = FORCE_REDACT | Scoped approved steward workflow | Restrictive exception only, no policy attachment |
| REGULATORY_SCOPE (optional) | Designated security/steward authority per field | Approved obligation; not proof of compliance; no policy attachment |
| Raw entitlement, purpose, agent context and row isolation | Security/IAM/platform | Independent approved authorization logic |

Do not assign two writers to a context field and scope. A scope-level inherited default is platform-owned baseline, not a second writer of the column's classified value. Use minimum necessary tags; native system categories and native classification results may already satisfy discovery needs. Never attach a second applicable mask merely because a context tag is present. Tag-based mask precedence is separate from tag-value precedence.

```mermaid
flowchart TD
  A[Restricted managed access schema] --> B[Inherited DATA_PROTECTION]
  B --> C[Single compatible masking policy per type]
  D[Native classifier and approved semantic map] --> E[SEMANTIC_TYPE context]
  S[Steward approved exception] --> O[MASKING_OVERRIDE context]
  E --> C
  O --> C
  R[Independent role and approved context checks] --> C
  C --> V[Effective protection and target tests]
  V --> G{All required controls fresh PASS?}
  G -->|No or unknown| A
  G -->|Yes| P[Authorized publication]
```

## Policy behavior

Snowflake supports SYSTEM$GET_TAG_ON_CURRENT_COLUMN in masking and projection policy conditions and supports setting a masking policy on a tag. A context tag does not need a policy attachment to supply the tag value. Use fully qualified scalar tag names, created and accessible before the policy. For multi-valued tags use SYSTEM$TAG_VALUE_CONTAINS_ON_CURRENT_COLUMN for explicit membership; scalar getter may error when multiple values are assigned. Both are policy-context functions, not ordinary SELECT or general UDF calls. Missing scalar tag assignment yields NULL; absence of an activating tag or compatible policy means the CASE body may not execute at all. Check actual policy references, data types and behavior; do not assume masking fallback protects an uncovered column or a direct policy that takes precedence.

Illustrative single VARCHAR policy condition (fixture uses dedicated synthetic names and role):

```sql
CASE
    WHEN VAL IS NULL THEN NULL
    WHEN IS_ROLE_IN_SESSION('APPROVED_RAW_ENTITLEMENT') THEN VAL
    WHEN SYSTEM$GET_TAG_ON_CURRENT_COLUMN(
        'LAB_GOVERNANCE_DB.TAGS.MASKING_OVERRIDE') IS NOT NULL
        THEN '***REDACTED***'
    WHEN SYSTEM$GET_TAG_ON_CURRENT_COLUMN(
        'LAB_GOVERNANCE_DB.TAGS.SEMANTIC_TYPE') = 'EMAIL_MASK'
        THEN '***@***'
    ELSE '***REDACTED***'
END
```

Attach to DATA_PROTECTION using ALTER TAG SET MASKING POLICY and set the tag at approved schema scope. Create separate compatible type policies (e.g., NUMBER -> NULL for non-entitled persona), assess unexpected data types and new columns, ensure all required NULL/unknown/multi-value and policy conflict cases tested. The example is deliberately restrictive on unresolved contexts for non-entitled roles and permits raw-entitled users before checking override. An exception intended to deny even entitled users must use separate approved precedence/context tests; do not claim the example meets absolute restrictions. Preserve earlier independent affiliation RAPs and agent-aware rules; no authorization granted by classification.

## Validation plan (optional exercise 16)

The isolated synthetic fixture creates a distinct managed access schema, activation/semantic/override tags and type-compatible policies, with masked/raw test roles, no general access. Profile is unassociated; execute each step independently and on error stop, disable auto-tag and revoke synthetic test grants; no automatic unsetting in real data. All outcomes below expected, not observed.

| Stage | Activation | Semantic | Override | Non-entitled email |
| --- | --- | --- | --- | --- |
| A1 legacy | ENFORCE / INHERITED | REDACT / MANUAL | absent | full redact |
| A2 expand | unchanged | REDACT / MANUAL | FORCE_REDACT / MANUAL | full redact |
| A3 guarded UNSET | unchanged | absent | FORCE_REDACT / MANUAL | full redact |
| A4 classify | unchanged | EMAIL_MASK / CLASSIFIED | FORCE_REDACT / MANUAL | full redact |
| A5 map revision and classify | unchanged | REDACT / CLASSIFIED | FORCE_REDACT / MANUAL | full redact |
| A6 restore email map, classify | unchanged | EMAIL_MASK / CLASSIFIED | FORCE_REDACT / MANUAL | full redact |
| A7 approved exception removal | unchanged | EMAIL_MASK / CLASSIFIED | absent | semantic email mask |

At every stage inspect effective tag and policy refs, run masked and raw persona tests with secondary roles NONE, ensure opaque identifier and numeric fallback, compare counts to 1,000 synthetic rows. Independently verify entitlement and cross-plan isolation/context when integrating into actual product; fixture itself does not implement RAPs. Do not declare live PASS from a chart of expected transitions. If tag read/attachment compilation fails record unsupported behavior, keep restricted and use tested baseline strategy. Verify disappearance of semantic value alone never disables enforcement; no intentionally unprotected real object.

## Deployment, stewardship and scale

Use code-managed activation/tag definitions, type policies, compatible dependencies and reviewed profiles/maps in a central governance DB per environment. Scope activation and classifier association intentionally; classifiers map only their own context tags, not activation or manual overrides. Prefer native scheduling and scoped inventory, targeted iteration for collection gaps or approved legacy remediation. Capture only approved business intent (including scoped manual exception with reason, approval, review/expiry) and versioned mechanisms for promotion; recompute derived classification and effective inheritance locally. Do not replay every observed effective assignment as manual. Avoid broad APPLY privileges; platform/security own activation, and steward authority for exceptions must not inadvertently authorize raw data or alternate policy activation.

Discovery candidates for false positives: use native categories/results first or a descriptive DETECTED_* classifier-owned tag for required review filtering. Keep unresolved classification protected; a false-positive decision needs labeled testing and steward approval, not a raw-access bypass. Require separate controls for benchmark accuracy, mapping, coverage, provenance/override approval, activation, compatible policy refs, entitlement behavior and release integrity. Required FAIL/UNKNOWN blocks release. Metadata-only Cortex candidates may be reviewed in native UI or approved code path; no self-approval. Reuse results contract and existing proof of authority; no new approval registry.

For legacy policy-bearing semantic tags, do not attach two conflicting policies or bulk remove old attachments. Inspect impact (including consuming views); migrate restricted candidates with compatible policies, guarded expected-before deltas, compensation and destination tests. Choose one authority strategy and validate handoff per asset/type; changing policy body on shared tag affects all dependents. Do not assume policy activation survives cloning/moves or propagation. Use [state promotion](governance-state-promotion.md), [tag precedence](tag-precedence-reference.md) and [classifier authority migration](classifier-ownership-migration.md). Later Sessions 23–25, 27–30 and 36–38 reuse evidence; implementation status remains proposed until actual validation.

## Official references

- [Tag-based masking policies](https://docs.snowflake.com/en/user-guide/tag-based-masking-policies)
- [SYSTEM$GET_TAG_ON_CURRENT_COLUMN](https://docs.snowflake.com/en/sql-reference/functions/system_get_tag_on_current_column)
- [SYSTEM$TAG_VALUE_CONTAINS_ON_CURRENT_COLUMN](https://docs.snowflake.com/en/sql-reference/functions/system_tag_value_contains_on_current_column)
- [Classification tag map](https://docs.snowflake.com/en/user-guide/classify-auto)
- [Classification troubleshooting](https://docs.snowflake.com/en/user-guide/classify-troubleshooting)
