# Session 15 — Horizon Catalog, discovery, lineage and contacts

Assessment 9/10: B (3/3), A B D F G (3/3), architecture (3/4). Learner proposed candidate identifier columns and bidirectional traversal from qualified tables. Strong impact analysis; omitted scheduled discovery and enforcement/regression workflow. No exceptions reported; individual live results not independently verified.

## Native evidence

| Source | Use | Limitation |
|---|---|---|
| Information Schema | Current database-scoped inventory | Visibility and scope |
| SHOW | Immediate operational metadata/grants | Visibility, output limits |
| Account Usage TABLES | Historical IDs and lifecycle | Delayed extraction |
| OBJECT_DEPENDENCIES | Logical references | Does not capture CTAS/INSERT/MERGE movement; up to three hours latency |
| GET_LINEAGE | Native table/column edges and movement | Enterprise+, privileges, five-hop maximum, coverage and truncation |
| GET_CONTACTS | Effective accountability | CORE_VIEWER and object visibility; contact name omitted |

Horizon Catalog Explorer shows descriptions, ownership, contacts and lineage. Metadata inspection need not grant SELECT on sensitive data. Use VIEW LINEAGE and appropriate object visibility; REFERENCES and USAGE can support inspection; RESOLVE ALL is broad and requires review. Account Usage history is not immediate publication evidence. Check edition, availability and cost before execution; actual credits unmeasured.

## Implementation and validation

Run sql/15_horizon_catalog_lineage/00 through 09 in order, inspecting existing objects before replacement and grants before fixture creation. 00 bootstraps COMPLIANCE, REPORTING and CONTACTS; existing schemas are not converted to managed access by IF NOT EXISTS. 01 creates synthetic assets; no consumer grants needed. 02 uses explicit projected metadata columns across three approved databases and safely quoted FQNs. Four initial objects expected. 03 snapshots inventory in a temporary table, creates MEMBER_NEW and discovers it by FQN/type/creation timestamp. Same session required. Existing fixtures must be reused or reset deliberately, not blindly recreated. Creation time is a proxy, not a durable ID; reconcile Account Usage IDs when available and revalidate identity at publication.

```mermaid
flowchart TD
 S[MEMBER_SOURCE] -->|logical view| V[V_MEMBER]
 V -->|logical view| A[V_ACTIVE_MEMBER]
 S -->|CTAS data movement| T[MEMBER_SNAPSHOT]
```

Expected rows: source 4, view 4, active view 3, snapshot 4. Logical dependency view should show the two view edges after refresh, not CTAS solely because of copying. Native lineage may show all three. Physical copies require independent enforcement evaluation; do not assume source policy inheritance.

## Bidirectional impact analysis

```mermaid
flowchart LR
 U[Upstream origins] --> C[Reclassified identifier]
 C --> D[Downstream consumers]
 U --> B[Sibling copies]
 P[Policy references] --> R[Reconciled impact scope]
 U --> R
 C --> R
 D --> R
 B --> R
 R --> E[Applicable controls and security regression]
```

Start with fully qualified column, not merely a name match; name matching is a candidate heuristic. GET_LINEAGE supports UPSTREAM and DOWNSTREAM, max distance five. Use native multi-hop first; if deeper traversal needed, expand frontier with visited identities, cycle protection, bounded execution and explicit incomplete status. Follow upstream origins downstream to find sibling copies; include seed and both edge endpoints. Preserve direction, distance, source/target status and collection outcomes. Masked nodes are unresolved impacts, not absent; do not deduplicate all masked nodes as one object. Empty results mean no available lineage, not no risk. Errors, depth boundaries, unsupported external relationships and truncation require review; documented maximum 10 million edges. Policy references identify direct enforcement associations; lineage identifies data impact. Combine both, review semantic tokenization and joinability, then test authorized/unauthorized access. REEVALUATION_REQUIRED is workflow state, not PASS.

## Native contacts extension

CONTACT is a schema-level securable, independent of object OWNERSHIP and tags. Four purposes: STEWARD, ACCESS_APPROVAL, SUPPORT, SECURITY_COMPLIANCE. Contact objects contain a distribution list, URL or users; purpose belongs to association. Closest assignment per purpose overrides inheritance; unsetting restores inherited contact. Contacts do not grant data access or implement approval workflows. No dedicated BUSINESS_OWNER purpose; add metadata only for unmet accountability needs.

```mermaid
flowchart TD
 A[Account security contact - conceptual] --> D[Member database steward and approver]
 D --> S[LINEAGE_LAB support]
 S --> T[MEMBER_SOURCE inherits]
 S --> X[MEMBER_SNAPSHOT steward override]
```

07 creates synthetic contacts in dedicated CONTACTS schema. Database assignment affects all descendants: inspect existing contacts and only proceed with approved lab scope; otherwise use schema-level assignment. Do not set synthetic account-wide notification contact. 08 checks effective inheritance, overrides snapshot steward, unsets it and updates communication method centrally then restores it. GET_CONTACTS returns purpose, level, EMAIL, URL, user; multiple users can produce multiple rows. Its documented level values list database/schema/table; verify account inheritance representation live. Optional third contact-name argument can filter a known contact; CONTACTS and CONTACT_REFERENCES provide delayed association evidence. Do not infer approved identity from matching email alone.

```mermaid
flowchart TD
 G[Governance contact administrator] -->|CREATE CONTACT and schema USAGE| C[Reusable contacts]
 G -->|APPLY CONTACT account privilege| A[Asset association]
 D[Delegated domain owner] -->|APPLY on contact plus target OWNERSHIP| A
 M[Contact maintainer] -->|MODIFY on contact| C
 E[Evaluator CORE_VIEWER and object visibility] --> R[Effective contact evidence]
 A --> R
```

Governance defines requirements and exceptions; stewards confirm accountable teams; engineers apply approved associations; platform/security review delegated privileges. Distribution lists reduce per-asset maintenance. No delivery or organizational correctness proof from configured address.

| Proposed control | Requirement |
|---|---|
| OWN-001 | Effective steward |
| OWN-002 | Effective access approver |
| OWN-003 | Effective support |
| OWN-004 | Effective security/compliance contact where required |
| OWN-005 | Approved override/association identity |
| OWN-006 | Configured communication method |

09 demonstrates OWN-001–003 with communication-method checks, full results contract and independent collection success; OWN-004–006 separate implementations deferred. Successful collection with missing required contact is FAIL; failed/missing collection UNKNOWN. Multiple user rows valid. Do not expose addresses in shared findings. Test missing contact, failed collection, inherited/direct override, restored inheritance and multiple users; production adds scope, freshness, identity and duplicate collection reconciliation. Control IDs proposed; reconcile registry before deployment.

## NGF integration

```mermaid
flowchart TD
 I[Restricted ingestion] --> V[ASSET_INVENTORY_V]
 T[Native task and pipeline invocation] --> V
 V --> E[Native evidence collectors]
 C[CONTACTS] --> E
 P[POLICIES] --> E
 L[Lineage and policy references] --> E
 E --> Q[COMPLIANCE deterministic evaluators]
 Q --> R[REPORTING shared results and readiness]
 R --> G{Required controls fresh PASS?}
 G -->|No| S[Steward remediation]
 G -->|Yes| A[Authorized publication]
```

Four schemas in existing governance database; no duplicate catalog or external infrastructure. Current inventory is a view; persist only justified run/expected scope and results. Scheduled discovery reconciles new and never-successfully-evaluated assets against completed control versions; full reconciliation for central changes. LAST_ALTERED alone insufficient. Scope inventory visibility independently, retain collection failures and freshness. Restricted build assets remain inaccessible to consumers until required checks pass. Session 16 defines contact standards; 23 gate applicable accountability; 25 deploy evaluator and route remediation; 30 demonstrate inherited contacts. Native-first ARCH-001–013, SQL-first, shared contract, no new mandatory session. Contact extension optional deep dive beyond core hour.

Databricks comparison: native Snowflake contacts replace custom hierarchical contact tags where adequate; native lineage and catalog metadata avoid a duplicate catalog. Do not assume identical visibility or propagation semantics across platforms.

## References
- https://docs.snowflake.com/en/sql-reference/functions/get_lineage-snowflake-core
- https://docs.snowflake.com/en/sql-reference/account-usage/object_dependencies
- https://docs.snowflake.com/en/user-guide/ui-snowsight-lineage
- https://docs.snowflake.com/en/user-guide/contacts-using
- https://docs.snowflake.com/en/sql-reference/sql/create-contact
- https://docs.snowflake.com/en/sql-reference/functions/get_contacts
- https://docs.snowflake.com/en/sql-reference/sql/alter-contact

Expected outcomes are not observed evidence. No independent Snowflake execution, feature availability or CI verification. Prototype deployment remains Sessions 23–25.

Session 16 learner correction: GET_CONTACTS returns EMAIL; CREATE/ALTER CONTACT retain EMAIL_DISTRIBUTION_LIST.
