# Tag enforcement architecture and lifecycle — Sessions 11–13

Status: proposed curriculum (V7), not validated production architecture.

## Design principles

- Separate descriptive classification, domain and business tags from enforcement tags. Use one authoritative masking enforcement tag per protected column, including effective inherited assignments. Multiple descriptive tags may coexist.
- Compare a single enforcement tag with value-aware policy logic against mutually exclusive profile-specific tags. A tag value does not automatically select a different masking policy of the same data type. Validate value lookup context, missing/unknown values and performance before adopting value-aware policies.
- Reuse type-specific policies and domain entitlements; default to protection on unknown authorization. Native policy COMMENT must describe purpose, architectural characteristic, authorization scope and limitations.
- Restrict tag ownership, APPLY privileges, policy attachment and enforcement changes through delegated RBAC and review. Descriptive corrections must not silently remove protection.
- Native SQL and metadata first; introduce custom mapping or automation only for demonstrated gaps. Synthetic data only.

## Session 11 — Enterprise tag taxonomy and lifecycle management

Core (60 minutes: concepts 10, implementation 25, validation 10, assessment 5, notes/PR 10):
- Create descriptive and enforcement tag taxonomy with ownership, allowed values and comments.
- Compare explicit, inherited and propagated assignments; deliberately create a propagation value conflict and evaluate native resolution.
- Inventory effective assignments and dependencies using SHOW TAGS, DESCRIBE TAG, TAG_REFERENCES and TAG_REFERENCES_ALL_COLUMNS where supported.
- Test rename, value change, unset and retirement on disposable fixtures; record whether operations are blocked, succeed safely or change effective metadata.
- Deliverable: taxonomy and lifecycle standard with dependency inventory.

Optional deep dive: allowed-value removal, propagation configuration changes, downstream name-based references and ownership transfer.

## Session 12 — Collision-resistant tag-based masking

Core (same 60-minute structure):
- Attach reusable type-specific masking policies to approved enforcement tags; compare profile selection alternatives.
- Introduce multiple applicable masking tags, direct policy overrides and unsupported column types on synthetic assets. Distinguish tag-value conflicts from policy collisions; capture actual errors and effective associations.
- Remediate to one authoritative masking tag per protected column; test authorized and unauthorized personas, inherited tags, new columns and direct override exceptions.
- Exercise safe policy/tag migration with preflight inventory, consumer isolation, post-change behavioral tests and rollback.
- Deliverable: collision-resistant masking reference architecture and migration runbook.

Optional deep dive: tag rename/drop with attached policy, detach/replace policy, policy body changes, propagation-induced masking, migration at scale.

## Session 13 — Metadata-driven row access and enforcement assurance

Core (same 60-minute structure):
- Verify native tag-based row access availability, release status, syntax and account privileges against official documentation. If available, test native attachment, signatures, aliases, inheritance and new tables. Otherwise use GA direct RAP attachment driven by trusted metadata and document the gap.
- Keep affiliation entitlements and PLAN_ID sourced from trusted contracts, not probabilistic classification.
- Test combined masking/RAP behavior, signature overlap, missing or incompatible signature, direct overrides and positive/negative cross-plan access.
- Perform dependency impact assessment and security regression for an enforcement change; block publication on FAIL or UNKNOWN.
- Deliverable: enforcement assurance scorecard and safe publishing checklist.

Optional deep dive: multiple policy composition, cross-domain propagation, shared data and automated regression at scale.

## Lifecycle and migration runbook

1. Propose purpose, owner, scope, allowed values, policy dependencies and versioned change.
2. Inventory direct, inherited and propagated assignments, policy references, dependent views and name-based SQL/automation references. Native metadata may not expose all dependencies; document gaps.
3. Validate in isolated synthetic fixtures. Test rename, allowed-value removal, value change, unset, detach, body change, drop and propagation changes across the three lessons. Distinguish native dependency blocking from successful but unsafe operations.
4. Approve through security/governance review. Prepare rollback DDL and capture baseline effective access.
5. Deploy without an exposure window: isolate consumer access if a safe atomic transition is unavailable; do not assume multi-statement DDL is transactional or that overlapping tags are safe.
6. Verify effective policy associations, type/signature coverage and positive/negative access before restoring grants. Use dedicated restricted identities where practical; explicitly control secondary roles.
7. Monitor drift; deprecate by preventing new adoption, migrate remaining dependencies, then retire only after coverage and dependency checks pass.

## Proposed controls

| ID | Control | Target |
| --- | --- | --- |
| TAG-001 | Approved taxonomy adherence | 100% |
| TAG-002 | Tag description and ownership coverage | 100% |
| TAG-003 | Unapproved enforcement tag collisions | 0 |
| TAG-004 | Invalid tag values | 0 |
| TAG-005 | Unapproved direct masking overrides | 0 |
| TAG-006 | Sensitive columns without effective masking | 0 |
| TAG-007 | Enforcement policy description coverage | 100% |
| TAG-008 | Unapproved enforcement drift | 0 |
| TAG-009 | Required security regression pass rate | 100% |
| TAG-010 | Deprecated tags with remaining dependencies | Tracked; zero before retirement |

Use SHOW and Information Schema for immediate checks and Account Usage for historical evidence, accounting for latency and visibility. Record PASS/FAIL/UNKNOWN; missing evidence is not a pass. Never infer effective protection from tag presence alone. Record expected versus observed behavior, query evidence, edition/feature limitations and cleanup in each lesson PR. Use three final assessment questions and comprehensive notes; optional deep dives preserve the core time budget.

## Boundaries

No production DDL or custom enforcement service is authorized by this proposal. Exact Snowflake lifecycle behavior, policy composition and feature availability must be validated during implementation. Session 10 implementation remains separate; later sessions retain their existing numbering.

## Security-sensitive taxonomy changes
Require the expand–migrate–contract sequence in [Session 11 notes](../../learning_notes/day_11_tag_taxonomy.md), including impact inventory, backward-compatible policy, migration verification, rollback and positive/negative regression tests. Removing allowed values does not retroactively remove assignments.

## Session 12 semantic-aware extension
Use approved semantic profiles, deterministic SQL UDFs, type-specific policies and restrictive fallbacks. Test malformed inputs, incompatible profiles, direct overrides and missing type coverage. Collect effective tags for schema or explicit table scopes with fully qualified identities; separate collection and set-based evaluation. Track failures and reconcile expected inventory. Tokenization is a separate approved security design, not naive hashing. See [Session 12 notes](../learning_notes/day_12_tag_based_masking.md).
