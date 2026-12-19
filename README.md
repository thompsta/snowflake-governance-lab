# Snowflake Enterprise Data Governance Lab

Welcome! If you want to move beyond reading about data governance and actually build it, this lab is for you. Explore Snowflake Horizon Catalog and the security, metadata, quality and automation capabilities that underpin an enterprise governance program.

This is a hands-on, SQL-first learning journey using fictional healthcare data across member, claims and provider domains. You will progressively build a reference implementation while learning why each control matters, how to validate it, and what it takes to operate it at enterprise scale.

## Who this is for

- Data engineers who want practical Snowflake governance and security experience.
- Governance professionals who want to translate policies into technical controls.
- Architects and technology leaders evaluating enterprise governance patterns.
- Databricks practitioners looking to transfer their knowledge to Snowflake.

Basic SQL and Git familiarity will help. Python is introduced where useful; you do not need to be a Snowflake expert.

## Native-first governance

Leverage native Snowflake capabilities wherever they adequately satisfy enterprise governance control objectives. Introduce custom infrastructure only when a demonstrated functional, scalability, operational, or regulatory gap justifies the additional complexity. Prefer native RBAC, policies, Horizon and Account Usage before custom entitlement or audit stores.

See [architecture principles](docs/architecture/principles.md), [compliance results contract](docs/architecture/compliance-results-contract.md) and [capstone acceptance criteria](docs/architecture/capstone.md). Snowflake SQL is the preferred live evaluation plane; the existing Python evaluator remains an offline learning fixture; optional live Python extensions are documented separately.

## What you will learn

- Provision compute and data objects, manage credits and design least-privilege access.
- Explore Horizon discovery, lineage, AI-generated metadata, automated classification profiles and automatic tagging.
- Build affiliation entitlements, context-aware masking, direct row access and tag-driven ABAC; verify preview capabilities and use GA alternatives where necessary.
- Validate effective protection and prevent consumer access to unvalidated assets.
- Collect governance evidence and evaluate versioned standards with deterministic PASS/FAIL/UNKNOWN results.
- Build native ontology domains, governed business concepts and Cortex Sense context; validate domain and context permissions independently of data access.
- Explore agent skills that explain evidence-backed scorecards and recommend remediation.
- Apply change management, testing and operating-model thinking to an end-to-end governance capstone.

## Learn at your own pace

The V12 [39-lesson roadmap](docs/learning_plan/30-day-roadmap.md) is a suggested sequence, not a deadline. Four optional [Python extension sessions](docs/learning_plan/python-extensions.md) bring the expanded path to 43 hours without changing core completion. Complete several lessons in one day or spend extra time exploring a topic. Each lesson follows **Learn → Build → Validate → Reflect → Submit PR**.

Fork the repository if you want your own learning record. Create a branch for each lesson, work through the concepts, execute only the relevant reviewed scripts, capture notes and validation evidence, and submit a pull request. Use the [progress tracker](docs/learning_plan/learning-progress.md) to follow the reference implementation's progress or maintain your own.

Approach each topic through three lenses: the engineer builds and tests, the architect evaluates security and scale, and the governance leader considers accountability, adoption and measurable outcomes.

The repository includes scaffolding for later lessons. Its presence does not mean a capability has been deployed or validated. Follow the roadmap rather than executing everything at once.

## Quick start

1. Create a Snowflake Enterprise trial account.
2. Install [Snowflake CLI](https://docs.snowflake.com/en/developer-guide/snowflake-cli/installation) and [uv](https://docs.astral.sh/uv/getting-started/installation/).
3. Run `snow connection add` and name it `governance-dev`, then `snow connection test -c governance-dev`.
4. Clone and configure your environment:

```powershell
git clone https://github.com/thompsta/snowflake-governance-lab.git
cd snowflake-governance-lab
uv python install 3.12
uv sync --locked
uv run pytest
uv run python -m governance.cli
```

5. Read [setup and safety](docs/setup.md) and begin with Lesson 01. Run only the SQL required for your current lesson, after reviewing it and confirming your account and role. Use `snow sql -c governance-dev -f <file>` or an interactive SQL session.

The CLI connection and offline scorecard are separate: running the Python example evaluates synthetic fixtures, not your Snowflake account.

## Project structure

- `sql/` — SQL-first provisioning and tagging labs.
- `config/` — YAML governance standard and non-secret environment config.
- `src/governance/` — deterministic PASS/FAIL/UNKNOWN evaluator.
- `skills/` — agent skill for evidence-backed interpretation, not determination.
- `tests/` — offline tests; `.github/workflows/` — CI.
- `docs/` — [39-lesson roadmap](docs/learning_plan/30-day-roadmap.md), [architecture](docs/architecture/overview.md), and [SQL-first ADR](docs/decisions/ADR-001-sql-first.md).

**Safety:** Synthetic data only. No credentials or employer data. A tag does not itself enforce access controls. Missing evidence is UNKNOWN, not compliant. Trial credits and serverless costs must be monitored. This project is educational, not a production-ready governance framework.

## Enterprise governance operating model

The [enterprise governance operating model](docs/architecture/enterprise-governance-operating-model.md) maps technical lessons to four capability portfolios, shared engineering, federated accountability, decision rights, workflows and measurable outcomes. It is an illustrative reference design, not a claim of production readiness.

Agent security architecture: [Agent identity, session restrictions and data protection](docs/architecture/agent-security.md).

## Optional dbt + AI governance track

Four additional one-hour [D1–D4 sessions](docs/learning_plan/dbt-extensions.md) extend the 39 core lessons and four optional Python sessions (47 hours if all tracks are taken). See the [dbt + AI governance reference architecture](docs/architecture/dbt-ai-governance.md) for local Cortex Code skills, approved metadata, thin macros, native enforcement and secure publication.

## Governance state and environment promotion

Mandatory [Sessions 36–39](docs/learning_plan/governance-state-sessions.md) cover native state capture, reviewed multi-account CI/CD, controlled publication and replication/DR. Follow [ARCH-020–021 reference architecture](docs/architecture/governance-state-promotion.md): one authority per metadata field, portable approved intent, target reconciliation and fresh local evidence. The lab remains native-first and supports a single-account synthetic fallback; actual cross-account execution requires authorized isolated accounts.

## Classification and masking lifecycle

Session 19 expands native custom classifier accuracy, tag precedence, [guarded legacy-tag authority migration](docs/architecture/classifier-ownership-migration.md) and [dedicated activation with independent semantic/steward tags](docs/architecture/multi-tag-masking.md). The latter is a proposed reference pattern pending live validation; see [learning notes](docs/learning_notes/day_19_custom_classifier_accuracy.md) and [tagging cheat sheet](docs/reference/tagging-cheat-sheet.md). No raw access based solely on classifications or tags.

**Native declarative governance deployment:** [DCM Projects reference architecture](docs/architecture/dcm-governance.md) and ARCH-022–023 establish DCM as preferred for supported code-owned Snowflake resources, supplemented by native SQL for unsupported operations and dbt/steward authority boundaries. Sessions 36–39 cover adoption, plan-reviewed deployment, safe lifecycle and environment-specific verification. Deployment success is not compliance; preserve the SQL-first 39-session curriculum and independent native assurance.
