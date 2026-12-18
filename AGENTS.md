# Governance lab agent instructions

Read [architecture principles](docs/architecture/principles.md), [V12 roadmap](docs/learning_plan/30-day-roadmap.md), [progress tracker](docs/learning_plan/learning-progress.md) and [results contract](docs/architecture/compliance-results-contract.md) before changing lessons.

- Preserve all completed lessons and their evidence; do not infer completion from merged PRs.
- Keep 39 self-paced SQL-first lessons, 60-minute core (10 concepts / 25 build / 10 validation / 5 assessment / 10 closeout). Optional deep dives are separate. Follow the [P1–P4 extension track](docs/learning_plan/python-extensions.md) at its specified insertion points when the learner opts in; keep separate progress and PRs. SQL remains the default live evaluation plane; Python is optional and justified by a documented benefit.
- Prefer native Snowflake features, then thin SQL views and deterministic checks. No Terraform; external infrastructure requires an explicit decision record.
- Verify feature status, edition, privileges, latency, cost and limitations against official documentation before live exercises.
- Agents explain authoritative results and propose reviewed changes; never invent evidence, override status or bypass authorization.
- Standardize evidence and reporting; evaluate native interfaces before custom applications.
- Use synthetic data, least privilege and positive/negative security tests. FAIL or UNKNOWN required protection blocks publication.
- Use three final assessment questions immediately above a copyable submission; avoid routine intermediate reporting. Record exceptions and deferred evidence.
- Each lesson PR includes implementation, validation and learning notes; store all learning notes exclusively under `docs/learning_notes/` using `day_XX_topic.md` filenames; review architecture alignment at closeout. Never claim live execution without evidence.

- Apply expand–migrate–contract to security-sensitive governance changes; prefer set-based native compliance views and separate POLICIES, COMPLIANCE and REPORTING responsibilities. See docs/architecture/native-compliance-framework.md.

- Name new SQL lesson directories `NN_descriptive_topic` (snake_case); preserve initial bootstrap directories. Format SQL for readability without changing behavior and update path references when moving files.

- Apply ARCH-011–013: scope-independent controls, separate evidence collection from evaluation, and reconcile inventory, collection failures and freshness. Use fully qualified identities and run IDs; never infer PASS from empty results.

- Treat [the native governance framework prototype](prototype/README.md) as the cumulative delivery contract: Session 23 publication gate, Session 24 evidence, Session 25 deployable MVP and review, Session 30 business demonstration. Maintain its business-friendly README and demo runbook; preserve completed sessions and native-first constraints. Do not mark prototype acceptance criteria complete without evidence.

- From Session 15, prefer native CONTACT objects and purpose-specific inheritance for accountability; separate CONTACTS administration from POLICIES. Reuse native asset inventory, lineage and policy references; retain unresolved evidence. Session 16 defines contact standards, 23 gates applicable required accountability, 25 integrates collection/reporting and 30 demonstrates inheritance. Preserve core timing.

- From Session 16, distinguish metadata completeness, semantic accuracy and steward certification. Never infer nonsensitivity from absent policies. Prefer approved domain definitions and metadata-only AI candidates; preserve manual fallback. Prefer native asset endorsement over custom certification tags; never substitute endorsement for current compliance. Evaluate native Business Ontology and comment propagation before custom infrastructure. Agents cannot self-certify or approve glossary concepts. Keep core timing.

- Follow V12 execution order: 1–19 → 31 → 32 → 20–22 → 34 → 35 → 36 → 37 → 38 → 39 → 23–26 → 33 → 27–30, retaining original lesson IDs and Python insertion points. Sessions 31–33 are mandatory domain/ontology/context lessons. Prefer native domain objects and glossary workflows before custom registries; validate domain-tag alignment, representation lifecycle and context permissions independently of data access. Verify preview availability; unavailable live evidence remains UNKNOWN. Preserve completed lessons and one-hour core timing.

- Apply the [enterprise governance operating model](docs/architecture/enterprise-governance-operating-model.md) at lesson closeout: identify capability IDs and operational implications in existing notes; Session 25 maps MVP controls to owners and metrics; Session 30 demonstrates cross-portfolio handoffs and evidence-backed capability coverage. No additional checkpoints; preserve completed evidence.

- Apply ARCH-014–017 and [agent security architecture](docs/architecture/agent-security.md). Sessions 34–35 precede publication gates; distinguish dedicated identities from delegated agents, enforce native RSS and context-aware data protection where required, validate effective behavior and fail closed on unknown context. Never attach experimental policies account-wide. Preserve completed evidence and one-hour timing.

- Apply ARCH-018–019: centrally manage reusable governance mechanisms per environment, prefer database/schema profile associations and native scheduling, reconcile assignment provenance and approved overrides before migration. Separate classification, tagging and effective security; never infer authorization from classification. Required security FAIL/UNKNOWN blocks publication. Use targeted iteration only for documented gaps; preserve 39 lessons and core timing.

- Follow the optional [D1–D4 dbt extension](docs/learning_plan/dbt-extensions.md) when requested, preferably after the core capstone. Apply the [dbt reference architecture](docs/architecture/dbt-ai-governance.md); preserve V12 order and P1–P4. AI proposes reviewed diffs, deterministic CI validates intent, Snowflake enforces and evidences security. Keep separate PRs and progress; no live claims without evidence.

- Apply ARCH-020–021 and [governance state promotion](docs/architecture/governance-state-promotion.md) via mandatory [Sessions 36–39](docs/learning_plan/governance-state-sessions.md) before Session 23. Assign one authoritative writer per field/scope; version code-owned mechanisms/intent, capture only approved steward changes, recompute derived native state, and retain fresh account-local evidence. Use an allowlisted environment mapping and guarded three-way baseline/desired/actual plans; never replay inherited or automatic assignments as direct tags or blindly promote grants/data. Prefer restricted candidates, destination-specific behavior tests and explicit approvals; unresolved security FAIL/UNKNOWN blocks release. Replication is a separately authorized data/DR path, not ordinary CI/CD. Single-account fallback does not establish live cross-account PASS. Integrate 36–39 into Sessions 23–30 and preserve prior evidence, optional tracks and timing.
