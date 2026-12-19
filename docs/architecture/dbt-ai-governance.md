# Reference architecture: AI-assisted governance for dbt and Snowflake

Status: proposed educational reference architecture, not an employer-approved design. Use synthetic healthcare data only. Extends ARCH-001–021 and the existing compliance results contract.

## Architecture and decision rights

```mermaid
flowchart TD
  A[VS Code / dbt SQL and YAML] --> B[Cortex Code skills: propose changes]
  B --> C[Git diff and steward approval]
  C --> D[Deterministic CI: parse and validate intent]
  D --> E[Restricted Snowflake build]
  E --> F[Governance deployment and native classification]
  F --> G[Effective policy and behavioral tests]
  G -->|PASS| H[Controlled publication]
  G -->|FAIL or UNKNOWN| I[Remain restricted]
  H --> J[Native evidence and drift monitoring]
  J --> B
```

Governance owns standards, approved taxonomies, skills and control definitions; platform owns deployment identities and native policy infrastructure; domain engineering owns models; stewards approve semantic definitions and sensitive changes. Agents propose, never approve or enforce. dbt is an integration layer, not the security engine.

Evaluate [DGAC](https://github.com/maketools-company/datagovernance-as-code) as a reference for federated ownership, contracts, glossary and CI. Verify actual capabilities, license, maturity and compatibility before adoption. Avoid duplicate ODCS and dbt metadata: select one authority and generate overlapping fields. Do not require ODPS or other standards without a demonstrated need.

## State and native-first tooling

| State | Authority |
|---|---|
| Code-owned descriptions, model intent, contracts | Git/dbt or ODCS (one writer per field/scope) |
| Taxonomy, policies, classification profile definitions | Central versioned governance configuration |
| Code-owned explicit approved tag assignments | Git, deployed by authorized identity; steward-owned overrides follow native approval and reconciliation |
| Discovered classification, inheritance and propagation | Snowflake |
| Steward-owned descriptions, business ontology, contacts, endorsement | Native workflows; capture approved changes where supported, map logical references and review conflicts |
| Effective policies and evidence | Snowflake in each actual target account |

Use native dbt persist_docs, groups, contracts, tests and grants where appropriate. Verify adapter/version support for table_tag and column tagging before adding macros. dbt selection tags are not Snowflake tags. Use manifest diffs for metadata-only changes; do not assume state:modified catches every change. Compare environments by logical asset identity, resolving fully qualified names at deployment. Version rules rather than exporting all derived assignments. Steward edits in native UI need explicit field ownership and approval; do not overwrite them blindly. Reuse [governance state promotion](governance-state-promotion.md) and reconcile baseline/desired/fresh actual for authorized fields; do not export derived tags as manual assignments. Target bindings and local security evidence are required; replication is not an ordinary dbt deployment.

## Local AI workflow

Run Cortex Code CLI in the VS Code terminal at the dbt project root. Verify CLI version, authentication, skill discovery and plugin distribution against official docs. Local file access does not mean local inference. Use project skills (verify .cortex/skills support) and centrally versioned skills/plugins; pin reviewed versions. Optional dbt MCP adds lineage and model context only after authorization review.

Skills: metadata-enrichment, classification-review, glossary-alignment, governance-review, contract-authoring, affiliation-onboarding, publication-readiness. Inputs: SQL, YAML, manifest, upstream approved descriptions, glossary, taxonomy, contracts and sanitized classification evidence. Outputs: proposed YAML diff, rationale, provenance and unresolved questions. Never overwrite approved descriptions without review, invent definitions, query patient values or apply production DDL. Metadata-only by default; even metadata can contain sensitive information. Require approved AI processing, least privilege, no secrets or employer data in the lab. If Cortex unavailable (Session 07 dependency), use manual proposals and mark AI execution UNKNOWN. Hooks are convenience, not security boundaries.

Illustrative model YAML (verify dbt version):
```yaml
version: 2
models:
  - name: claim_header
    description: Synthetic adjudicated claims.
    config:
      group: claims
      persist_docs:
        relation: true
        columns: true
      meta:
        governance:
          domain: CLAIMS
    columns:
      - name: member_id
        description: Synthetic enterprise member identifier.
        config:
          meta:
            governance:
              tags:
                masking_profile: MEMBER_TOKEN
```

## Thin dbt package

Distribute a pinned internal package via packages.yml. Proposed interfaces, not implemented or tested:

| Macro | Contract |
|---|---|
| validate_governance_intent | Check required metadata, approved values and ownership; prefer existing DGAC/manifest validator for offline CI |
| apply_governance_tags | Resolve logical keys against approved environment registry; apply only authorized explicit assignments |
| reconcile_governance_tags | Produce dry-run SET/NOOP/REVIEW/UNSET plan with provenance; apply approved changes only |
| evaluate_governance | Invoke existing native SQL evaluators and return run-scoped results |
| validate_publication | Require complete fresh PASS evidence for applicable mandatory controls; no empty-result pass |

Example generated SQL (synthetic identifiers):
```sql
ALTER TABLE LAB_CLAIMS_DB.CORE.CLAIM_HEADER
    MODIFY COLUMN MEMBER_ID
    SET TAG LAB_GOVERNANCE_DB.TAGS.MASKING_PROFILE = 'MEMBER_TOKEN';
```
Resolve actual identifiers using adapter metadata; quote identifiers safely, allowlist registry values, validate object types, handle views/incremental/full-refresh separately. Never interpolate arbitrary user SQL. Prefer set-based evidence collection; targeted DDL iteration only. Reuse native policy logic and existing results contract rather than duplicating evaluation in Jinja. Use a separate authorized governance deployment role or narrowly scoped reviewed procedure; ordinary model authors must not gain broad APPLY TAG privileges. Post-hooks are optional integration, not atomic security gates.

## Reconciliation and publication

Missing explicit managed tag -> SET only with verified baseline/approval; identical -> NOOP; different -> REVIEW (especially weaker protection); removed declaration -> REVIEW then authorized UNSET only if provenance confirms code ownership. Preserve inherited, propagated and automatically assigned tags. Unknown provenance -> UNKNOWN and no mutation. Avoid multiple writers to same security tag or define tested precedence. Expand–migrate–contract for changes; validate effective protection after every change.

CI: dbt parse -> deterministic intent validation -> approved diff -> restricted build -> apply approved metadata -> native classification -> reconcile -> evaluate -> publish only on PASS. Classification may be asynchronous. Protect staging from consumer roles, future grants, copy grants and replacement behavior. Keep previous approved version available until candidate passes; validate the actual published object again and prevent exposure during promotion. Failed hooks cannot roll back Snowflake DDL. Include positive/negative role and affiliation tests, missing evidence, policy collisions, metadata-only updates and rebuilds. Use SHOW/Information Schema for immediate evidence and Account Usage for historical evidence. No raw PHI in results.

## Pilot and adoption

Start with one synthetic claims model, three skills (metadata enrichment, classification review, governance review), and the smallest viable package. Compare native-only versus DGAC-assisted validation. Assess dbt versions, materializations, roles, feature availability, costs and operational ownership. Suggested pilot measures: approved metadata completeness, known-sensitive protection coverage, steward review time and ownership coverage; establish baselines before setting targets. No claim of production readiness.

## References

- [dbt persist_docs](https://docs.getdbt.com/reference/resource-configs/persist_docs)
- [dbt hooks](https://docs.getdbt.com/reference/resource-configs/pre-hook-post-hook)
- [dbt run-operation](https://docs.getdbt.com/reference/commands/run-operation)
- [dbt MCP](https://docs.getdbt.com/docs/dbt-ai/about-mcp)
- [Snowflake Cortex Code](https://docs.snowflake.com/en/user-guide/cortex-code/cortex-code)
- [Snowflake automated classification](https://docs.snowflake.com/en/user-guide/classify-auto)
- [Lab extension](../learning_plan/dbt-extensions.md)

Feature details and examples require verification during implementation; this PR records design, not live evidence.

## Native data quality integration (Session 20)

See [native-first enterprise quality](native-data-quality.md). Define enterprise applicability and thresholds in versioned approved policy; allow domain-owned DMF declarations or dbt tests. Thin reviewed integration resolves logical keys to native bindings, compares actual schedules/expectations and applies only approved changes, never overriding another writer. Validate equivalent test grain, null semantics, target identity and fresh observed evidence; dbt artifacts are not proof of native attachment or continuous monitoring. Use native scheduled results, cost monitoring and shared v1 contract for operations; required FAIL/UNKNOWN blocks publication. Dependency-aware schedule changes and restoration are required; no broad grants or custom execution engine. Proposed extension, not tested adapter support.

## DCM integration (ARCH-022–023)

Use [DCM governance reference](dcm-governance.md) for shared tags, policies, DMF definitions and supported code-owned bindings. dbt owns its model relations and designated model metadata; do not DEFINE the same dbt-owned table/view in DCM. Shared libraries precede restricted dbt build; after build/recreation, reconcile approved DCM attachments or existing dbt/native SQL hooks (choose one writer per binding and schedule). DCM external target DMFs support a designated execution role; validate expected schedule, target/reference access and exact binding. Preview direct policy/tag attachments require approval and safe fallback; keep class configuration and tag-to-policy relationships in supplemental SQL. AI may propose reviewed DCM definitions and interpret plans, not apply or approve changes. After deployment run target-native configuration, value and behavioral checks before publishing. DCM PLAN/DEPLOY is not a substitute for dbt tests or independent compliance.

## Governed macro defaults and overrides

See [DCM macro reference](dcm-governance-macros.md). DCM native Jinja and dbt Jinja have different runtimes (no assumed dbt exception API in DCM); share approved policy IDs, semantic rules and versioned thresholds, not necessarily template implementation. Let domains override recommended defaults only within delegated policy; mandatory PLAN_ID completeness cannot be loosened by a generic macro or model YAML. For equivalent dbt-only tests validate actual artifact/scope/semantics and freshness; where persistent native monitoring is required, dbt alone does not meet DQ-007. Choose one attachment and schedule writer, validate rendered DCM or compiled test intent, reconcile actual bindings after recreation and require separate access-control evidence before publishing.
