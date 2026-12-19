# Snowflake governance lab — 39-lesson roadmap (V12)

This is a self-paced curriculum, not a calendar commitment. Budget roughly 45–60 minutes per lesson, but take longer for deep dives or complete multiple lessons in one day. Request the next lesson when ready. Understanding and validated outcomes matter more than elapsed time.

## How to work through a lesson

1. Learn the concepts and compare relevant Databricks patterns.
2. Build or inspect the implementation in an isolated trial using SQL-first tooling.
3. Validate behavior and record evidence; distinguish offline tests from live execution.
4. Capture learning notes: objectives, concepts, implementation, platform comparisons, enterprise implications, discoveries, reflections, open questions and references.
5. Complete a knowledge check and submit a lesson-specific pull request for review. Merge after review; record any deferred checks explicitly.

Use a branch such as `lab/02-compute-governance`. Keep all lesson notes under `docs/learning_notes/` using `day_XX_topic.md` filenames. Track progress in [learning-progress.md](learning-progress.md). Ask for the next lesson, resume, deep dive, capture notes or finalize the current lesson as needed.

## Direction and scope

Automated enterprise data governance is the primary focus. Healthcare affiliation is the business context: assume an established fictional canonical model into which engineering maps incoming partner data, regardless of source technology. Use synthetic data only.

Preserve completed lessons and their recorded evidence, including the deferred CoCo exercise. Target 60 minutes per lesson: 10 minutes concepts, 25 implementation, 10 validation, 5 assessment, 10 notes and PR. Use three final questions (conceptual multiple choice, applied multiple choice/select-all, architecture judgment); avoid routine intermediate reporting. Prefer pipe operators for immediate SHOW-result evaluation where applicable. One primary objective and deliverable per lesson. Optional deep dives do not expand the core curriculum. SQL-first; no Terraform. Use CoCo where available, with SQL-based alternatives and explicit evidence gaps when features or privileges are unavailable.

## Native-first architecture (applies to lessons 08–39)

Leverage native Snowflake capabilities wherever they adequately satisfy enterprise governance control objectives. Introduce custom infrastructure only when a demonstrated functional, scalability, operational, or regulatory gap justifies the additional complexity. Evaluate native coverage, latency, retention, privileges, cost and operational burden before extensions. Use SHOW and Information Schema for immediate checks; Account Usage for historical evidence. Custom history, SCD2, ledgers, procedures and persisted scorecards are conditional on documented gaps, not mandatory infrastructure. Keep deterministic evaluation of unmet control objectives lightweight; prefer native monitoring and reporting. Record evidence gaps as UNKNOWN.

From lesson 11, apply the [architecture principles](../architecture/principles.md) and [results contract](../architecture/compliance-results-contract.md). SQL is the preferred live evaluation plane; the existing Python evaluator remains an offline fixture; optional live Python exercises are permitted in P1–P4. Evaluate native reporting before custom UI. Agents consume authoritative results and assist reviewed workflows. No additional mandatory checkpoints.

## Curriculum

| Lesson | Focus |
| ---: | --- |
| 1 | Trial, Snowflake CLI, VS Code, uv |
| 2 | Warehouses, credits, auto-suspend/resume, resource monitors and compute governance |
| 3 | Databases, schemas, ownership |
| 4 | Account role hierarchy |
| 5 | Database roles and grants |
| 6 | Managed access and RBAC validation (including future grants) |
| 7 | CoCo setup and fundamentals — Configure interface, permissions and safe SQL assistance; SQL fallback. |
| 8 | Direct row access and plan entitlements — Native entitlement roles and context-aware policies first; mapping-table comparison, common isolation tests, Account Usage audit and gap analysis. |
| 9 | Dynamic masking and unmasking entitlements — Direct masking, generic versus domain-specific unmask roles, PHI/PII, separation of privileges. |
| 10 | Advanced context-aware access policies — Compare CURRENT_ROLE, INVOKER_ROLE, IS_ROLE_IN_SESSION, IS_GRANTED_TO_INVOKER_ROLE and database-role equivalents where applicable; AND/OR paths, views and inherited roles. |
| 11 | Enterprise tag taxonomy and lifecycle management — Descriptive versus enforcement tags; ownership, allowed values, inheritance, propagation, conflicts, dependency inventory and retirement; define synthetic lifecycle metadata for the later clone pilot. |
| 12 | Collision-resistant tag-based masking — Authoritative enforcement tags, type coverage, direct overrides, deliberate collision tests, safe migration, semantic-aware SQL UDFs, reusable scoped evidence collection and effective masking validation. |
| 13 | Metadata-driven row access and enforcement assurance — Verify native tag-based row access availability and syntax; signatures, aliases, inheritance, new assets, direct-policy fallback, lifecycle impact and combined security regression. |
| 14 | Composable ABAC and enforcement validation — Verify restrictive/permissive composition and direct overrides; synthetic negative tests and preventive publication design. |
| 15 | Horizon Catalog, discovery and lineage — Inventory, discovery, lineage and governance visibility; compare native metadata freshness and coverage. |
| 16 | Metadata standards and AI-generated descriptions — Generate and review table/column descriptions against standards; deterministic completeness checks. |
| 17 | Automated sensitive data classification — Conventional and AI-mode native classification, semantic/privacy categories, profiles, new/existing assets, scheduling, comparative accuracy, coverage, cost and enforcement readiness. See mandatory Session 17 objectives below. |
| 18 | Automatic tagging and policy activation — Classification-to-tag mapping, automatic/manual/inherited/propagated tags, conflicts, masking activation, trusted affiliation metadata and exposure-window tests. |
| 19 | Custom classifiers, bulk enrichment and accuracy validation — Synthetic healthcare identifiers, false positives/negatives, bulk AI metadata, steward corrections and standardized coverage scorecard. |
| 20 | System Data Metric Functions — Implement system metrics. |
| 21 | Custom Data Metric Functions — Evaluate native metrics first; implement a custom metric only for an unmet quality objective. |
| 22 | DMF scheduling, expectations and monitoring — Include entitlement and PLAN_ID quality checks. |
| 23 | Affiliation contracts and security publishing gates — Versioned standards; block consumer access until signatures, tags, effective policies and negative tests pass; FAIL/UNKNOWN block. |
| 24 | Native evidence and deterministic checks — Reuse prior RBAC/RAP/ABAC validation; build a thin clone inventory using native metadata, known fixtures and ownership/expiration assertions under the shared contract. |
| 25 | Automated governance scorecard — Combine prior security and clone lifecycle results, standardize coverage and unknowns, evaluate native reporting and scheduling; persist only for justified gaps. |
| 26 | Built-in and custom CoCo governance skills — Evidence-backed interpretation and recommendations using the shared results contract; human review; manual SQL-backed fallback if CoCo unavailable. |
| 27 | SQL automation and CoCo steward assistant — SQL change management, CI, least-privilege stewardship workflow, review and standardized activity reporting; no custom orchestration required. |
| 28 | Capstone: onboard a new affiliation partner — Canonical conformance, contracts, roles, entitlements and automated discovery. |
| 29 | Capstone: cross-plan isolation, sharing and security testing — Negative tests, masking, row access, lineage and sharing including non-Snowflake partner considerations. |
| 30 | Capstone: enterprise architecture and executive readout — Consolidated evidence-backed scorecard, clone pilot, native reporting, agent skill workflow, operating model and remediation. |
| 31 | Native ontology domains and delegated governance — Domain hierarchy, ownership, role grants, contacts and domain-tag reconciliation. |
| 32 | Business ontology and glossary lifecycle — Governed concepts, relationships, representations, steward approval and semantic alignment. |
| 33 | Cortex Sense and ontology-driven governance — Governed context, agent suggestions, authorization tests and integrated capstone extension. |
| 34 | Agent identity, RBAC and Restricted Session Scope — native privilege ceilings and delegated identity tests. |
| 35 | Agent-aware data protection and assurance — reusable masking, isolation and evidence. |
| 36 | Governance state capture and authority — native inventory, provenance, approved intent and portable manifests. |
| 37 | Environment-aware governance promotion and CI/CD — logical identity, account mappings, three-way reconciliation, dependency-ordered edits and compensation. |
| 38 | Governed publication and metadata lifecycle — secure views, cloning, move/rename and rebuild; target effective protection and exposure-window tests. |
| 39 | Multi-account architecture, replication and failover — account boundaries, native scope/dependency preflight, read-only replicas, refresh and independent target assurance. |

**Execution order:** 1–19 → 31 → 32 → 20–22 → 34 → 35 → 36 → 37 → 38 → 39 → 23–26 → 33 → 27–30. Preserve existing IDs and optional Python insertion points. Sessions 31–39 are mandatory core lessons, not post-capstone electives.

**Current availability exception (2026-12-18):** Sessions 31–32 are bookmarked because the learner reports Business Ontology unavailable in the trial. Continue with 20–22 and the remaining V12 order; resume 31–32 when native access is available, before live ontology-dependent exercises. Preserve mandatory IDs, assessment requirements and UNKNOWN evidence; see [Session 31 conceptual notes](../learning_notes/day_31_ontology_domains.md).

## Mandatory domain and ontology learning objectives

### 31 — Native ontology domains and delegated governance
- Verify preview/GA status, account availability, documented SQL/UI interfaces, privileges, costs and limitations using [Business Ontology](https://docs.snowflake.com/en/user-guide/snowflake-horizon/business-ontology) and [access control](https://docs.snowflake.com/en/user-guide/snowflake-horizon/business-ontology-access-control).
- Model Member, Claims and Provider domains and subdomains independent of physical storage; compare native ontology domains, database/schema ownership, contacts and BUSINESS_DOMAIN tags.
- Exercise documented domain creation and delegated READ/SUGGEST/MODIFY/OWNERSHIP privileges where supported; test allowed/denied operations, inheritance and ownership transfer rather than assuming semantics.
- Evaluate native domain inventory and grants as authoritative registry candidates; reconcile physical asset assignments, orphaned domains and ambiguous ownership using native evidence where available. Do not assume automatic tag synchronization or policy enforcement.
- Deliverable: domain hierarchy, RBAC matrix, evidence-backed reconciliation and registry decision.

### 32 — Business ontology and glossary lifecycle
- Author synthetic healthcare terms, entities, metrics, dimensions and policies where supported; model relationships, synonyms, definitions and lifecycle.
- Bind approved concepts to supported tables, columns and semantic views; verify representation scope, stale/orphaned bindings and cross-domain reuse.
- Exercise draft/suggestion, steward review, approval, change and retirement using separate roles; compare native approval with Git-based standards and native asset endorsement.
- Deliverable: small governed ontology and representation inventory with deterministic coverage checks and steward workflow. Ontology policy concepts are not executable security policies.

### 33 — Cortex Sense and ontology-driven governance
- Verify [Cortex Sense integration](https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-sense/business-ontology), account/region/model support, context permissions, data handling and costs.
- Link approved ontology definitions to a synthetic context; evaluate AI-generated suggestions, competing definitions, provenance and review; use CoCo/context-builder only where documented and available.
- Test domain READ versus context USAGE independently, including unauthorized cross-partner concept exposure and underlying row/column access. Never infer data authorization from ontology membership.
- Reuse shared compliance contract for domain grants, representation coverage, tag alignment and context exposure; agents propose changes, stewards approve, deterministic tests determine compliance.
- Deliverable: governed context demonstration, security matrix, documented gaps and capstone handoff.

Each new lesson retains 10 min concepts / 25 build / 10 validation / 5 assessment / 10 closeout, one primary deliverable and three final questions. Use native SQL where supported and native UI where necessary. If preview features are unavailable, use a documented conceptual fixture and mark live evidence UNKNOWN; no custom catalog is required. Required security FAIL/UNKNOWN blocks publication. Keep deeper benchmarks optional.

## Optional Python extension track (39+4)

Follow [P1–P4](python-extensions.md) after sessions 23, 25, 27 and 29 respectively. Each adds one hour and a separate PR. Preserve the 39 core sessions and all mandatory capstone criteria; the expanded path totals 43 hours. Python supplements native SQL and enforcement, never replaces them.

## Mandatory tag enforcement architecture (lessons 11–13)

Follow the [tag enforcement and lifecycle curriculum](tag-enforcement-lifecycle.md). Separate descriptive metadata from authoritative enforcement assignments; demonstrate collision behavior and safe lifecycle transitions with synthetic fixtures. Require native policy comments describing architectural intent. Treat unverified protection as UNKNOWN and block publication until required security checks pass.

## Mandatory cumulative automation exercise

Create a synthetic MEMBER_ELIGIBILITY table with member ID, name, SSN, date of birth, PLAN_ID and status, without manually applying column tags. Discover, classify, automatically tag, validate masking and resolve affiliation scope from trusted contracts (not probabilistic classification), verify effective row isolation, then publish only after required protections pass. Capture asynchronous exposure-window tests and classification accuracy. Keep consumer grants off unvalidated build assets. Preview features must be verified against official documentation and account availability; use GA direct policies and controlled metadata-driven attachment if unavailable. Never infer protection from a tag alone.

## Capstone

Follow [capstone acceptance criteria](../architecture/capstone.md). Reuse incremental deliverables rather than rebuilding them in the capstone lessons 28–30.

Use a synthetic newly affiliated claims dataset already mapped to a simplified canonical model. Discover assets, classify sensitive columns, apply approved tags, propose metadata, inspect protection controls, attach quality metrics, and generate an evidence-backed compliance scorecard and stewardship recommendations. AI-generated definitions and remediation require human review; deterministic controls determine compliance. Missing evidence remains UNKNOWN.

Full ETL, production IAM, live multi-account replication/sharing deployments, clean rooms, autonomous remediation and custom applications are optional extensions, not core deliverables. Validate feature availability, cost and privileges before live execution.

The engineer builds, the architect evaluates scale/security, and the manager identifies ownership and metrics.

## Session 11 framework extension
Session 11 introduces set-based tag compliance and reporting. Session 12 tests deprecated and unrecognized tag values; session 13 extends row access evaluation; session 24 adds clone controls; session 25 consolidates results; session 30 integrates the governance framework. See [architecture](../architecture/native-compliance-framework.md). Preserve core timing; account-wide extension is optional pending live validation.

## Session 12 framework extension
Apply ARCH-011–013 to remaining lessons. Reuse fully qualified run-scoped evidence and set-based evaluators; separate collection failures from stewardship findings. Sessions 17–19 reuse semantic-to-enforcement mappings; session 23 reconciles scope and freshness before publication. Preserve core timing and optional Python track.


## Mandatory Session 17 learning objectives — conventional and AI-mode classification

- Explain native semantic and privacy categories, classification profiles, scheduling, and discovery of new and existing assets.
- Verify current AI-mode maturity, supported models/regions, edition, privileges, data handling and pricing against [official sensitive data classification documentation](https://docs.snowflake.com/en/user-guide/classify-intro) before execution. Record unavailable capabilities as UNKNOWN; use conventional native classification as the fallback, not as evidence that AI mode passed.
- Configure and execute conventional and AI-mode classification using documented native SQL interfaces and least privilege; compare results on the same synthetic healthcare fixture, including ambiguous column names, member identifiers, names, synthetic SSNs, dates of birth and nonsensitive controls.
- Compare results against explicit expected semantic/privacy labels; measure coverage, precision, recall, false positives and false negatives (especially missed sensitive columns). Record sample size, mode, profile, run ID and fully qualified asset identity; distinguish unsupported or failed collection from actual classification misses.
- Compare incremental credits and runtime using available native usage evidence; document attribution limitations and latency rather than inventing costs.
- Prepare reviewed classification-to-semantic/enforcement mappings for Session 18. Keep probabilistic classification separate from authorization: trusted contracts establish affiliation/PLAN_ID, and deterministic policies and security tests establish effective protection. No autonomous reduction of protection or consumer publication based on classifier output alone.
- Reuse ARCH-011–013 and the shared results contract; preserve native evidence and evaluate deterministically. FAIL or UNKNOWN required protection blocks publication.

### Session 17 core (60 minutes)

| Minutes | Activity |
| ---: | --- |
| 10 | Concepts, feature availability, categories, profiles and AI versus conventional mode |
| 25 | Build a small labeled synthetic fixture; run both modes and inspect profile scheduling for new/existing assets |
| 10 | Compare accuracy, coverage and available usage evidence; identify review candidates and prepare mapping handoff |
| 5 | Three-question final assessment: concepts, applied interpretation, enterprise architecture judgment |
| 10 | Capture implementation, validation and learning notes; open lesson PR |

Primary deliverable: one reproducible, SQL-first comparative classification benchmark with expected labels, observed results, documented gaps and reviewed mapping candidates. Keep consumer access restricted. If asynchronous classification or usage evidence is pending, record UNKNOWN and defer collection rather than exceeding core time or claiming success. Session 18 implements and validates automatic tagging and effective enforcement; Session 19 expands custom classifiers, bulk accuracy benchmarking and steward corrections. Optional deep dive: larger samples, repeatability across runs, cost attribution and tuning. No extra core sessions.

## Native governance framework MVP milestone

Follow the [prototype README](../../prototype/README.md) as the cumulative delivery and review contract. Session 23 implements the restricted publication gate; Session 24 consolidates evidence; Session 25 deploys and reviews the demonstrable SQL-first MVP with native tasks, shared results and reporting. Sessions 14–22 supply reusable controls; Sessions 26–30 extend and demonstrate the same framework. Preserve completed lessons, the 39-session core and optional Python track. Keep deeper deployment exercises optional rather than expanding mandatory session time. Record live evidence and limitations before claiming completion.

## Session 15 extension — native contacts and discovery

Reuse ASSET_INVENTORY_V, native bidirectional lineage and policy references for targeted reevaluation; reconcile scope and incomplete evidence. Prefer native CONTACT objects and purpose-specific inheritance over custom contact tags. Add CONTACTS schema to the existing governance database. Session 16 defines effective contact standards and reconciles proposed OWN IDs; Session 23 gates applicable required accountability; Session 25 implements scoped contact evaluation and stewardship routing; Session 30 demonstrates inherited contacts on new assets. Keep optional contacts deep dive separate from 60-minute core. See [Session 15 notes](../learning_notes/day_15_horizon_catalog_lineage.md).

## Session 16 extension
Reuse deterministic metadata evaluators and approved domain definitions; metadata-only AI candidates optional, never infer nonsensitivity from missing policies. Route review by effective contacts and missing ownership to Governance Council. Prefer native asset endorsement, not custom metadata certification. Optional Session 16 preview extension: column comment propagation and provenance; Business Ontology fundamentals are now mandatory in Sessions 31–32. Session 25 evaluates approved concept coverage, representation validity and propagation evidence; Session 26 evaluates native certification skills and reuses ontology authoring/domain RBAC from Sessions 31–32; Session 27 reuses approved definitions and steward-reviewed suggestions; Session 30 demonstrates canonical concepts across affiliations. Verify preview availability, privileges, cost and limitations; unavailable evidence UNKNOWN. Dedicated Sessions 31–33 cover ontology and context without compressing the existing lessons.

## Mandatory agent security sessions (V12)

Follow [agent security architecture](../architecture/agent-security.md) for detailed fixtures, controls and acceptance criteria. Both sessions retain 10/25/10/5/10 minute core timing and three final assessment questions. Session 34 establishes identity and session restrictions; Session 35 establishes context-aware protection and assurance. Run after 22 and before 36–39. Session 23 gates applicable agent protections; 24 collects evidence; 25 integrates AGT controls; 33 tests context versus data permissions; 27 limits remediation tools; 30 demonstrates human/agent isolation. No additional checkpoints. Unsupported features or unavailable agent activation remain UNKNOWN, never simulated PASS.

## Mandatory Sessions 31–33 extension — ontology-first domain asset discovery

Treat Business Ontology as the preferred authority for business concepts and their asset associations; retain tags for operational controls, inheritance, classification and enforcement where justified. Do not equate a concept representation with exclusive domain ownership, or ontology access with data access. Compare ontology-only, tag-only and hybrid patterns; document whether a domain tag is necessary and, if so, its derivation, accountable owner and reconciliation rules.

- Session 31: compare native domain objects with domain tags on the same synthetic Claims and Member assets. Test domain visibility and multi-domain associations. Define the distinction between accountable ownership and semantic association.
- Session 32: enumerate domain nodes using `SELECT SYSTEM$GET_GLOSSARY_TERM_LIST('CLAIMS', 'TERM');`. Inspect returned termId values, node kinds/status and actual response structure; verify whether additional filters or pagination are needed for complete coverage. For each applicable approved node, execute `SELECT SYSTEM$GET_GLOSSARY_TERM_ASSETS('<termId>', 'TABLE');` (substitute the observed ID). Compare with an empty object-type filter to inspect other supported representations. No graph-edge traversal is required for direct node-to-asset bindings; relationship traversal is a separate exercise for indirect semantic dependencies.
- Build a thin SQL-first domain-to-asset inventory using observed response shapes, safe parameter binding and iteration where necessary. Preserve domain/node/asset provenance, deduplicate fully qualified table identities, reconcile against native inventory and any required domain tags, distinguish no bindings from inaccessible/failed collection, and test shared assets, stale bindings and unbound nodes. Do not assume a single domain-wide bulk API exists; benchmark call count and latency before introducing caching or persisted inventory.
- Session 33: compare CoCo discovery of approved ontology nodes versus tag-only assets, using the same authorized role. Test indexing freshness, draft/deprecated nodes, restricted domains and underlying data permissions. Reuse ontology inventory for evidence-backed stewardship and context selection; never grant access from ontology associations.
- Session 25: reuse inventory for domain association coverage and conditional tag alignment under the existing results contract; UNKNOWN for incomplete evidence. Session 30: demonstrate cross-domain discovery and accountable ownership separately.

Official reference: [Business Ontology search in a Cortex Agent](https://docs.snowflake.com/en/user-guide/snowflake-horizon/business-ontology-search-agents). Verify feature availability, signatures, privileges, response shape and limits at execution. Preserve 39 core lessons and 60-minute format; use small fixtures in core, optional scale benchmark separately. No custom ontology registry.

## Session 18 architecture extension (ARCH-018–019)

Preserve V12 order and 39 core lessons. Session 19 tests classifier accuracy, manual conflict and reclassification after mapping changes. Session 23 gates cohort publication from restricted staging (no premature future grants). Session 24 collects effective profile associations, classification freshness, native errors and tag provenance with inventory reconciliation. Session 25 integrates AUTO controls and coverage scorecards. Session 26 assists steward conflict review without autonomous security changes. Session 27 performs provenance-aware expand–migrate–contract and rollback reconciliation. Session 28 demonstrates broad-scope affiliation onboarding and trusted plan entitlements. Session 30 demonstrates native discovery through approved publication, including numeric masking, conflict remediation and behavioral isolation. No additional mandatory checkpoints; live evidence missing remains UNKNOWN.

## Optional dbt and AI governance extension

[D1–D4](dbt-extensions.md) adds four one-hour sessions covering dbt intent, local Cortex Code skills, thin deployment macros and secure publication. The V12 39 core lessons and Python insertion points are preserved (47 hours including all optional tracks). See the [reference architecture](../architecture/dbt-ai-governance.md).

## Mandatory state, promotion and account architecture sessions (V12)

Follow [Sessions 36–39](governance-state-sessions.md) and [reference architecture](../architecture/governance-state-promotion.md). Apply ARCH-020–021. Session 36 captures native state and distinguishes field-level authority; 37 uses a guarded reviewed release plan with environment bindings and baseline/desired/actual reconciliation; 38 tests destination-specific publication patterns; 39 evaluates multi-account/replication boundaries with authorized synthetic live execution only where available. Session 23 gates actual target identity/current evidence; 24 reconciles source and target scope; 25 incorporates these fixtures; 26 proposes reviewed steward changes; 27 reuses the release plan; 28–30 demonstrate affiliation onboarding, effective publication and account-topology decisions. Keep core timing and original IDs, and do not fabricate cross-account PASS from a single-account fixture. No additional mandatory checkpoints.

## Session 19 handoff — accuracy, provenance and composable masking

Reuse [Session 19 learning notes](../learning_notes/day_19_custom_classifier_accuracy.md), [precedence lab](session-19-tag-precedence-lab.md), [classifier authority migration](../architecture/classifier-ownership-migration.md) and [dedicated activation architecture](../architecture/multi-tag-masking.md). Session 19 is closed for learning/assessment; proposed multi-tag composition requires live behavioral validation. In 36–37 distinguish activation from classifier-owned context and approved steward override; rehearse guarded expected-before migration and compensation in restricted scope. In 38 verify actual destination activation, compatible signatures and override preservation. Session 23 integrates required gate controls; 24 collects scoped current tag/provenance, policy references and test results independently from accuracy and native error histories; 25 integrates existing SQL framework; 26 routes ambiguous detections and steward conflicts to approved review; 27 rehearses dependency-aware CI/CD; 28–30 reuse restricted partner onboarding, labeled accuracy, one applicable mask per type, row/agent context and independent behavior tests; show evidence gaps explicitly. Keep V12 order, 39 core sessions, optional tracks and one-hour timings; no extra mandatory checkpoint.

## Session 20 handoff — native quality and federated monitoring

Reuse [system DMF notes](../learning_notes/day_20_system_dmfs.md), [SQL fixture](../../sql/20_system_dmfs/README.md) and [native quality architecture](../architecture/native-data-quality.md). Session 21 checks system library before custom functions; 22 adds scheduled expectations, fresh native results and risk-based costs; 23 gates mandatory quality/security for restricted candidates; 24 reconciles expected scope with actual native association, schedule, expectation and measurement evidence; 25 consolidates indicators and ownership without a parallel engine; 27 reconciles approved domain/dbt binding changes; 28–30 demonstrate canonical affiliation quality and effective security. Sessions 36–38 preserve authority, dependency sequencing and target-local evidence, especially replacement/clone schedule and bindings. Use `SET GOVERNANCE_RUN_ID = (SELECT UUID_STRING());` for new runs. Preserve V12 order and maximum one-hour core; live evidence still UNKNOWN if missing. No extra mandatory checkpoint.

## Native declarative governance deployment — ARCH-022–023

Follow [DCM reference architecture](../architecture/dcm-governance.md) and updated [Sessions 36–39](governance-state-sessions.md). DCM is preferred for supported code-owned mechanisms, not for every asset or property. Preserve existing SQL exercises and 39-session order/timing; no Terraform or new core lesson.

- 36: inventory native actual state, existing object ownership and DCM adoption eligibility; explicitly separate dbt/steward/classifier/SQL-owned fields and assess unsupported class objects and attachments.
- 37: build one minimal DCM project using native definition files/manifest and scoped PLAN/DEPLOY, repeat PLAN to establish NOOP, use approved supplemental profile/tag-policy SQL; test a destructive or conflicting plan without applying it, verify post-deploy behavior and fallback. Do not claim native coverage for unsupported preview features.
- 38: test DCM-managed associations against actual restricted dbt/recreated/clone candidates; validate omission and safe handoff semantics, independently verify protection before publication.
- 39: design environment/account-specific DCM projects, logical target mappings and deployment dependency order; distinguish metadata promotion from replication and validate account-local evidence.
- 23–25, 27–30: reuse these artifacts in publication gates, evidence, MVP and capstone; record DCM deployment receipt separately from fresh control measurements. Session 22 keeps scheduled DQ scope and previews DCM expectations as a future deployment option. Optional dbt extensions reuse code ownership and restricted build/reconciliation patterns.

## Session 22/37 handoff — native governance developer macro library

Follow [Session 22 expectation coverage extension](session-22-dmf-expectation-extension.md), [DCM macro reference](../architecture/dcm-governance-macros.md), [cheat sheet](../reference/dcm-governance-macros-cheat-sheet.md) and [macro starter](../../examples/dcm_governance_macros/README.md). In 22 capture required expectation coverage, approved expressions vs presence, current on-demand expectation evaluation, metadata schema differences and DQ-007 proposed compliance semantics. In 37 use the existing minimal DCM exercise to render generic/standard/mandatory macros, verify default and approved override, reject invalid input and raw or weakened bypass via reviewed rendered plan, deploy only an approved binding and reconcile actual native state. Preserve expected-before, omission and NOOP checks. Use SQL fallback and UNKNOWN native evidence when unavailable. Broader CI automation, libraries and parser implementation remain optional; preserve current assessment, 39-session order, 60-minute core and no extra checkpoint.
