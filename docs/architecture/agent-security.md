# Agent security reference architecture

Proposed reference design, not deployed or validated. SEC-09; ARCH-014–017. Native-first, SQL-first, synthetic data only.

## Layered authorization

1. RBAC: dedicated service identities with minimal roles; delegated agents may inherit human authorization. Separate human and agent unmask entitlements, preferably database roles where appropriate. Do not grant agent entitlement through broad human roles without explicit approval.
2. Restricted Session Scope (RSS): intersect RBAC with approved operations and object scopes; read/discover approved production, write only approved sandbox, restrict role switching and program execution. RSS never grants privileges.
3. Data policies: retain existing semantic tag-based masking and row access; add context only where human and agent requirements differ. Dedicated identities can use RBAC alone if effective separation is proven. Do not assume all external agents are recognized.
4. Assurance: deterministic positive/negative tests, native configuration and query/access history, shared results contract. Ontology membership does not grant data access.

Illustrative role hierarchy: CLAIMS_ANALYST inherits CLAIMS_READ and CLAIMS_PHI_HUMAN_UNMASK; CLAIMS_AI_ANALYST inherits CLAIMS_READ and only explicitly approved CLAIMS_PHI_AI_UNMASK. Affiliation entitlements remain independently required. Test secondary roles, inherited privileges, invoker/owner rights and revocation.

## Illustrative SQL patterns (verify official syntax and account availability before execution)

Use a dedicated lab test user; never attach experimental policies account-wide. Save prior policy assignments and restore on cleanup. Example based on supplied RSS screenshot:

```sql
CREATE RESTRICTED SESSION SCOPE LAB_GOVERNANCE_DB.POLICIES.AGENT_READ_ONLY_RSS AS $$
privilege_scopes:
  allowed_privileges:
    - privileges: [data read, object discovery]
      account: [all]
    - privileges: [data write]
      databases: [USER$]
$$;

CREATE SESSION POLICY LAB_GOVERNANCE_DB.POLICIES.AGENT_READ_ONLY_POLICY
  AGENT_RESTRICTED_SESSION_SCOPE =
    'LAB_GOVERNANCE_DB.POLICIES.AGENT_READ_ONLY_RSS';
```

The broad read scope is a teaching baseline, not the enterprise default: narrow to approved databases and verify supported scope syntax, role restrictions, program execution and user-policy precedence. Attach only to an isolated test user using verified syntax. Check existing session behavior and reconnect as required. Do not permit owner-rights procedure bypasses.

Example policy body for approved raw PHI access (not a complete deployment):

```sql
CASE
  WHEN SYS_CONTEXT('SNOWFLAKE$CURRENT', 'IS_AGENT_ACTIVATED')::BOOLEAN = TRUE
    AND IS_ROLE_IN_SESSION('CLAIMS_PHI_AI_UNMASK') THEN val
  WHEN SYS_CONTEXT('SNOWFLAKE$CURRENT', 'IS_AGENT_ACTIVATED')::BOOLEAN = FALSE
    AND IS_ROLE_IN_SESSION('CLAIMS_PHI_HUMAN_UNMASK') THEN val
  ELSE NULL
END
```

Unknown context masks by default. An ordinary external connection reporting FALSE is not proof of human execution: enforce approved authentication and dedicated least-privilege identities separately. Evaluate native SQL authorization UDF wrapping the CASE (return TRUE/FALSE rather than val); adopt only after direct-versus-UDF context, database-role and invoker tests establish equivalence. Preserve type-specific masking and tokenization. Public data need not use agent context; example defaults: email partial, member ID tokenized, PHI separately entitled, SSN and compensation never raw to agents. These are proposed requirements, not legal mandates. Row policies must preserve affiliation isolation even with agent unmask entitlement.

## Session 34 — Agent identity, RBAC and RSS (60 min)

- 10 concepts: delegated vs dedicated identities, supported agent activation, predefined/custom RSS, user/account policy precedence, role and operation ceilings.
- 25 build: isolated synthetic claims fixture, dedicated test identity and roles; inspect native context; configure approved read-only production and sandbox writes; restrict role switching and program execution using verified syntax.
- 10 validate: human and recognized agent reads, denied production writes, allowed sandbox writes only with RBAC, denied unapproved DB, secondary/inherited role paths, user override and owner-rights procedure indirect write. Use small fixtures; extended matrix optional. Capture unavailable cases as UNKNOWN.
- 5 assessment: distinguish RSS/RBAC; select bypass tests; explain delegated vs dedicated identity decision.
- 10 closeout: implementation, validation, notes and PR; restore test-user configuration. Primary deliverable: reproducible native session security fixture.

## Session 35 — Agent-aware data protection and assurance (60 min)

- 10 concepts: context-sensitive policy requirements, human/agent entitlements, fail-closed unknown, UDF and invoker context.
- 25 build: adapt existing tag-based masking fixture for human-only and separately approved agent raw access; compare direct and UDF authorization; retain row access and test dedicated identity alternative.
- 10 validate: human entitled/raw, human unentitled/masked, delegated agent with human entitlement only/masked, agent explicitly entitled/raw where approved, always-masked profile, cross-plan denial, unknown context masked, secondary roles and view/UDF context. Inspect native audit evidence; pending latency UNKNOWN.
- 5 assessment: identify when context is required; select effective protection tests; explain centralized policy versus RBAC design.
- 10 closeout: implementation, validation, notes and PR. Primary deliverable: reusable agent-aware protection and assurance fixture.

Do not simulate agent activation and claim live PASS. If CoCo or supported agent identity is unavailable, use conceptual expected-result fixtures and mark live checks UNKNOWN. Verify edition, region, privileges, syntax, costs and feature status against current official Snowflake docs before execution.

## Control catalog

| ID | Requirement | Evidence |
|---|---|---|
| AGT-001 | Approved RSS for applicable sessions | Effective session policy and scope inventory plus behavior |
| AGT-002 | Production writes denied | Negative DML/DDL and positive sandbox test |
| AGT-003 | Sensitive raw data separately authorized | Human/agent masking matrix |
| AGT-004 | No inherited privilege bypass | Role hierarchy, secondary roles, switching tests |
| AGT-005 | Approved external identity establishes intended context | Authentication configuration and observed context; dedicated RBAC alternative explicitly scoped |
| AGT-006 | User overrides authorized | Account/user policy inventory and effective precedence |
| AGT-007 | Affiliation isolation preserved | Positive and negative row access tests |
| AGT-008 | Agent activity auditable | Native query/access history and supported identity attribution |
| AGT-009 | Indirect execution cannot bypass scope | Owner-rights procedure and tool authorization tests |

Use shared PASS/FAIL/UNKNOWN contract, scoped applicability and evidence freshness. No raw sensitive values in evidence. Required FAIL/UNKNOWN blocks applicable agent-enabled publication. Session 23 gates, 24 collects, 25 reports, 27 restricts remediation, 33 verifies ontology context vs physical access, 30 demonstrates handoffs. Security & Privacy owns requirements, Governance Engineering implements, IAM/platform and cybersecurity approve identity and execution boundaries.

Version RSS, session policies, roles, masking and approved mappings in Git; deploy isolated dev, run regression matrix, review changes, promote and validate effective production configuration. No custom agent security platform. Monitor drift and exceptions; do not auto-expand entitlements.

References to verify: [Restricted Session Scope](https://docs.snowflake.com/en/user-guide/restricted-session-scope), [Agent identity](https://docs.snowflake.com/en/user-guide/agent-identity), [CREATE SESSION POLICY](https://docs.snowflake.com/en/sql-reference/sql/create-session-policy). SQL above is illustrative and unexecuted.
