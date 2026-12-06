# Day 03 — Databases, schemas and ownership

Date: 2026-12-06. Hands-on complete; PR review pending.

## Objectives and architecture

Snowflake organization/account/database/schema/object hierarchy; account roles and warehouses are account-level, database roles database-level. Database.schema.table resembles Unity Catalog catalog.schema.table, but account and role boundaries are not equivalent. Compute is independent of data containers. Use LAB as environment prefix, three business databases (MEMBER, CLAIMS, PROVIDER) with CORE schemas and LAB_GOVERNANCE_DB.POLICIES for shared controls. Separate accounts are a candidate stronger environment boundary; identity, network, deployment and sharing controls remain necessary.

Technical OWNERSHIP belongs to a role, not a business owner. Domain identity is logical and may span environments and containers. Proposed registry and tags need an authoritative source and reconciliation. Governance defines standards and shared measurement; platform/security implement privileged controls; domain owners and stewards own business meaning and domain remediation. Delegated low-risk governance remediation can inform rather than require approval. Managed access schemas centralize grant decisions with schema owner or MANAGE GRANTS roles, not individual object owners.

## Reproduce

Run in an isolated synthetic trial from repository root, using the authorized lab role (ACCOUNTADMIN was used by learner; not a production recommendation).

```sql
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE GOVERNANCE_LAB_WH;
!source sql/01_databases/01_databases.sql
!source sql/03_sample_data/01_tables.sql
!source sql/05_metadata/02_metadata_coverage.sql
!source sql/05_metadata/01_member_descriptions.sql
!source sql/05_metadata/02_metadata_coverage.sql
!source sql/01_databases/02_validate_architecture.sql
```

Baseline coverage requires a fresh unremediated lab; do not erase existing metadata to recreate it. COMMENT statements overwrite comments. Existing CREATE IF NOT EXISTS does not reconcile drift. Sequential inserts skipped all three existing records; not concurrency-safe.

## Evidence and discoveries

1. ACCOUNTADMIN provisioned and owns the four databases and inspected schemas; all databases STANDARD, one day Time Travel. Retention is not regulatory archival.
2. DESCRIBE reports VARCHAR(16777216) and Y/N; Information Schema reports TEXT and YES/NO. Normalize field-aware and retain raw type/length.
3. MEMBERS initially had table comment and zero of three column comments.
4. Initial session showed COMPUTE_WH; later verified GOVERNANCE_LAB_WH. Earlier query warehouse not proven.
5. Cross-domain join returned synthetic M-001/C-001, amount 150.00; one row per table after rerun, zero inserts.
6. Consolidated Information Schema and ACCOUNT_USAGE.TABLES returned same three assets before remediation, all ACCOUNTADMIN-owned. Single observed timings 3.047s vs 6.438s are not a benchmark.
7. Six COMMENT statements succeeded; member database, CORE schema, table and three columns documented.
8. Member coverage 0/3 to 3/3; claims 0/4 and provider 0/3 unchanged. Overall column-weighted 0% to 30%; equally weighted domains 33.33%.
9. SHOW SCHEMAS revealed CORE, PUBLIC, INFORMATION_SCHEMA; system schema owner blank, CORE/PUBLIC ACCOUNTADMIN. CORE options blank; managed access not implemented. PUBLIC grants not independently tested.
10. Partial architecture scorecard: member 3/4, claims 2/4, provider 2/4; 7 PASS, 5 FAIL, 0 UNKNOWN = 58.33% assessed compliance, 100% coverage of selected checks only. All naming and retention pass; only member description passes; all ownership checks fail.

```sql
SHOW DATABASES LIKE 'LAB_%';
SELECT "name", "owner", "comment", "retention_time"
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));
```

Run immediately after SHOW in same session. JSON CLI output or narrow projection helps Windows terminal wrapping.

```sql
SELECT TABLE_CATALOG,TABLE_SCHEMA,TABLE_NAME,TABLE_OWNER,COMMENT
FROM SNOWFLAKE.ACCOUNT_USAGE.TABLES
WHERE TABLE_CATALOG IN ('LAB_MEMBER_DB','LAB_CLAIMS_DB','LAB_PROVIDER_DB')
AND TABLE_SCHEMA='CORE' AND DELETED IS NULL;
```

SHOW for interactive inspection, Information Schema for current database-scoped queries, Account Usage for broader historical inventory with latency. Visibility depends on privileges; missing inventory is not proof of absence. Learner reflection: liked comparing these three interfaces.

## Standards and future architecture

See config/governance/domains.yaml and architecture.yaml. Proposed lab profile, not enterprise-approved policy. Only four database checks evaluated; owner check excludes ACCOUNTADMIN rather than verifying full approved role list. Registry not materialized. Existing Python evaluator supports only non_empty; do not run this YAML as if fully supported.

Metadata completeness (presence), structural conformance (length/patterns), semantic quality (AI-assisted contextual review), stewardship assurance (versioned approval) are separate dimensions. MEMBER_ID uniqueness is intended, not enforced. Steward assistant should propose, approve as required, apply with delegated identity, validate and audit; not implemented.

Learner proposed timestamped evidence runs in governance database, domain mapping config or tags, global exclusions plus standard-specific applicability. Record exclusion reasons; distinguish NOT_APPLICABLE from UNKNOWN, including unknown applicability. Track inventory coverage against independent expected inventory. Assessed compliance = PASS/(PASS+FAIL); evaluation coverage = (PASS+FAIL)/applicable; verified compliance = PASS/applicable. Zero denominator is N/A. Future evidence records should include run ID, timestamp, asset, standard version, source, status and reason.

## Assessments

03.1 10/10; 03.2 10/10; 03.3 10/10; 03.4 11/12 (assessed compliance correction: 60/80=75%, not 60/100); final 18/20. Equal checkpoint average 96.33%. All 21 hands-on tasks reported complete. Final calculation 300/400=75%, 400/500=80%, 300/500=60% correct. Final feedback: add explicit identity/network/sharing controls to account isolation; specify managed access grant authority; distinguish domain accountability/remediation from centralized governance standards and scorecards. Learner suggested separate accounts, registry or tags, timestamped evidence, steward acceptance and semantic quality.

## Remaining work

Ownership transfers deferred to RBAC lessons 04–05; managed access to 06; remaining descriptions to 09; tags to 10; classification and protection to 11–13; generalized evidence/evaluation to 19–24. Sanitized evidence in examples/architecture-evidence.json. Learner executed equivalent SQL; committed scripts have not been independently executed, CI not yet verified. No live changes made by assistant.

## References

- https://docs.snowflake.com/en/user-guide/security-access-control-overview
- https://docs.snowflake.com/en/sql-reference/sql/create-schema
- https://docs.snowflake.com/en/sql-reference/info-schema
- https://docs.snowflake.com/en/sql-reference/account-usage/tables
- https://docs.snowflake.com/en/sql-reference/sql/comment
- https://docs.snowflake.com/en/user-guide/data-time-travel
