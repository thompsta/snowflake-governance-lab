# Snowflake tagging — scope, provenance and conflict cheat sheet

Native-first quick reference. Distinguish tag definition (schema-level object), assignment target, assignment source, conflict resolution and effective enforcement. Consult linked docs at session time.

## Which mechanism?

| Method | APPLY_METHOD | Scope / examples | Lifecycle |
|---|---|---|---|
| Manual/direct | MANUAL | Supported objects: database/schema/table/view/column | Explicit CREATE/ALTER; overrides inherited; approval not implicit |
| Inheritance | INHERITED | Securable hierarchy: account → database → schema → table/view → column | Follows ancestors; not data lineage |
| Classification | CLASSIFIED | Eligible table/view columns | Native profile associated database/schema; targeted SYSTEM$CLASSIFY; review vs auto apply |
| Dependency propagation | PROPAGATED | Supported objects/columns, dependent views/dynamic tables etc. | ON_DEPENDENCY; source add/update/remove follows dependencies |
| Data movement propagation | PROPAGATED | Supported objects/columns through CTAS/DML | ON_DATA_MOVEMENT; not continuous after copy |
| Clone/LIKE | Inspect provenance | Same-account clone/LIKE supported objects | Copy rules distinct from PROPAGATE; verify assignments/references and target scope |
| Legacy/no evidence | NULL/NONE/unknown | Any | Investigate; not a known writer |

System tags and inherited tags do not propagate. Supported propagation includes columns, supported tables (dynamic/external/Iceberg/temp/transient) and views (secure/materialized); check restrictions. Dynamic table creation considered dependency and movement. Tags do not propagate from shared objects to local ones. Supported descriptive assignment scopes are broader than data classification and propagation; see [supported objects](https://docs.snowflake.com/en/user-guide/object-tagging/introduction).

## Assignment scopes

| Scope | Typical use | Watch for |
|---|---|---|
| Account | Broad descriptive intent if supported | Huge blast radius; no experimental policies |
| Database | Domain defaults, profile association | Scope inheritance/cross-database dependencies |
| Schema | Restricted default masking, scoped profile | New objects, future grants; schema profile overrides database |
| Table/view | Object-specific metadata/policy-bearing tag inherited by compatible columns; lineage source/target | Direct overrides, view evaluation, clone/move |
| Column | Semantic category/identifier mask/explicit source tag | Conflicting MANUAL vs CLASSIFIED; exact tag FQN, signature |
| Other securables | Cost/accountability descriptive tags | Not all support classification or propagation |

## Who wins? (Conflicting values of SAME single-valued tag)

| Existing target | Incoming | Outcome |
|---|---|---|
| INHERITED | MANUAL | Direct overrides |
| INHERITED | CLASSIFIED | Classification overrides |
| INHERITED | PROPAGATED | Propagated overrides |
| MANUAL | CLASSIFIED | Manual preserved; tagging error |
| MANUAL | PROPAGATED | Manual preserved; propagation skipped |
| PROPAGATED | Competing PROPAGATED sources | ON_CONFLICT if source values differ |
| PROPAGATED | CLASSIFIED | Session 19 P3 (learner report): classification overwrote STEWARD_REVIEW on CTAS-created propagated email column |
| CLASSIFIED | PROPAGATED | Session 19 P4 (learner screenshot): INSERT retained EMAIL_MASK / CLASSIFIED |
| CLASSIFIED | CLASSIFIED after new map | Session 19 P5 (learner screenshot): REDACT / CLASSIFIED after explicit reclassification; setter alone is not proof |
| Any | Different tag FQN | Independent tag value; separate policy collision possible |
| Direct masking policy | Tag-based mask | Direct precedence; verify behavior |
| Multiple tag-based masking policies | Same column/type | Can error; authoritative enforcement profile needed |

**Scope of evidence:** P3/P4 support classified precedence over data-movement propagation in the synthetic fixture. P5 confirms classifier-managed value migration with reclassification. These are learner-observed outcomes, not a universal Snowflake precedence guarantee or proof of masking. Dependency propagation, scheduled behavior and policy-bearing enforcement remain independently validated requirements.

## ON_CONFLICT — propagated sources A=CONFIDENTIAL, B=INTERNAL

| Mode | Expected | Use |
|---|---|---|
| Omitted | CONFLICT | Detect/review; restrictive fallback if policy-bearing |
| Fixed RESTRICTED | RESTRICTED | Conservative even if neither input |
| ALLOWED_VALUES_SEQUENCE (RESTRICTED, CONFIDENTIAL, INTERNAL) | CONFIDENTIAL | First available source value |
| ALLOWED_VALUES_SEQUENCE reversed | INTERNAL | Ordering is security-sensitive; unsafe illustrative |
| MERGE (MULTI_VALUE=TRUE) | Both | Descriptive lineage; not scalar policy |

ON_CONFLICT changes do not retroactively rewrite past propagated values. Order changes affect future conflicts; impact review. Multi-value conversion irreversible; scalar SYSTEM$GET_TAG helpers can error when multiple values present; use SYSTEM$TAG_VALUE_CONTAINS / policy-specific contains functions.

## SQL field guide

| Need | Native evidence |
|---|---|
| Definition/order/propagation | SHOW TAGS, SYSTEM$GET_TAG_ALLOWED_VALUES; inspect actual tag |
| Effective tag and source | Information Schema TAG_REFERENCES / TAG_REFERENCES_ALL_COLUMNS (APPLY_METHOD, LEVEL, tag FQN) |
| One scalar value | SYSTEM$GET_TAG(tag, object, domain) |
| Multi-value membership | SYSTEM$TAG_VALUE_CONTAINS |
| Account-level assigned history | SNOWFLAKE.ACCOUNT_USAGE.TAG_REFERENCES (latency; not complete inherited inventory) |
| Effective policies/collisions | POLICY_REFERENCES / POLICY_STATUS, dedicated role tests |
| Classifier/profile intent | LIST() / DESCRIBE(), supported SET methods |
| Classification evidence | SYSTEM$GET_CLASSIFICATION_RESULT; DATA_CLASSIFICATION_LATEST (delayed) |
| Classification failures | Trust Center; scope snow.automatic_sensitive_data_classification, event_type TAGGING_ERROR or CLASSIFICATION_ERROR |
| Propagation resolution | scope snow.automatic_tag_propagation, CONFLICT / PROPAGATION_SKIPPED_MANUAL_TAG, values/resolution type |
| Exclude scheduled classification | SNOWFLAKE.CORE.SKIP_SENSITIVE_DATA_CLASSIFICATION='TRUE' plus enabled profile exclusion (review/expiry) |
| Pause future propagation | SNOWFLAKE.TAGS.SKIP_TAG_PROPAGATION='' (does not remove existing values); reviewed resume |

## Multiple tags in one policy

| Need | Recommended mechanism |
| --- | --- |
| Activate mask | One stable inherited policy-bearing tag with compatible policy per type |
| Semantic mask choice | Separate classifier-owned scalar tag, read via SYSTEM$GET_TAG_ON_CURRENT_COLUMN |
| Approved restrictive exception | Separate steward tag, read in same policy; no policy attachment |
| Multi-value membership | SYSTEM$TAG_VALUE_CONTAINS_ON_CURRENT_COLUMN in policy context; not scalar getter |
| Migrate legacy manual value | [Guarded authority migration](../architecture/classifier-ownership-migration.md), verify fallback before UNSET and classify |

The [dedicated activation pattern](../architecture/multi-tag-masking.md) is proposed; test exact composition. An absent activation or incompatible signature cannot be protected by a CASE fallback. No per-tag/per-column classification skip switch documented; exclusion skips discovery for the selected column/scope.

## Safe release checklist

1. Restricted scope, no unexpected effective consumer grants.
2. Exact tag FQN, object type, target account, column identity, actual value/APPLY_METHOD and source evidence.
3. Authoritative enforcement path per column/type; compatible signature and secure fallback.
4. Version order/map, test synthetic conflicts and fresh target assignments/policies.
5. Preserve steward decisions and native-derived provenance; no blind UNSET or replay.
6. Required positive/negative authorization results PASS. Missing evidence or historical source PASS is not current target PASS.

Official references: [Tagging](https://docs.snowflake.com/en/user-guide/object-tagging/introduction), [inheritance](https://docs.snowflake.com/en/user-guide/object-tagging/inheritance), [propagation](https://docs.snowflake.com/en/user-guide/object-tagging/propagation), [multi-value](https://docs.snowflake.com/en/user-guide/object-tagging/multi-value-tags), [classify auto](https://docs.snowflake.com/en/user-guide/classify-auto), [troubleshooting](https://docs.snowflake.com/en/user-guide/classify-troubleshooting), [tag masking](https://docs.snowflake.com/en/user-guide/tag-based-masking-policies), [architecture](../architecture/tag-precedence-reference.md).
