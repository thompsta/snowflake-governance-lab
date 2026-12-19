# Governance state, deployment and publication reference architecture

Status: proposed lab architecture, extending ARCH-018–021. Sessions 36–39 implement and validate small synthetic fixtures; nothing in this design establishes live assurance or an employer-specific account topology.

## 1. Choose an authority for each field

A native catalog is not a Git repository, and a Git repository is not a snapshot of a live catalog. Treat definitions, approved business intent, discovered state, evidence and environment configuration as distinct lifecycles. One authoritative writer per field/asset scope; record any approved delegation and precedence. A steward may author in Snowsight in production or restricted onboarding; approved business metadata does not have to originate in dev.

| State class | Authority and owner | Promotion rule |
|---|---|---|
| Governance mechanisms: tag definitions/allowed values, masking/row policies, classifier and classification profile definitions/maps, compliance rules, reusable SQL | Reviewed Git SQL; governance/platform administrators | Versioned dependency-ordered migrations in each environment; SET/ALTER where supported, expand–migrate–contract; avoid destructive replacement |
| Code-owned asset intent: model contracts, explicit required tags, model comments designated code-owned | Git/dbt or other one designated source; domain engineer with appropriate approval | Deploy approved logical intent; reconcile drift; never let two tools own same field |
| Steward-owned business state: approved descriptions, domain links, glossary/ontology representations, native contacts/endorsements, approved manual semantic/tag overrides | Native workflow in designated authoritative account; accountable steward | Capture approved changes with provenance into a portable review artifact when another scope needs them; map references and use supported interfaces; approval and change direction explicit |
| Derived runtime state: classification detections, automatically mapped tags, inherited/propagated values, effective policy references | Snowflake within each actual scope | Recompute or inspect in destination; never replay all effective tags as manual SETs; preserve provenance and reviewed overrides |
| Effective security and compliance: grants, role context, policy behavior, DMF measurements, audit/lineage, test and classification evidence | Account-local Snowflake; security and control owners | Collect fresh destination evidence, not copied PASS; historical source evidence may be referenced for audit only |
| Environment bindings: account locator/identifier, roles, contact principals, warehouse, integrations, network/auth, shares, replication configuration | Approved environment registry and platform/security owners | Explicit target mapping, separate credentials and approvals; no blanket prod-to-dev grants or data copying |

Business metadata may flow prod → nonprod (only approved sanitized metadata), restricted → consumer, or dev → prod, depending on designated authority; security definitions flow through reviewed releases. Steward edit in native UI is a candidate until approved by the owner of that field. Approval references may point to the native workflow or existing change-management record. Do not invent a new universal approval ledger. An export is a bounded transport artifact, not a competing catalog. Production steward changes to code-owned state are drift or an explicitly approved override to reconcile upstream, not an automatic source of truth.

Centralize shared governance objects in a governance database **per account/environment** with separate administration (existing lab POLICIES, CONTACTS, COMPLIANCE, REPORTING; use actual current object locations). Domain teams retain accountability. Cross-database references introduce deployment and replication dependencies. Do not relocate existing objects simply to meet a naming preference. Prefer consistent logical and physical names across separate accounts where feasible; within a shared account use environment-specific schema/database prefixes.

## 2. State capture and a portable change set

Use scoped native inventory and immediate SHOW/DESCRIBE/Information Schema evidence, Account Usage for historical provenance and latency-aware reconciliation, native tag-reference and policy-reference functions/views, classification results, native contacts and domain/ontology interfaces where available. Inspect direct vs inherited/propagated vs automatic assignment and manual override; verify actual supported APPLY_METHOD values and source coverage per interface. Use GET_DDL as a dependency/definition aid, not a complete state exporter: incomplete privileges can produce unknown policy/tag markers; inspect and reject unresolved markers. Grants/ownership, effective protections, class-instance settings, native workflow approvals and supported metadata types need separate inspection. Document unsupported reads/writes instead of guessing. No need to export rows, sample values, credential material, raw classification samples or sensitive prompts.

Minimal transport contract (illustrative JSON, not a deployable schema or an approval):

```json
{
  "manifest_version": "1",
  "change_set_id": "synthetic-36-001",
  "source_scope": "LAB_RESTRICTED",
  "source_account": "LAB_ORG.DEV",
  "captured_at": "2026-01-01T12:00:00Z",
  "baseline_ref": "previous-approved-release",
  "target_scope": "LAB_PUBLICATION_CANDIDATE",
  "changes": [
    {
      "asset_key": "member.core.member_profile",
      "object_type": "TABLE",
      "column_key": "member_id",
      "field": "comment",
      "authority": "STEWARD",
      "assignment_provenance": "DIRECT",
      "baseline": "Synthetic member identifier.",
      "desired": "Synthetic enterprise member identifier.",
      "operation": "SET",
      "approval_ref": "fixture-review-001"
    }
  ]
}
```

Actual artifacts must include source capture run/queried identity, schema/version, logical asset/column key and physical source reference (account + database/schema/object/column + type + available identity), canonical values, previous and desired explicit values (distinguish absent vs null), explicit removal intent, provenance, approval and target scope; bind reviewed artifact to source revision/content digest and retain an approved deployment receipt. Check schema/name/type and source completeness. Do not infer drops from absence. Metadata can contain PHI/secrets; allowlist fields, scan/redact before export, restrict artifacts and use synthetic values in this public repo. For fields whose native relationship references cannot be portably written, map then queue for native steward recreation/review. A thin SQL query or export helper is justified only for gaps remaining after native capabilities; reuse existing evidence contract and retention.

## 3. Multi-account CI/CD and reconciliation

Snowflake organization → accounts → databases → schemas → objects. Accounts are tenant/security and operational boundaries; databases are namespaces within an account. A Databricks workspace is not an exact equivalent: compare organization/account, workspace execution boundary, metastore/catalog and shared governance separately. Separate DEV/TEST/PROD Snowflake accounts offer stronger isolation than database separation but cost/administration and feature availability matter. One account with restricted schemas is the default lab fallback, not a claim of tenant isolation.

```mermaid
flowchart TD
  A[Git SQL and code-owned intent] --> C[Reviewed release manifest]
  B[Native steward-approved change] --> C
  C --> D[Target registry and dependency validation]
  D --> E[Read live scope and three-way diff]
  E -->|Conflict or unknown| F[Review and remain restricted]
  E -->|Approved change| G[Apply scoped SQL in restricted target]
  G --> H[Native recomputation and fresh evidence]
  H --> I{Required controls PASS?}
  I -->|No| F
  I -->|Yes| J[Controlled publication and target tests]
  J --> K[Local audit and drift reconciliation]
```

Use allowlisted environment bindings (logical asset to fully qualified target; account identifier and expected organization, deployment role, warehouse and restricted/public namespaces). Assert current account/role before executing; separate identities/credentials and protected deployment approvals per environment; no credentials in Git nor runtime use of unrestricted admin. Bind deployment to reviewed commit and approved manifest; validate dependencies, feature/version/edition, schema signatures and allowed values; require negative tests as well as positive tests. Do not treat a test account role/token or an account usage row as valid in prod. Promote the same approved release with target-specific bindings, not a lower-environment clone of all data.

Three-way diff of last approved deployment baseline (B), desired approved change (D), fresh target actual direct assignment (A), with known provenance/completeness:

| Situation | Plan |
|---|---|
| A = D, references valid | NOOP; validate behavior and current evidence |
| A = B, D differs, approved field and operation | SET or ALTER approved change; if removal explicit and owned, review UNSET |
| D = B, A differs | DRIFT/REVIEW; determine authoritative owner (do not silently overwrite target) |
| A, B, D differ | CONFLICT/REVIEW; no automatic overwrite |
| Missing baseline, incomplete inventory/provenance, unknown mapping | UNKNOWN/REVIEW; explicit create or adoption review needed |
| Derived state or non-owned field | OBSERVE/REVIEW only; never flatten to direct assignment |
| Security change could weaken protection | BLOCK until approved impact review and compatible staged migration |

Re-read before mutation (expected-before guard); reject stale plan, ambiguous targets, changed approval, missing baseline, partial evidence, duplicate or unresolved logical identity. Separate plan from apply; use allowlisted operations and safely quoted identifiers/literals, not arbitrary SQL text. Run under scoped identity; apply only approved explicit deltas. Same artifact rerun should produce no writes if target converged. On failure keep candidate restricted, record partial DDL and reconcile again; compensating reviewed SQL uses known pre-change state. DDL can auto-commit; no claim of atomic multi-object rollback. Never restore weaker protection just to restore a prior state. For an approved manual-to-classified authority handoff, follow [classifier authority migration](classifier-ownership-migration.md): preserve restrictive baseline, separate intentional steward exceptions, guard UNSET, recompute via classifier and independently test the target.

Suggested dependency order: target bindings/roles and managed access boundary → governance database/schemas, approved taxonomy and native contacts → policy dependencies (UDFs, entitlement data, return/signature types) → policy definitions → tag policy attachments and classifier instances → classification profile creation/configuration (SET methods and mapping after all referenced tags/classifiers exist) → object contracts and candidate build → reviewed explicit metadata/assignments and scope associations → native classification and conflict stewardship → independent effective coverage and behavioral checks → approved access grants and publication. Verify actual supported SET methods, incremental update semantics and available feature syntax at session time; do not replace profiles/tags to add settings blindly. Provision minimal roles first but consumer access last. Separate local environment configuration from versioned shared definitions.

## 4. Publication within an account

Default: restricted managed-access build area, no consumer grants (including inherited/future grants). Drive publication by required control results at the actual target, not by a tag or “certified” marker. Capture target identity and dependencies immediately before release. Preserve previous approved version when possible; exclude candidate from future grants and broad ownership. Use a dedicated publisher and documented serialization/change freeze where needed; if validation fails, withhold/revoke access and reconcile. Do not assume DDL + grants + validation are atomic.

| Pattern | When useful | Risks and required checks |
|---|---|---|
| Stable curated secure view over restricted base | Preferred for contract-oriented consumption without making base accessible | Secure view is not a substitute for policy or entitlement; verify owner/invoker context, grants, underlying cross-schema policy references, lineage and actual consumer behavior. Use a restricted candidate view for pre-release tests. |
| Move/rename table into managed publication schema | Only when lifecycle demands a single physical object | Inherited protections and future grant context can change; validate dependency FQNs, existing grants/ownership and both scopes. Plan access before the move, not after exposure. |
| Zero-copy clone into candidate/publication scope | Snapshot/release candidate, repeatable tests or justified isolated copy | Clone scope affects remapping of direct tag and policy references; inherited source protections may not follow. Check direct/inherited tag assignments, local references, ownership/grants (COPY GRANTS is not a security solution), data freshness, DMF assignments/schedule/expectations and storage/lifecycle. |
| Copy/rebuild via SQL or dbt | Schema/materialization transformation or different contract | New identity and dependencies: reapply approved intent, discover/verify protection and compare behavior; never presume metadata follows via CTAS or replacement. |

For each pattern, inventory the target using native functions and compare source vs target effective state as separate observations. Evaluate actual masking (raw and masked authorized roles), row isolation (including null/unknown plan), unauthorized access, applicable agent context, contact/accountability and data quality. Test candidate with dedicated least-privileged test contexts before consumer grants, then revalidate actual published object/role after controlled release; revoke/contain if failed. Align view grants, lineage/contract version, owner, expiry/purpose for clones, change retention and rollback plan. Consider secure sharing as a separate data access boundary, not the same as internal publication or account cloning.

## 5. Replication, failover and account topology

In-account zero-copy CLONE is not a cross-account deployment mechanism. For cross-account copies within supported Snowflake topology use native database replication/replication group or failover group when justified (DR, regional continuity, controlled distribution); do not use replication simply to promote business metadata across DEV/TEST/PROD. Secondary replicas are ordinarily read-only; failover/promotion is an explicitly authorized operational event, not the regular steward-write path. Validate edition and object support: database/share replication is broadly available; replication of other account objects and failover/failback require Business Critical or higher according to current documentation. Check region/cloud, account eligibility, privileges, cost/lag, retention and object list at runtime.

Inventory database/group dependencies before creation or refresh, especially policies/tags/UDFs/entitlements in another database. Review dangling references with native diagnostics where supported. Include referenced databases in appropriate authorized replication scope or redesign dependencies; never expand replication scope automatically to include sensitive data. Supported object behavior differs: tags and policies have replication support subject to dependency rules; custom classifiers are listed as supported while other class instances (including classification profiles) are not generally replicated in the supported-object list. Verify current limitations and maintain independently deployed profile configuration where necessary. Roles/grants/integrations, contacts, business ontology, task behavior, DMFs and other metadata require their own object-specific check; missing or unsupported is not PASS. A replicated tag or policy definition alone is not proof of effective security in the destination.

Illustrative syntax outline (not a runnable lab deployment; only approved isolated synthetic accounts and roles):

```sql
-- Source account (authorized lab scope only):
CREATE REPLICATION GROUP LAB_SYNTHETIC_RG
    OBJECT_TYPES = DATABASES
    ALLOWED_DATABASES = LAB_SYNTHETIC_DB
    ALLOWED_ACCOUNTS = LAB_ORG.LAB_TARGET;

-- Authorized target account:
CREATE REPLICATION GROUP LAB_SYNTHETIC_RG
    AS REPLICA OF LAB_ORG.LAB_SOURCE.LAB_SYNTHETIC_RG;
ALTER REPLICATION GROUP LAB_SYNTHETIC_RG REFRESH;
```

Preflight the actual group and references before executing; no default schedule, failover, public share or real replication of production data in the lab. Verify refresh status/time, actual destination object inventory, dependency resolution, effective roles/protection under dedicated target identity and lag against an explicit threshold. Use account-local audit and evidence. If only one account/edition available, use a diagram, dependency matrix and synthetic local evidence fixture; do **not** create a replica or claim cross-account success. Keep live cross-account behavior UNKNOWN, not a simulated PASS. Teardown only explicitly created synthetic objects after review.

## 6. Native verification references

Verify availability, privileges, syntax, limits and behavior change bundles when implementing sessions. In particular, clone/CREATE LIKE DMF assignment behavior is bundle-dependent; test what applies and separately check schedules and expectations.

- [Cloning considerations](https://docs.snowflake.com/en/user-guide/object-clone)
- [GET_DDL](https://docs.snowflake.com/en/sql-reference/functions/get_ddl)
- [Replication and failover overview / supported objects](https://docs.snowflake.com/en/user-guide/account-replication-intro)
- [CREATE REPLICATION GROUP](https://docs.snowflake.com/en/sql-reference/sql/create-replication-group)
- [Replication group dangling references](https://docs.snowflake.com/en/sql-reference/functions/replication_group_dangling_references)
- [Compliance results contract](compliance-results-contract.md)
- [Sessions 36–39 learning plan](../learning_plan/governance-state-sessions.md)

## DCM preferred deployment path (ARCH-022–023)

Apply [native DCM governance](dcm-governance.md) to the release workflow above. Native PLAN/DEPLOY replaces hand-built diff/apply tooling for supported code-owned resources, not the three-way provenance/authority and target-approval guard. Preserve the explicit allowlisted supplement for classification profiles, classifiers, tag-policy bindings and unsupported operations. DCM definitions omitted from a previously managed project may cause drops/revokes/detachments; the explicit-removal guard applies to native changesets too. Verify exact target identity, plan freshness, supported properties, role/ownership and post-deploy effective behavior. Never let DCM, dbt and steward/classifier processes write the same property/association. Separate project by environment/ownership boundary, retain immutable deployment evidence references and fresh destination run evidence; no replication or export of derived tags as deployment intent.
