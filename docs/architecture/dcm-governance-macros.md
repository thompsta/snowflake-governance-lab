# Governance developer enablement — native DCM / Jinja macro reference

Status: proposed, educational, unverified in Snowflake. Extends ARCH-005, ARCH-020–023 and the [DCM architecture](dcm-governance.md). Use native Jinja macros for convenience and approved defaults, not a second desired-state language or security boundary. Prefer native DCM declarations directly when abstraction adds no value.

## Policy, default and authority

| Layer | Example | Authority / override |
|---|---|---|
| Generic primitive | attach_dmf(metric, target, columns, name, expression) | Domain engineering; required expectation, reviewed expression |
| Standard defaults | completeness_check(..., max_nulls=0, expectation_name=...) | Governance recommendation; domain can set approved nonnegative threshold/name where policy delegates |
| Mandatory control | required_plan_id(target) | Governance-owned fixed NULL_COUNT, VALUE = 0, exact semantic PLAN_ID binding or approved resolved alias; no threshold parameter |
| Exception | Observational metric, approved temporary exception | Accountable control owner approves exact asset/association, scope, rationale, version and expiry; independent reconciliation, not a macro escape flag |

Mandatory critical-attribute policy is separate from the macro and cannot be loosened by runtime/environment variables or a different generic macro. Verify logical attribute mappings and canonical grain; a non-null PLAN_ID never establishes affiliation or entitlement. Sensitive derived state stays with native classification; dbt remains authority for model lifecycle and own tests. One writer per DCM binding, expectation and schedule. Macro versions and policy versions are independently reviewed and promoted. Global Jinja macros are visible across definitions in sources/macros; do not import dbt exceptions.raise_compiler_error or assume DCM offers the same API. Environment-specific target names via manifest defaults/configuration are distinct from policy thresholds; restrict runtime overrides, verify resolved target and pin approved inputs.

## Reference flow

```mermaid
flowchart TD
  P[Approved requirements and delegated defaults] --> M[Versioned DCM Jinja macros]
  M --> D[Domain definitions and approved overrides]
  D --> R[Rendered definitions and native PLAN]
  R --> G[Review syntax, expectation presence, semantics and destructive changes]
  G -->|Approved| A[Scoped DEPLOY]
  G -->|Missing, unknown or unsafe| X[Reject plan]
  A --> N[Native association and expectation inventory]
  B[dbt or other approved bindings] --> N
  N --> E[Independent scope and policy reconciliation]
  E -->|Required PASS + effective security| U[Publication]
  E -->|FAIL or UNKNOWN| K[Remain restricted / remediation]
```

## Example implementation and checks

Use the [reference starter](../../examples/dcm_governance_macros/README.md) for generic, standard-default and mandatory macros. The macro deliberately renders an unsupported DCM sentinel when required inputs are missing, rather than silently omitting the association (which could detach an existing managed binding). No documented DCM custom raise helper assumed; verify actual PLAN rejects this pattern before any DEPLOY. Macro signatures and checks aid usability; they cannot prevent bypass or ensure policy semantics. Validate rendered identifiers/ordered arguments, fully qualified metric, target, expression, schedule and role. Store approved expectation semantics (including threshold and comparison) as policy-owned intent; do not compare arbitrary expression strings as if semantically equivalent. Use a supported canonical subset where possible; ambiguous semantics UNKNOWN, review required.

**Prevention:** native DCM PLAN plus gated inspection of rendered definitions (Snowflake documents rendered output in out/plan/sources/definitions). For automation use a syntax-aware check or verified structured metadata that understands ATTACH, comments, multiline statements, expectation names/expressions and multiple expectations. No naive regex over entire files or check only for keyword EXPECTATION. If parsing/support is unknown, stop for reviewed validation. Every mandatory expected binding must exist; raw ATTACH without an expectation fails unless explicit approved exception. Also catch generic macro producing a weakened predicate, even if EXPECTATION present. Pin approved inputs and full plan/target, not just source text. PLAN is not a policy linter; TEST ALL excludes DMFs with no expectations and is preview; do not use it as coverage evidence.

**Detection:** native association-to-expectation reconciliation on REF_ID scoped to actual account, table and current association. DQ-007 proposed expectation presence control applies to designated required monitoring, not all metrics indiscriminately. Missing expectation with complete fresh authorized collection is FAIL; missing/incomplete/stale evidence UNKNOWN; matching configuration PASS only for that control. Track approved exception separately and preserve underlying missing expectation finding; expired/mismatched exceptions do not bypass. Verify correct metric signature/type, ordered binding, approved expression, active schedule and fresh measured value as separate controls. On-demand SYSTEM$EVALUATE_DATA_QUALITY_EXPECTATIONS can check configured expectations without waiting for a scheduled run; cannot establish ongoing schedule or expectation coverage, and does not replace security tests.

**Release:** mandatory FAIL/UNKNOWN blocks publication, not all nonmandatory findings. DCM omission can remove attachments; no silent skip on invalid arguments or exceptions. Review migration/handoff, compensation and fresh evidence. Compile-only failure must not touch existing live state. Never claim DCM or Jinja output has been tested until actual validation.

## Learning implementation

Session 22: [expectation coverage exercise and DCM conceptual preview](../learning_plan/session-22-dmf-expectation-extension.md), including observed Information Schema vs Account Usage schemas and on-demand results. Session 37: one small DCM project deploys valid macro definitions after PLAN, tests default/approved override/missing/blank/invalid threshold, raw bypass and mandatory weakening rejection; verifies NOOP and independent actual native inventory. Negative cases PLAN only, never deploy; DCM unavailable fallback uses reviewed native SQL and records UNKNOWN. Session 36 identifies property authority; 38 verifies bindings after replacement; 23–25 and capstone consume DQ-007 evidence and required publication gates; optional dbt extensions reuse rules rather than duplicate attachment generation. Preserve 39 sessions and one-hour core; broader CI parser/ADO integration optional.

## Official references

- [DCM files and macros](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-files)
- [DCM supported entities](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-supported-entities)
- [DCM plan troubleshooting and rendered output](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-monitor)
- [DCM pipeline TEST](https://docs.snowflake.com/en/user-guide/dcm-projects/dcm-projects-pipelines)
- [Native expectations](https://docs.snowflake.com/en/user-guide/data-quality-expectations)
- [SYSTEM$EVALUATE_DATA_QUALITY_EXPECTATIONS](https://docs.snowflake.com/en/sql-reference/functions/system_evaluate_data_quality_expectations)
- [Account Usage expectation inventory](https://docs.snowflake.com/en/sql-reference/account-usage/data_metric_function_expectations)
