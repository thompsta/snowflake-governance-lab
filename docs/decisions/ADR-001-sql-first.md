# ADR-001: SQL-first governance lab

Status: Accepted — 2026-12-05.

Use versioned native Snowflake SQL executed with Snowflake CLI for this 30-day learning program. Terraform is intentionally out of scope. SQL scripts are not by themselves a deployment system: drift detection, rollback, promotions, role privileges and migration sequencing require separate design.
