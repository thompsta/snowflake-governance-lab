# Native compliance framework

Proposed incremental architecture in LAB_GOVERNANCE_DB:

| Schema | Responsibility | Views or objects |
|---|---|---|
| POLICIES | Native configuration and enforcement | Tags, masking policies, row access policies |
| COMPLIANCE | Deterministic evaluation | TAG_TAXONOMY_V, TAG_METADATA_COVERAGE_V, TAG_ALLOWED_VALUES_V; future MASKING_COVERAGE_V, ROW_ACCESS_COMPLIANCE_V, RBAC_COMPLIANCE_V, CLONE_LIFECYCLE_V, COMPLIANCE_RESULTS_V |
| REPORTING | Audience-specific aggregation | TAG_SCORECARD_V, REMEDIATION_BACKLOG_V; future CONTROL_SCORECARD_V, DOMAIN_SCORECARD_V, ENTERPRISE_SCORECARD_V |

Separate administration, evaluation and reporting privileges. Prefer native SQL and stable identifiers. AI consumes authoritative results without changing status. No empty placeholder views. Session 11 introduces assignment-level evaluation; sessions 12–13 extend security controls, 24 clone lifecycle, 25 consolidation, 30 capstone. Preserve 30-session SQL-first format.

One run ID per execution; asset identity and tag association identity are distinct. Account Usage evidence is delayed; do not substitute query time for evidence time. Report snapshot findings separately from current-state assurance; unknown freshness blocks immediate publication. Distinguish direct assignment coverage from inherited effective coverage and inventory completeness. Unrestricted tags are NOT_APPLICABLE for allowed-value membership, not proof of taxonomy compliance.

See [Session 11 notes](../../learning_notes/day_11_tag_taxonomy.md) for mandatory expand–migrate–contract lifecycle and regression requirements. Session 12 must test deprecated and unrecognized values with positive and negative access tests.

Official references: https://docs.snowflake.com/en/sql-reference/account-usage/tags ; https://docs.snowflake.com/en/sql-reference/account-usage/tag_references ; https://docs.snowflake.com/en/sql-reference/functions/tag_references_with_lineage .
