# Native DCM governance macro starter

Proposed reference, not yet rendered or executed in Snowflake. See [architecture](../../docs/architecture/dcm-governance-macros.md), [cheat sheet](../../docs/reference/dcm-governance-macros-cheat-sheet.md) and Session 37. Copy sources/macros/data_quality.sql into a dedicated DCM project's sources/macros directory. Global macros resolve without imports. This is deliberately a starter, not a deployable project: use Session 37's actual manifest, roles, target mapping and isolated synthetic tables with valid schedules. Fixtures are outside definitions; copy one at a time, never deploy negative fixtures. Do not use the existing Session 22 table or production data.

| Test | Expected |
|---|---|
| Standard completeness default | VALUE <= 0 |
| Approved optional-email override | VALUE <= 2 and EMAIL_TOLERANCE |
| Mandatory PLAN_ID | VALUE = 0, PLAN_ID_REQUIRED |
| Unique record ID | DUPLICATE_COUNT, VALUE = 0; grain reviewed |
| Missing or whitespace expectation | PLAN rejected with sentinel or rendering/validation error |
| Invalid negative or noninteger threshold | PLAN rejected, no mutation |
| Mandatory macro unexpected override | reject rendering/CI (if Jinja runtime accepts/discards, treat as failed validation and fix guard) |
| Raw ATTACH bypass | rendered policy gate rejects; PLAN alone may accept |
| Generic valid-looking weakened PLAN_ID predicate | expectation presence passes; mandatory semantic matching fails |
| Previous managed association + invalid new inputs | reject PLAN, do not DEPLOY omission; previous live state unchanged |
| Approved observational exception | explicit scope and expiry; native evidence reports EXEMPT, not PASS |
| Same reviewed definitions redeployed | NOOP plan; verify independent native binding and behavior |

Verify Jinja test/filter support in actual DCM (standard Jinja syntax proposed), validate rendered statements and changeset. Do not assume a custom exception API; sentinel is a deliberately unsupported statement, not a Snowflake error code. Raw SQL expressions and identifiers must come from trusted reviewed code, not untrusted strings. A valid expression can still be vacuous. For production use syntax-aware validation or proven structured rendered metadata, not a regex across arbitrary SQL; fail closed on ambiguity. No new dependency or custom DCM parser is mandated. A manual reviewed PLAN gate can be used in the lab; automate only after validating reliable input.

Ownership: governance maintains versioned macro source and policies; domain teams declare admissible overrides in Git; steward/control owner approves exception with expiry; platform runs scoped PLAN/DEPLOY; native compliance independently detects missing/incorrect configuration whether or not macros are used. No native PLAN or TEST success implies complete expectation coverage.
