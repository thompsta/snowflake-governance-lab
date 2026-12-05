# Snowflake Enterprise Data Governance Lab

SQL-first Snowflake Horizon Catalog training and governance-as-code reference implementation using synthetic healthcare data.

## Quick start

1. Create a Snowflake Enterprise trial account.
2. Install [Snowflake CLI](https://docs.snowflake.com/en/developer-guide/snowflake-cli/installation) and [uv](https://docs.astral.sh/uv/getting-started/installation/).
3. Run `snow connection add` and name it `governance-dev`, then `snow connection test -c governance-dev`.
4. Clone and configure your environment:

```powershell
git clone https://github.com/thompsta/snowflake-governance-lab.git
cd snowflake-governance-lab
uv python install 3.12
uv sync
uv run pytest
uv run python -m governance.cli
```

5. Read [setup and safety](docs/setup.md), review each SQL script, then execute using `snow sql -c governance-dev -f <file>` in your personal trial.

## Project structure

- `sql/` — SQL-first provisioning and tagging labs.
- `config/` — YAML governance standard and non-secret environment config.
- `src/governance/` — deterministic PASS/FAIL/UNKNOWN evaluator.
- `skills/` — agent skill for evidence-backed interpretation, not determination.
- `tests/` — offline tests; `.github/workflows/` — CI.
- `docs/` — [30-day roadmap](docs/learning_plan/30-day-roadmap.md), [architecture](docs/architecture/overview.md), and [SQL-first ADR](docs/decisions/ADR-001-sql-first.md).

**Safety:** Synthetic data only. No credentials or employer data. A tag does not itself enforce access controls. Missing evidence is UNKNOWN, not compliant. Trial credits and serverless costs must be monitored. This project is educational, not a production-ready governance framework.
