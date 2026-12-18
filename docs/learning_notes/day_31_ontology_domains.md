# Session 31 — Native ontology domains (bookmarked)

## Outcome and evidence
Learner reported that domains are not enabled in the free trial account and Business Ontology is not visible in Snowsight (2026-12-18). Availability is learner-reported, not a verified account entitlement diagnosis. No native SQL execution, role tests, hierarchy validation or assessment was reported. All live ontology evidence remains UNKNOWN. Session 32 is deferred on this dependency. No substitute registry is required. Resume both when the feature and required privileges are available; continue with Session 20 now without renumbering the V12 core.

## Conceptual learning and proposed architecture
- Native domains are the preferred candidate authority for business hierarchy and ontology concepts/representations for semantic associations, subject to feature validation. A business domain can span storage; multi-domain semantic associations do not necessarily imply multiple accountable owners.
- Retain operational domain tags where justified for policy, routing or inventory. Specify a single writer per field/scope, distinguish accountability from semantic association, reconcile approved representations and derived tags; do not assume auto-sync.
- Native CONTACT objects support purpose-specific asset accountability; physical RBAC, row access and masking remain independent of ontology permissions.
- Governance engineering owns mechanisms; business stewards approve meaning; engineers and agents propose technical associations; platform deploys approved intent. AI does not self-approve or determine compliance.
- Version reusable mechanisms and reviewed portable intent. Capture approved steward-authored changes, preserve local provenance, resolve environment bindings and revalidate target behavior (ARCH-020–021). Do not replay derived state as direct assignments.
- Compared with Databricks catalog/schema/tag approaches, validate whether native ontology provides a more expressive business hierarchy and direct concept-to-asset representations without duplicating a catalog.

Proposed hierarchy: Healthcare → Claims (Medical Claims, Pharmacy Claims), Member, Provider. Independent physical databases LAB_CLAIMS_DB, LAB_MEMBER_DB, LAB_PROVIDER_DB. Native ontology roles below are domain-scoped privileges, not physical data grants.

| Persona | Proposed privilege | Intent |
|---|---|---|
| Administrator | OWNERSHIP; account CREATE ONTOLOGY DOMAIN where needed | Domain lifecycle |
| Claims steward | MODIFY | Manage approved domain content |
| Claims contributor | SUGGEST | Propose changes without approval |
| Reader | READ | Consume approved business meaning |

Strict independent approval requires separate workflow if MODIFY permits self-approval. Verify privilege implications, descendants, draft visibility, and context access behavior before adopting.

## Resume implementation and validation
See [deferred SQL examples](../../sql/31_ontology_domains/01_deferred_examples.sql). They are commented and intentionally non-executable; check documented syntax, preview availability, costs, grants and account scope before adapting. No role or domain was created in this session. Validate nested-domain interface separately instead of guessing DDL. Test actual domain read, suggestion, approval and denial using separate roles; SHOW visibility is not proof of effective access. Verify underlying data denial with secondary roles NONE and a known synthetic asset, including PUBLIC grants. Session 32 reuses the hierarchy for concept lifecycle and representation inventory; Session 33 independently checks Cortex context and data authorization.

| Proposed control | Required evidence |
|---|---|
| ONT-001 | Expected direct grants reconciled against complete current inventory |
| ONT-002 | Unexpected administrators/grants, role hierarchy and inherited privilege review |
| ONT-003 | Actual domain hierarchy vs approved hierarchy |
| ONT-004 | Contributor cannot approve: behavioral negative test |
| ONT-005 | Ontology permission does not confer data access: positive/negative tests |
| ONT-006 | Conditional operational tag alignment with approved association/ownership intent |
| ONT-007 | Representations point to existing assets; detect stale/unbound associations |

All proposed controls are UNKNOWN for live evidence. Reuse shared results contract and scoped identity/run ID, reconcile expected inventory and freshness before PASS, distinguish missing evidence from empty result. No new custom registry or production changes. Required protection FAIL/UNKNOWN continues to block publication. Separate semantic availability from applicable security requirements rather than treating missing preview as an exemption.

## Resume references
- [Business Ontology](https://docs.snowflake.com/en/user-guide/snowflake-horizon/business-ontology)
- [Access control](https://docs.snowflake.com/en/user-guide/snowflake-horizon/business-ontology-access-control)
- [V12 roadmap](../learning_plan/30-day-roadmap.md)
- [Compliance results contract](../architecture/compliance-results-contract.md)

Architecture alignment: ARCH-001–013, ARCH-018–021. No assessment score assigned; no live PASS asserted. At resumption verify operating model capability mapping and actual RBAC, evidence and costs before closeout.
