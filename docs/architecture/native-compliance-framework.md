# Native compliance framework

Proposed incremental architecture in LAB_GOVERNANCE_DB:

| Schema | Responsibility | Views or objects |
|---|---|---|
| POLICIES | Native configuration and enforcement | Tags, masking policies, row access policies |
| CONTACTS | Native accountability | Reusable CONTACT objects and inherited purpose associations |
| COMPLIANCE | Deterministic evaluation | TAG_TAXONOMY_V, TAG_METADATA_COVERAGE_V, TAG_ALLOWED_VALUES_V; future MASKING_COVERAGE_V, ROW_ACCESS_COMPLIANCE_V, RBAC_COMPLIANCE_V, CLONE_LIFECYCLE_V, COMPLIANCE_RESULTS_V |
| REPORTING | Audience-specific aggregation | TAG_SCORECARD_V, REMEDIATION_BACKLOG_V; future CONTROL_SCORECARD_V, DOMAIN_SCORECARD_V, ENTERPRISE_SCORECARD_V |

Separate administration, evaluation and reporting privileges. Prefer native SQL and stable identifiers. AI consumes authoritative results without changing status. No empty placeholder views. Session 11 introduces assignment-level evaluation; sessions 12–13 extend security controls, 24 clone lifecycle, 25 consolidation, 30 capstone. Preserve 30-session SQL-first format.

One run ID per execution; asset identity and tag association identity are distinct. Account Usage evidence is delayed; do not substitute query time for evidence time. Report snapshot findings separately from current-state assurance; unknown freshness blocks immediate publication. Distinguish direct assignment coverage from inherited effective coverage and inventory completeness. Unrestricted tags are NOT_APPLICABLE for allowed-value membership, not proof of taxonomy compliance.

See [Session 11 notes](../../learning_notes/day_11_tag_taxonomy.md) for mandatory expand–migrate–contract lifecycle and regression requirements. Session 12 must test deprecated and unrecognized values with positive and negative access tests.

Official references: https://docs.snowflake.com/en/sql-reference/account-usage/tags ; https://docs.snowflake.com/en/sql-reference/account-usage/tag_references ; https://docs.snowflake.com/en/sql-reference/functions/tag_references_with_lineage .

## Session 12 extension
Use semantic-aware enforcement profiles and reusable type-specific policies/UDFs. Separate native evidence collection from set-based evaluation; scope by database/schema/explicit assets and retain fully qualified column identity. The lab collector uses dynamic literal SQL for effective tags, with per-table failure logging and run-scoped inventory. Prefer native bulk evidence where adequate. Reconcile expected scope, including invisible or failed assets, before reporting or publication. Snapshot profile compliance is not proof of effective masking. See [Session 12 notes](../learning_notes/day_12_tag_based_masking.md).

## Deployable MVP

The [prototype README](../../prototype/README.md) defines the cumulative architecture, business case, demo and acceptance criteria. Reuse the existing governance schemas and results contract. Session 23 introduces controlled publication, Session 24 consolidates evidence, Session 25 deploys and reviews the MVP. Persist only justified run/results metadata; keep native evidence authoritative. Missing, stale or duplicate required evidence blocks publication. Separate evaluator and publisher privileges and govern concurrent changes.

## Session 15 extension

Use ASSET_INVENTORY_V for current discovery, native lineage and policy references for change impact, and GET_CONTACTS for effective accountability. Separate native contact administration from policy administration. Reconcile collection scope, visibility, empty results, freshness and lifecycle identity. Contact association does not authorize access. Prefer native inheritance; use custom metadata only for unmet requirements. See [Session 15 notes](../learning_notes/day_15_horizon_catalog_lineage.md).

## Session 16 extension
COLUMN_INVENTORY_V, TABLE_METADATA_COMPLIANCE_V, COLUMN_METADATA_COMPLIANCE_V and METADATA_SCORECARD_V provide visible-row checks. Reconcile expected scope before assurance. Separate completeness, semantic accuracy and approval. Native contacts route review; optional Cortex generation never determines sensitivity or authorization. Prefer native asset endorsement separate from calculated compliance; no custom certification tag or ledger in MVP. Evaluate native Business Ontology for approved definitions and mappings, and comment propagation for as-is lineage. Reconcile stale bindings, propagation provenance and evidence gaps; do not assume automatic revocation or comment synchronization. See [Session 16 notes](../learning_notes/day_16_metadata_standards.md).

Integrate AGT-001–009 from [agent security](agent-security.md) into the existing native evidence and evaluation planes at Sessions 24–25. Session 23 gates applicable agent-enabled publication; Session 27 consumes reviewed remediation with least privilege. No separate agent compliance engine.
