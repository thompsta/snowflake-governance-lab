# Reference architecture — Inherited protective defaults, automatic semantic refinement and tag conflicts

Proposed design under ARCH-010–013, ARCH-018–021; not production deployment. Use synthetic fixtures in the [Session 19 extension](../learning_plan/session-19-tag-precedence-lab.md). The [quick reference](../reference/tagging-cheat-sheet.md) distinguishes documented vs open behavior.

## Decision

Use restricted managed-access onboarding schemas with a single authoritative policy-bearing masking profile tag inherited from schema and compatible per-type masking policies. Default restrictive; classification profiles map approved semantic categories to more specific values of the same tag. Unknown categories inherit restrictive default only when effective tag is present and data type has compatible policy. Prevent unknown tag values or missing policy signatures becoming allow-by-default. Classification is discovery, not authorization; unmask RBAC/entitlements, purpose, affiliation isolation and agent context remain independent policy logic. Masking strength ordering is not intrinsic to tag names.

```mermaid
flowchart TD
  A[Git approved definitions and risk hierarchy] --> B[Central governance DB per environment]
  B --> C[Restricted onboarding schema]
  C --> D[Inherited restrictive tag and type policies]
  D --> E[Native classification and approved semantic map]
  E --> F[Current effective tag value and provenance]
  L[Upstream lineage and propagating tags] --> F
  E --> G[Native tagging or classification errors]
  G --> H[Steward review of conflict and protection]
  F --> I[Native tag and policy references plus behavioral tests]
  H --> I
  I --> J{All required controls fresh PASS?}
  J -->|Yes| K[Controlled publication]
  J -->|No or unknown| C
```

| Mechanism | Ownership / purpose |
|---|---|
| Central tag definitions and approved allowed order | Governance/security, versioned per environment |
| Type-compatible masking policies | Security/platform; entitlement roles govern raw access |
| Schema default | Platform/security; restricted onboarding, no consumer future grants |
| Classification profiles/maps | Governance; scope-first associations, approved categories only |
| Steward direct assignments | Named reviewer and explicit approval; manual not inherently safe |
| Propagated values | Native lineage/data movement, observed not replayed as direct |
| Native evidence | Account-local current target scope |
| Publication | Authorized publisher with fresh independent enforcement and behavior; FAIL/UNKNOWN blocks |

## Downstream propagation

For descriptive lineage provenance use explicit user-defined propagating tags at source objects/columns. Inherited and system tags do not propagate; ensure appropriate explicit source assignment or destination default. ON_DEPENDENCY tracks source tag changes; ON_DATA_MOVEMENT for copy/rebuild/insert is not continuous. Both when required and tested. CLONE/LIKE have distinct copy behavior; inspect target policy refs and scope (Session 38).

Single-value risk hierarchy RESTRICTED > CONFIDENTIAL > INTERNAL: ALLOWED_VALUES_SEQUENCE picks highest listed present propagated value, not always global safest. Fixed RESTRICTED fallback may be conservative even for incomparable categories if policy covers it. Default CONFLICT must have restrictive fallback when policy-bearing. Version order as security-sensitive code. Changing ON_CONFLICT does not retroactively rewrite prior propagated assignments; deliberate reevaluation required. Multi-value MERGE for descriptive source lineage or overlapping obligations, not blindly for scalar masking policies or mutually exclusive modes.

Avoid multiple competing policy-bearing tags for same column/type. Direct policy precedence and multiple applicable tag-based policies are distinct from tag-value conflicts. Validate POLICY_REFERENCES and dedicated test-role queries including derived views that could execute policies twice. Propagated/classified value differing from restrictive default may weaken actual behavior; ALLOWED_VALUES_SEQUENCE is not universal precedence. If classifier and propagation target same policy-bearing tag, test both orders; otherwise separate descriptive discovery/lineage tags and authorized enforcement writer, or keep destination defaults restrictive and gate release.

## Conflict routing and deployment

- Manual vs classification: native TAGGING_ERROR/MANUALLY_APPLIED_VALUE_PRESENT. Preserve value; determine approval and required protection; keep or approve controlled removal/reclassification only in restricted scope. No assumption of complete table tagging/rollback. Background failure reconciled per object, not schema transaction.
- Inherited vs classification or propagation: documented override of inherited value. Verify signature and actual behavior; unmatched columns must retain baseline coverage.
- Manual vs propagation: direct retained; inspect PROPAGATION_SKIPPED_MANUAL_TAG. Manual not synonymous with approved.
- Classified vs propagated: no explicit universal precedence found in consulted docs; P3/P4 test; retain UNKNOWN until observed.
- Source-source conflicts: native CONFLICT telemetry/resolution; compare actual current state; historical errors are not always active failures.
- Targeted approved exclusions only where justified by risk/authority, with expiry and independent controls. Pausing propagation does not remove existing values; skipped classification hides discovery scope.

CI/CD: deploy ordered taxonomy, compatible signatures before tag assignments and profile mappings; preserve stable instances using supported setters. Review impact via native lineage/references, capture approved desired explicit state and before provenance. Never flatten inherited/derived to manual. Expand–migrate–contract; fresh account-local target evidence and role tests; no blind UNSET or presumed atomic DDL. Native scheduled reevaluation or targeted remediation for gaps. Replication separate from ordinary metadata promotion. Test clone/rebuild/move/view in Session 38 before consumer grants.

## References

- [Inheritance](https://docs.snowflake.com/en/user-guide/object-tagging/inheritance)
- [Propagation and conflicts](https://docs.snowflake.com/en/user-guide/object-tagging/propagation)
- [ALTER TAG](https://docs.snowflake.com/en/sql-reference/sql/alter-tag)
- [Multi-value tags](https://docs.snowflake.com/en/user-guide/object-tagging/multi-value-tags)
- [Classification tag maps](https://docs.snowflake.com/en/user-guide/classify-auto)
- [Classification troubleshooting](https://docs.snowflake.com/en/user-guide/classify-troubleshooting)
- [Tag-based masking](https://docs.snowflake.com/en/user-guide/tag-based-masking-policies)
- [Native state promotion](governance-state-promotion.md)

Pending actual lab evidence; verify availability, privileges, latency and supported scopes in account.
