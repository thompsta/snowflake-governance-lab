# Python extension track (P1–P4)

Four optional, self-paced 60-minute sessions complement the 39 SQL-first core lessons. Recommended sequence: 12–19 → 31–32 → 20–22 → 34–35 → 36–39 → 23 → P1 → 24–25 → P2 → 26 → 33 → 27 → P3 → 28–29 → P4 → 30. Core completion never depends on extensions. Each extension gets its own branch (lab/p1-snowpark, etc.), implementation, validation and learning notes (docs/learning_notes/day_p1_snowpark.md, etc.), and PR. Track extension completion separately; never infer live success from a merge.

Each session: 10 min concepts, 25 build, 10 validation, 5 assessment, 10 closeout. Use three final questions (conceptual MCQ, applied MCQ/select-all, architecture judgment) immediately above copyable submission. No routine intermediate reporting.

| Session | Build | Validation and learning outcome |
| --- | --- | --- |
| P1 — Snowpark Python and notebooks | Use a Snowpark session in a notebook; query synthetic metadata using SQL and equivalent DataFrame operations. Inspect lazy evaluation and query history. | Compare result parity, pushdown, runtime versus warehouse compute, and bounded collect/to_pandas. Explain when SQL alone is preferable. |
| P2 — Python procedures and tasks | Wrap an existing compliance check in a Python stored procedure, invoke via SQL, and schedule with a native task; inspect task history and logging. | Compare owner/caller rights using dedicated least-privilege roles; test allowed and denied calls, result parity, failure handling and suspend the task after testing. |
| P3 — Python project deployment | Package a small evaluator with pinned dependencies, local uv/pytest workflow and reviewed deployment. Evaluate Code Bundles and native task execution against official docs and account availability. | Test locally, verify deployment permissions and runtime compatibility, record feature maturity and cost; use a staged Python stored procedure as fallback if bundle execution is unavailable. |
| P4 — Configuration-driven governance | Read a versioned YAML standard, validate its schema, dispatch allowlisted SQL checks and produce results conforming to the shared compliance contract. | Test PASS/FAIL/UNKNOWN, invalid config, missing evidence, safe parameterization and SQL parity; compare complexity and operational cost. Agents consume results, not determine them. |

## Guardrails

Native enforcement remains authoritative. SQL remains the preferred live evaluation plane; Python is an optional orchestration or evaluation extension only where justified. Reuse the existing POLICIES, COMPLIANCE and REPORTING boundaries and [results contract](../architecture/compliance-results-contract.md). Do not introduce duplicate audit stores, external infrastructure, or Terraform. Use synthetic data, least privilege, no secrets, bounded compute and reviewed changes. Verify official feature status, runtime, edition, privileges and cost before execution; record unavailable live evidence as UNKNOWN. No unvalidated publication. Session 30 may compare the optional Python path with the SQL baseline without adding mandatory capstone requirements.

## References to verify at session time

- https://docs.snowflake.com/en/developer-guide/snowpark/python/index
- https://docs.snowflake.com/en/developer-guide/stored-procedure/python/procedure-python-overview
- https://docs.snowflake.com/en/user-guide/tasks-intro
- https://docs.snowflake.com/en/developer-guide/code-bundles/code-bundles

Apply ARCH-020–021 when consuming state or deploying Python helpers. Use reviewed logical-to-target bindings, approved explicit changes and native evidence; do not copy effective tags or grants or build a competing catalog. Python remains optional; no additional prerequisites beyond the core sequence.
