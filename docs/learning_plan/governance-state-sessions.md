# Mandatory governance state and promotion sessions (36–39)

V12 inserts these four 60-minute SQL-first core sessions after 35 and before 23; preserve original IDs, completed lessons and optional P1–P4/D1–D4. Read [ARCH-020–021](../architecture/principles.md) and the [reference architecture](../architecture/governance-state-promotion.md). Reuse the synthetic MEMBER_PROFILE and affiliation entitlement fixtures, existing central governance mechanisms and shared results contract. Each lesson gets its own implementation, validation and learning notes PR when executed (not in this curriculum PR). No Terraform or custom metadata platform.

All lessons: 10 min concepts / 25 build / 10 validation / 5 assessment / 10 notes and PR closeout. Three final questions immediately above copyable submission. Avoid extra intermediate reporting. Record actual query IDs, relevant privileges, feature availability, source/target scope and evidence limitations; no claim of run success from a PR. Required security FAIL/UNKNOWN keeps the candidate restricted. Use synthetic data, no real customer or employer information.

## Session 36 — Governance state capture and authority

**Objective:** distinguish code-owned definitions, steward-owned approved metadata, derived native state, environment bindings and effective evidence. Produce a small portable state artifact without turning Git into another catalog.

| Min | Exercise |
|---:|---|
| 10 | Draw state authority matrix: policy code vs steward-managed comments, direct/automatic/inherited tags, contacts, ontology and runtime evidence; discuss prod-to-nonprod flow and restricted-to-public. |
| 25 | Create an isolated synthetic fixture with reviewed column comment, explicit semantic tag, inherited tag and automatically classified candidate if available. Inventory objects/columns, comments, direct and effective tags, provenance, profile settings, policy references, contacts and relevant grants using native metadata. Inspect GET_DDL against native views; collect source identity and capture run. Create allowlisted manifest containing approved changes only, baseline, desired values, logical keys, references and review status. |
| 10 | Reconcile expected vs collected fields; test missing collector privilege and unresolved identity, distinct absent/null/removal and excluded derived state; check artifact contains no sample values, secrets or sensitive text. |
| 5 | Final assessment below. |
| 10 | Save SQL, minimal sanitized fixture manifest, authority matrix, validation and learning notes in separate PR. |

**Primary deliverable:** state capture contract and reviewed change artifact for one synthetic asset; prove what cannot be exported. Proposed directory `sql/36_governance_state_capture/`.

**Acceptance:** direct vs inherited vs automatic (or UNKNOWN with reason), no replay of derived tags, explicit authority/approval, scoped identities, correct completeness/unknown cases, no access change. Optional scale extension: inventory 400 targets using set-based evidence rather than a full per-table export loop; investigate native metadata interfaces for ontology/contacts.

**Final assessment**
1. Which state is promoted through reviewed Git migrations? A. All effective tags B. Governance definitions/code-owned intent C. All source query evidence.
2. Select required manifest items: A. Logical identity B. Provenance C. Raw data sample D. Approval and baseline E. Target scope F. Explicit changes G. Source evidence reference.
3. A steward edits a description and overrides an auto-tag in restricted onboarding. Explain capture, review, ownership and why effective tag export is insufficient.

```text
Session 36 final assessment:
1.
2.
3.

Exceptions or observations:
Grade my assessment and proceed with Session 36 PR closeout.
```

## Session 37 — Environment-aware governance promotion and CI/CD

**Objective:** apply the same reviewed release across environment bindings without overwriting authorized local state or granting consumers early.

| Min | Exercise |
|---:|---|
| 10 | Account vs database scope; dependency graph, environment registry, separate deployment/steward/publisher roles, baseline/desired/actual. Discuss local and production edits. |
| 25 | Reuse 36 artifact in isolated DEV/TEST-style schemas (or approved separate synthetic accounts). Construct mapping and expected account/role assertions; build set-based three-way plan with NOOP, SET, REVIEW, UNKNOWN and reviewed UNSET cases. Apply one approved explicit change with safe SQL; deploy compatible tag/policy/profile settings in dependency order via supported SET/ALTER methods; maintain restricted access. |
| 10 | Rerun to prove idempotency; detect distinct target-approved comment and tag conflict, changed-before-apply and unknown origin; test partial failure and documented compensating change while maintaining required protection. Run scoped positive/negative authorization tests. |
| 5 | Final assessment below. |
| 10 | Save mapping, ordered SQL, dry-run plan/receipt, CI/CD diagram, validated tests and notes in PR. |

**Primary deliverable:** reviewed state-aware release plan and idempotent scoped apply path. Proposed directory `sql/37_governance_state_promotion/`. No new persistent registry/catalog is required; small fixture or versioned mapping is sufficient.

**Acceptance:** mapping and role guards; source/target separation; NOOP second run; conflict and unknown block mutations; no removal by omission; no unsupported DDL replacement; rollback/compensation and target scope checks documented; distinguish local simulation from live multi-account evidence. Optional extension: protected GitHub Actions/ADO environment approvals or Snowflake CLI deployment using scoped auth; no hosted runner credentials in lab. Rehearse a guarded legacy manual-to-classified assignment handoff and intentional steward override using the [classifier authority migration reference](../architecture/classifier-ownership-migration.md); preserve restrictive fallback and test positive/negative behavior. Where the proposed [dedicated activation pattern](../architecture/multi-tag-masking.md) is tested, distinguish versioned activation mechanism, classified semantic context and approved steward override, with fresh target policy/behavior evidence. No extra mandatory checkpoint.

**Final assessment**
1. Target differs from both baseline and desired: A. Overwrite B. Review conflict C. Remove all tags.
2. Select required release controls: A. Scope/role assertions B. Dependency ordering C. Automatic copy of prod grants D. Reviewed diff E. Current target evidence F. Idempotency and compensation G. Allowlist of mutations.
3. A profile mapping and policy signature change is released in TEST while a PROD steward edits the same field. Describe expand–migrate–contract and reconciliation before publishing.

```text
Session 37 final assessment:
1.
2.
3.

Exceptions or observations:
Grade my assessment and proceed with Session 37 PR closeout.
```

## Session 38 — Governed publication and metadata lifecycle

**Objective:** compare secure view publication, clone, move/rename and rebuild; protect the actual candidate and validate destination-specific inherited/effective state.

| Min | Exercise |
|---:|---|
| 10 | Compare publication patterns, managed-access roles and future grants. Discuss copy/inheritance of tags, policies, contacts, DMFs, grants, owner and lineage; native behavior is object/scope/version-dependent. |
| 25 | Make a restricted candidate view and a synthetic clone or moved test table in another restricted schema. Inspect actual direct/inherited assignments, policy references, grants and dependency remapping from both scopes; compare original vs target and record missing/effective protections. Apply approved intent to candidate without early consumer grants. |
| 10 | Validate no consumer access prior to release; show authorized masked/raw access, cross-plan denial, null/unknown plan handling and candidate-specific FAIL/UNKNOWN if coverage absent. In isolated synthetic scope only, demonstrate staged grant for passing candidate and recheck behavior; otherwise keep restricted. Record clone owner, purpose and expiry. |
| 5 | Final assessment below. |
| 10 | Save publication matrix, SQL, target tests, cleanup/containment plan and notes in PR. |

**Primary deliverable:** pattern decision matrix and reusable target protection regression fixture; Session 23 integrates gate, not a second custom engine. Proposed directory `sql/38_governed_asset_publication/`.

**Acceptance:** at least two native patterns observed (or documented unavailable feature with UNKNOWN); explicit target identity and fresh evidence, no blind grants or blanket clone guarantees, deny/preserve prior version on fail. Optional deep dive: CTAS/dbt replacement behavior, DMF assignment and schedule differences, object/column lineage, secure sharing, concurrent DDL race.

**Final assessment**
1. What establishes release readiness? A. Clone success B. Fresh complete target protection evidence C. Source certification tag.
2. Select required checks: A. Effective grants B. Target policy dependencies C. Inherited protections D. Copy all source grants E. Actual positive/negative tests F. Ownership/lifecycle G. Fresh readiness evidence.
3. A table is cloned out of a schema that supplied its masking protection. Explain how to prevent exposure and verify the target before publishing.

```text
Session 38 final assessment:
1.
2.
3.

Exceptions or observations:
Grade my assessment and proceed with Session 38 PR closeout.
```

## Session 39 — Multi-account architecture, replication and failover

**Objective:** separate cross-account governance metadata promotion from native data replication/DR; design supported scoped dependency and assurance strategy across Snowflake accounts.

| Min | Exercise |
|---:|---|
| 10 | Organization/accounts vs databases/schemas; compare Databricks workspace/metastore boundary; decide separate accounts vs isolated schema fallback; replication group vs failover group and sharing. |
| 25 | Create logical DEV/TEST/PROD architecture and synthetic dependency matrix for governance database, domain database, tags/policies, profiles/classifiers, roles, integrations and data. Check supported objects/edition, account authorization, refresh, dangling references and lag. If two approved synthetic accounts available, prepare reviewed minimal group SQL, run scoped test only under authorized roles and inspect native refresh/reference evidence; otherwise use local metadata fixture and design-only SQL. Do not enable failover or replicate real data. |
| 10 | Verify missing dependency fails preflight, read-only secondary limits, source/target identity and local evidence; compare required target test outcomes or mark UNKNOWN when no approved second account. Discuss authorized DR failover/failback and cleanup, cost/lag thresholds and unresolved dependencies. |
| 5 | Final assessment below. |
| 10 | Save account topology, decision matrix, dependency/refresh preflight, synthetic SQL/fixture and limitations in PR. |

**Primary deliverable:** account topology and replication-vs-promotion decision with native preflight plan; live second-account execution is optional given trial/environment constraints. Proposed directory `sql/39_account_architecture_replication/`.

**Acceptance:** explicit supported-object and edition matrix, no claim that replication is ordinary CI/CD or a cross-account CLONE; read-only replica and authorized failover distinguished; no unauthorized data movement; replication lag and native dependency failures remain visible; source PASS cannot satisfy target gate. With single-account fallback, architecture/fixture may be complete while live cross-account evidence remains UNKNOWN. Optional deep dive: approved replication refresh/DR drill in isolated accounts, independent target governance schema or group topology and cost estimation.

**Final assessment**
1. How should ordinary cross-account approved metadata changes be moved? A. Replicate all prod data B. Reviewed state-aware release C. Cross-account zero-copy clone.
2. Select replication prerequisites: A. Object/edition support B. Approved scope C. Refresh and lag checks D. Source PASS as target PASS E. Dependency resolution F. Target identity and tests G. Read-only/failover implications.
3. A replicated domain database references central tags and policies; the target lacks the classification profile and is a read-only replica. Describe a safe architecture and verification without inventing target PASS.

```text
Session 39 final assessment:
1.
2.
3.

Exceptions or observations:
Grade my assessment and proceed with Session 39 PR closeout.
```

## Downstream handoff

- 23 consumes approved manifest and fresh destination readiness with target-identity checks; refuses unresolved conflicts and security FAIL/UNKNOWN.
- 24 adds source/target run and provenance reconciliation, version/freshness and incomplete scope to evidence; 25 includes minimal release and publication fixtures in native prototype.
- 26 agents may draft state diffs and steward recommendations only; 27 exercises reviewed multi-account CI/CD, rollback and impact analysis, reusing 37.
- 28 maps new partner to stable logical asset IDs and approved destination intent; 29 independently tests publication and account-boundary assurance; 30 presents replicated vs metadata-only options, owner decisions, measured evidence and unresolved limitations.
- 33 ontology/context lifecycle continues to use approved concepts and mapped native representations, with independent access evidence; no unsupported export/import promised.
- P1–P4, D1–D4 remain optional and reuse the same state authority, target release plan and evidence semantics; no duplicate enforcement pipeline.
