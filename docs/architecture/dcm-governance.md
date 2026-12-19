# Native DCM governance-as-code reference architecture

**Status:** preferred proposed deployment approach (ARCH-022–023), subject to feature/edition, privilege, safety and operational validation. Not employer-approved or deployed. Documentation baseline: 2026-12-19. DCM Projects reached GA on 2026-08-07; some entities, attachments, commands and automation remain preview. Confirm current support before each live exercise. DCM is a deployment mechanism, not a compliance engine or universal catalog.

## Decision and scope

Prefer versioned Snowflake DCM Projects (SQL DEFINE, GRANT and ATTACH with Jinja templates) for supported code-owned resources. Use native SQL and class methods for unsupported properties or features; retain dbt model lifecycles and steward-native business state. One authoritative writer per property/association and target scope. Git stores approved code-owned intent, not all discovered/effective metadata. No Terraform, custom desired-state language, duplicate ontology or blanket export/import. Use DCM's native change planning instead of rebuilding reconciliation for supported changes; retain the existing guarded baseline/desired/fresh actual checks for approval, provenance, supplemental operations and security.

| Resource | Preferred management | Readiness / boundary |
|---|---|---|
| Databases, schemas, warehouses, roles, database roles, grants, future grants | Platform DCM project | Supported, verify exact properties and privilege semantics; inherited grants/container MANAGE GRANTS preview |
| Governance tag definitions | Governance DCM | Supported DEFINE TAG; CREATE OR ALTER limitations apply, including unsupported mask binding; verify propagation, ON_CONFLICT, and omitted-property behavior independently |
| Direct approved tag assignments | Designated DCM attachment owner or reviewed native SQL | ATTACH TAG preview; only supported target types; never declare classifier-owned pairs or steward-owned overrides |
| Masking / row access policy definitions | Governance DCM pilot, reviewed SQL fallback | DEFINE policies preview; signatures and replace behavior must be validated |
| Direct masking / row access attachments | Designated DCM attachment owner or SQL | Preview; masking attachment can force-replace external attachment; deleting declaration detaches, not restore prior policy |
| Tag-to-masking / tag-to-row-policy associations | Supplemental native ALTER TAG | Not documented DCM attachment types; do not substitute ATTACH TAG or direct policy attachments for these relationships |
| Custom DMF definitions | Shared governance DCM | DEFINE DATA METRIC FUNCTION; versioned interfaces |
| System/custom DMF associations and expectations | DCM for code-owned bindings or owner-approved dbt/native SQL | Supported on tables/views/dynamic tables, including external targets with EXECUTE AS ROLE and appropriate privileges; valid schedule first; schema-level attachment unsupported; verify multi-table arguments and reference privileges before use |
| dbt models, schema changes, model-owned descriptions/tests | Domain dbt | No DCM DEFINE on same managed relation/properties; design rebind/validation after recreation |
| Classification profiles/custom classifiers and profile associations | Supplemental native SQL and class methods | Not listed DCM entities; DEFINE DATABASE/SCHEMA does not document profile assignment; verify Enterprise Edition, supported methods, scheduling and target bindings |
| Contacts, business ontology, endorsement | Native steward workflows or authorized supplemental native SQL | Not documented DCM definition/attachment types; validate API/edition before proposing automation |
| Tasks, stored procedures, views, semantic views | DCM for designated code-owned supported objects | Verify runtime, object/property support and state; not all variants supported |
| Classification outputs, inherited/propagated tags, fresh evidence | Snowflake runtime | Observe/recompute, never deploy or copy as manual facts |

Preview is not production approval. Distinguish DCM availability from underlying Enterprise features. Verify the supported entities list, SQL variant syntax, release notes, exact property/attachment support, role visibility and changeset completeness. Preview plan output may omit effects; no automatic approval of opaque changes. Unavailable feature: keep validated SQL baseline, label native DCM live evidence UNKNOWN.

## Project and ownership topology

Use separate DCM project objects per environment and bounded ownership domain, with least-privileged deployers. A project may reference objects outside its own database. Coordinate inter-project dependencies: platform foundation first, shared definitions next, domain builds and attachments when dependencies exist. Avoid monolithic projects or broad ACCOUNTADMIN deployment; account security controls may require distinct approvers. Adopt existing objects via a zero-change plan, confirming owner role hierarchy and current grants; migration tools are experimental, review generated GET_DDL rather than assuming completeness. Do not place dbt models, classified column values or unapproved steward state under another writer. Prefer native DCM version artifacts over parallel state stores; Git commit, project/target IDs, changeset and release approvals are sufficient references where retention/access meet requirements.

```text
dcm/
  platform-foundation/manifest.yml + definitions/
  enterprise-governance/manifest.yml + definitions/
  domain-governance/{member,claims,provider}/
sql/
  classification/       # supported class methods, reviewed profile associations
  policy_bindings/      # native tag-to-policy, unsupported DCM relationships
  contacts/             # approved native contact operations where code-owned
compliance/             # deterministic applicability / native evidence
```

Illustrative architecture, not a required repository migration now. Current completed SQL exercises remain intact; Session 37 implements the minimal isolated DCM project. Never use raw PHI/secrets in templates, rendered SQL, plans, logs or artifacts.

## Illustrative declarations and fallback

A DCM definition file contains supported DEFINE, GRANT and ATTACH statements, not arbitrary ALTER or CALL statements. Templates below assume existing approved containers and roles; do not deploy against current lab resources blindly.

```sql
DEFINE TAG LAB_GOVERNANCE_DB.TAGS.DCM_DEMO_SENSITIVITY
    ALLOWED_VALUES 'PUBLIC', 'INTERNAL', 'PII', 'PHI'
    COMMENT = 'Synthetic DCM demo taxonomy';

DEFINE DATA METRIC FUNCTION LAB_GOVERNANCE_DB.DMFS.DCM_BAD_PERIOD_V1(
    ELIGIBILITY TABLE (START_DATE DATE, END_DATE DATE)
)
RETURNS NUMBER
AS $$
    SELECT COUNT(*) FROM ELIGIBILITY
    WHERE START_DATE IS NULL OR END_DATE < START_DATE
$$;
```

For an external dbt-owned relation, reviewed DCM binding uses ATTACH DATA METRIC FUNCTION ... TO TABLE ... ON (...) EXPECTATION ... and, where needed, EXECUTE AS ROLE. Set and verify approved cadence through the designated schedule owner before attachment; do not duplicate an existing dbt/native binding. Exact multi-table syntax and behavior are lab validation tasks, not assumed. For changing execution role, documented detach/re-attach may cause a coverage gap; keep candidate restricted and verify fresh monitoring afterwards. Session 20 schedule prerequisite and cost controls apply.

```sql
-- Supplemental SQL (NOT a DCM definition file), isolated synthetic fixture:
CREATE SNOWFLAKE.DATA_PRIVACY.CLASSIFICATION_PROFILE
    IF NOT EXISTS LAB_GOVERNANCE_DB.CLASSIFICATION.DCM_DEMO_PROFILE (
        {'minimum_object_age_for_classification_days': 0,
         'maximum_classification_validity_days': 30, 'auto_tag': TRUE}
    );

CALL LAB_GOVERNANCE_DB.CLASSIFICATION.DCM_DEMO_PROFILE!DESCRIBE();
-- Compare observed settings; only apply approved exact changes, e.g.:
CALL LAB_GOVERNANCE_DB.CLASSIFICATION.DCM_DEMO_PROFILE!
    SET_MAXIMUM_CLASSIFICATION_VALIDITY_DAYS(30);
-- ALTER DATABASE <approved_synthetic_db> SET CLASSIFICATION_PROFILE =
--     'LAB_GOVERNANCE_DB.CLASSIFICATION.DCM_DEMO_PROFILE';
```

Do not CREATE OR REPLACE an attached profile: replacement removes its existing database/schema associations, disabling classification there. Inspect profile and custom classifier configuration, use reviewed in-place methods or expand–migrate–contract; verify all dependent scopes and reclassification before retiring a version. No blindly replayed effective tags or oversized grants. Verify DCM redeploy does not unset unsupported supplemental properties; if it does, isolate ownership or retain native SQL for the affected container/property.

## Safe plan and release

1. Pull request: declare intended definitions and approvals; identify affected roles, tags, grants, policies, DMFs, dependent assets, field authorities and exact target mapping.
2. Preflight: pin commit/templates, environment/project/account identity, deploying role, approved scope, feature/edition support and current target state. Inspect DCM PLAN and native actual state with relevant privileges. For supplemental changes produce thin explicit expected-before deltas. Do not attempt a custom universal plan parser.
3. Review native changeset with dependency, provenance and baseline/desired/actual reconciliation (ARCH-020–021). Reject unexpected drift, unapproved DROP/REVOKE/DETACH, privilege expansions, policy force replacement, weakened restrictive fallback, owner lockout, unexpected schedule/task resume, tag allowed-value removal or unsupported/opaque preview effects. Replan if inputs or target change; PLAN is not a lock.
4. Deploy approved changes with scoped credentials and environment approvals, coordinated per project. Run supplemental SQL only for its allowlisted scope, in dependency order, preserving unmanaged state. For candidate tables, build with dbt inside restricted publication scope and then reconcile declared governance associations.
5. Collect actual deployment receipt and target-native evidence. Inspect exact definitions/attachments/grants/provenance, verify configuration plus actual positive/negative access and required DMF value/freshness, and compare expected scope. Use SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING()); once for independent evaluation. Neither PLAN/DEPLOY success nor DCM TEST (preview, expectations required) is sufficient behavioral assurance.
6. Publish only when required destination controls PASS and authorized publication approval exists. On partial failure keep restricted; inspect actual applied state, replan, use reviewed compensating changes or expand–migrate–contract. Reverting Git is not transactional rollback or a guaranteed safe restore. Never blindly redeploy old definitions.

Removing a previously managed declaration can DROP an object, REVOKE a grant or DETACH an association. An ownership handoff is not omission: use documented preview unmanage functionality where it supports the actual entity/grant/attachment and verify retained state before removing the source definition and adopting with the next authority. If unsupported, do not attempt destructive removal; defer handoff or use a validated migration procedure. DCM tracks managed tag-target pairs; external assignments outside its tracking are not generally managed, but shared writers and force replacement still require explicit conflict checks. For policy attachment removal no restoration of prior external policy is implied.

## Learning and operating outcome

Session 36 inventories authority and DCM adoption candidates; 37 builds one minimal project with PLAN/DEPLOY and repeat NOOP plus supplemental SQL fallback; 38 tests safe lifecycle, dbt recreation and target protection; 39 plans separate environment projects and account-local verification, not replication as release. Session 23 gates required protection; 24 collects deployment evidence references alongside native measurements; 25 integrates existing compliance views; 27 rehearses migration; 30 demonstrates controlled release and stewardship. Preserve the 39-session order and core timing; deeper DCM CLI/ADO/GitHub integration optional. No additional custom evaluator or deployment engine mandated.

## Official references
- [DCM overview](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-overview) and [GA release](https://docs.snowflake.com/en/release-notes/2026/other/2026-08-07-dcm-projects-ga)
- [Supported entities](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-supported-entities), [files/templates](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-files), [preview features](https://docs.snowflake.com/en/release-notes/preview-features)
- [Create/deploy](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-use), [manage/unmanage](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-manage), [enterprise architecture](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-enterprise)
- [Inline DCM preview](https://docs.snowflake.com/en/sql-reference/sql/execute-dcm) (optional plan-only syntax exploration; not project deployment evidence)
- [CREATE TAG](https://docs.snowflake.com/en/sql-reference/sql/create-tag), [CREATE SCHEMA](https://docs.snowflake.com/en/sql-reference/sql/create-schema), [classification profile](https://docs.snowflake.com/en/sql-reference/classes/classification_profile), [auto-classification](https://docs.snowflake.com/en/user-guide/classify-auto)
- [Governance state promotion](governance-state-promotion.md), [dbt architecture](dbt-ai-governance.md), [native data quality](native-data-quality.md), [results contract](compliance-results-contract.md).

## Governance developer macro library

See [DCM governance macros](dcm-governance-macros.md), [cheat sheet](../reference/dcm-governance-macros-cheat-sheet.md), and [starter](../../examples/dcm_governance_macros/README.md). Use native Jinja macros as convenience: generic checked expectation, recommended defaults overridable only with delegated authority, fixed mandatory controls, and separate approved exceptions. One writer per property/binding; version policies and macro code independently. Require rendered policy validation for raw bypass and weaker expressions, and native post-deploy configuration and behavioral evidence. Invalid inputs must fail PLAN, not omit a managed attachment. DCM TEST ALL excludes associations without expectations, so coverage is independently reconciled. Session 37 validates in isolated scope; do not imply live validation or mandate a custom parser.
