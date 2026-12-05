# Local setup and safety

Install [Snowflake CLI](https://docs.snowflake.com/en/developer-guide/snowflake-cli/installation) and [uv](https://docs.astral.sh/uv/getting-started/installation/). Run `snow connection add` (name: `governance-dev`) and `snow connection test -c governance-dev`. Run `uv python install 3.12`, `uv sync`, and `uv run pytest`.

Keep Snowflake authentication files, secrets and keys **outside Git**.

Before SQL DDL, check `snow sql -c governance-dev -q "SELECT CURRENT_ACCOUNT(), CURRENT_ROLE()"`.

Only in an isolated personal trial, review and run:

```bash
snow sql -c governance-dev -f sql/00_bootstrap/01_warehouse.sql
snow sql -c governance-dev -f sql/01_databases/01_databases.sql
snow sql -c governance-dev -f sql/03_sample_data/01_tables.sql
snow sql -c governance-dev -f sql/04_tags/01_tags.sql
```

An X-Small auto-suspending warehouse limits idle compute. Serverless classification, data metric functions and AI can consume credits beyond warehouse resource-monitor scope. The SQL has not been tested against a live account.
