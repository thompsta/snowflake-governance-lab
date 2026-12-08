# Session 04 — Account role hierarchy

Primary interactive workflow: Snowflake VS Code extension. CLI remains useful for automation and CI.

## Implementation
Two read access roles, three functional analyst roles, seven hierarchy edges; functional roles granted to SYSADMIN. Existing table grants only; future grants and ownership changes deferred. Trial user assigned three functional roles; preserve exact quoted user object name, not login name.

## Learner-reported evidence
| Test | Expected | Result |
| --- | --- | --- |
| A1 claims reads claims | success | PASS |
| A2 claims reads members | denied | PASS |
| B1 member reads members | success | PASS |
| B2 member reads claims | denied | PASS |
| C1 enterprise reads claims | success | PASS |
| C2 enterprise reads members | success | PASS |
| D1 claims with secondary roles ALL reads members | success | PASS |
| E1 claims UPDATE | denied | PASS |

Eight of eight inspection tasks executed. RBAC-001/002/003 each returned zero exceptions; verified control status UNKNOWN pending inventory freshness and completeness. Test D uses privileged trial identity, so attribution to a particular secondary role is not isolated. No raw query IDs or independent execution evidence supplied.

## Assessment
23.5/30 (78.3%). Review transitive inheritance, active versus assigned roles, grant option, row entitlement mapping and separation of duties.

## Discoveries
Quoted identifiers preserve case; unquoted identifiers normalize to uppercase. Correct claims table is MEDICAL_CLAIMS. Validate object existence before interpreting authorization errors. SHOW GRANTS TO lists received privileges and roles; OF lists recipients. Account Usage may lag; use immediate SHOW evidence where appropriate. Zero exceptions is not sufficient for PASS.

## Follow-up architecture (design only)
Schema USAGE does not grant table SELECT. Bulk and future grants assign object privileges. Separate READ, WRITE, BUILD and ownership capabilities. Masking and row access policies independently constrain SELECT; custom unmask and row entitlement roles may be composed into functional roles, with domain/purpose scope and default-deny policies. No new policy or write roles deployed in this session.

## Reference guide

### 1. Account roles and transitive inheritance

Arrows below point from the receiving role to the role it inherits. Privileges flow in the opposite direction.

```mermaid
flowchart TD
    AA[ACCOUNTADMIN] --> SA[SECURITYADMIN]
    AA --> SY[SYSADMIN]
    SA --> UA[USERADMIN]
    SY --> FC[LAB_FR_CLAIMS_ANALYST]
    SY --> FE[LAB_FR_ENTERPRISE_ANALYST]
    SY --> FM[LAB_FR_MEMBER_ANALYST]
    FC --> AC[LAB_AR_CLAIMS_READ]
    FE --> AC
    FE --> AM[LAB_AR_MEMBER_READ]
    FM --> AM
    AC --> C[Claims CORE tables]
    AM --> M[Member CORE tables]
    AC --> W[GOVERNANCE_LAB_WH]
    AM --> W
```

PUBLIC and user assignments are omitted for clarity. Role ownership is distinct from inheritance. Creating a role does not automatically grant its privileges to the creator.

```sql
GRANT ROLE ROLE_A TO ROLE ROLE_B;
GRANT ROLE ROLE_B TO ROLE ROLE_C;
```

B and C both inherit A; A does not inherit C. An effective-access evaluator must traverse the entire hierarchy, not just immediate edges.

### 2. Assigned versus active roles

| Session configuration | Expected claims access | Expected member access |
| --- | --- | --- |
| Claims analyst, secondary NONE | Yes | No |
| Member analyst, secondary NONE | No | Yes |
| Enterprise analyst, secondary NONE | Yes | Yes |
| Claims analyst, secondary ALL (trial user) | Yes | Yes |

```sql
USE ROLE LAB_FR_CLAIMS_ANALYST;
USE SECONDARY ROLES NONE;
SELECT CURRENT_ROLE(), CURRENT_SECONDARY_ROLES(),
       IS_ROLE_IN_SESSION('LAB_AR_CLAIMS_READ'),
       IS_ROLE_IN_SESSION('LAB_AR_MEMBER_READ');
```

Secondary roles can contribute privileges to queries even when the primary role remains unchanged. Object creation authorization uses the primary role and its inherited hierarchy; newly created objects normally belong to the primary role. Test with a dedicated non-administrative identity in production-like validation.

### 3. Object privileges and scalable grants

| Scope | Examples |
| --- | --- |
| Warehouse | USAGE |
| Database | USAGE |
| Schema | USAGE, CREATE TABLE, CREATE VIEW |
| Table | SELECT, INSERT, UPDATE, DELETE |

Schema USAGE does not imply table SELECT. Existing-object bulk grants and future grants assign privileges to objects, rather than inheriting privileges from schemas. Views require their own grants.

```sql
-- Alternatives for object access (future grants deferred to Session 06).
GRANT SELECT ON TABLE LAB_CLAIMS_DB.CORE.MEDICAL_CLAIMS
    TO ROLE LAB_AR_CLAIMS_READ;
GRANT SELECT ON ALL TABLES IN SCHEMA LAB_CLAIMS_DB.CORE
    TO ROLE LAB_AR_CLAIMS_READ;
-- Design example only:
-- GRANT SELECT ON FUTURE TABLES IN SCHEMA LAB_CLAIMS_DB.CORE
--     TO ROLE LAB_AR_CLAIMS_READ;
```

### 4. Enterprise role composition (proposed, not deployed)

| Category | Purpose | Example |
| --- | --- | --- |
| FR | Business persona | FR_CLAIMS_ANALYST |
| AR | Object operations | AR_CLAIMS_READ |
| ER | Policy visibility entitlement | ER_CLAIMS_UNMASK_PHI |
| AD | Administration and ownership | AD_CLAIMS_OWNER |

These are naming conventions, not native role types. Separate READ, WRITE, BUILD, OPERATE and ownership instead of an ambiguous MANAGE role. WRITE may include INSERT, UPDATE and DELETE; BUILD may include CREATE TABLE and CREATE VIEW. Include required namespace and compute access separately. Object ownership and grant delegation warrant separate review.

```mermaid
flowchart TD
    I[Identity or Entra group] --> F[Functional account role]
    F --> A[Object access role]
    F --> R[Row entitlement role]
    F --> M[Unmask entitlement role]
    A --> G[Object grants]
    R --> P[Row access policy]
    M --> K[Masking policy]
    G --> D[Canonical claims data]
    P --> D
    K --> D
```

### 5. Policy-based visibility

```mermaid
flowchart TD
    Q[SELECT query] --> A{Object access authorized?}
    A -->|No| X[Denied]
    A -->|Yes| R[Row access policy]
    R --> M[Masking policy]
    M --> O[Authorized rows and protected values]
```

Conceptual enforcement model: Snowflake evaluates row access policies before masking policies. SELECT does not bypass either. An entitlement role can have no object grants of its own; a policy explicitly recognizes it. Mask by default and grant unmasking only for approved purposes.

Illustrative SQL, not executed or part of the Session 04 deployment:

```sql
CREATE MASKING POLICY LAB_GOVERNANCE_DB.POLICIES.PHI_STRING_MASK
AS (val STRING) RETURNS STRING ->
    CASE WHEN IS_ROLE_IN_SESSION('LAB_ER_CLAIMS_UNMASK_PHI')
         THEN val ELSE '***MASKED***' END;
-- Create the entitlement role and grant it to an approved functional role
-- before relying on it; attach the policy to an appropriate string column.
```

Avoid generic enterprise-wide unmask entitlements unless their scope is explicitly approved. Secondary roles can activate entitlements across functional personas; test combinations. For affiliated plans sharing a canonical table, a row access policy can consult a centrally governed mapping of roles to legal entity identifiers.

| Persona | Plan A rows | Plan B rows | PHI |
| --- | --- | --- | --- |
| Plan A analyst | Yes | No | Masked by default |
| Plan B analyst | No | Yes | Masked by default |
| Enterprise actuary | Yes | Yes | Masked unless separately authorized |

### 6. Evidence and governance assurance

| Evidence | Purpose |
| --- | --- |
| SHOW GRANTS TO ROLE | Direct received privileges and roles |
| SHOW GRANTS OF ROLE | Recipient roles and users |
| SHOW GRANTS TO USER | Direct role assignments |
| RESULT_SCAN | Structured processing of SHOW output |
| ACCOUNT_USAGE.GRANTS_TO_ROLES | Central grant inventory and history |
| ACCOUNT_USAGE.GRANTS_TO_USERS | User entitlement inventory |
| Behavioral tests | Actual authorized and denied operations |

Account Usage grant views may lag up to 120 minutes. GRANT_OPTION distinguishes ordinary access from authority to delegate a privilege. Use an appropriately authorized inventory identity and record evidence timestamps, scope and query IDs.

```mermaid
flowchart TD
    S[Versioned governance standard] --> E[Deterministic evaluator]
    I[Observed grants and role hierarchy] --> F{Fresh and complete?}
    F -->|No| B[Fallback to SHOW or UNKNOWN]
    F -->|Yes| T[Resolve transitive inheritance]
    T --> E
    V[Positive and negative behavioral tests] --> E
    E --> P[PASS / FAIL / UNKNOWN]
    P --> C[Compliance scorecard]
    P --> A[Steward assistant recommendations]
```

Zero exceptions alone is not proof of compliance. The three current SQL checks inspect direct grants only; recursive effective-access evaluation is deferred.

- Assessed compliance = PASS / (PASS + FAIL).
- Evidence coverage = (PASS + FAIL) / applicable controls.
- Verified compliance = PASS / applicable controls.

### 7. Operating model

| Function | Accountability |
| --- | --- |
| Data Governance | Define standards, monitor compliance, coordinate stewardship |
| Business data owners | Approve legitimate access and purpose |
| IAM | Identity lifecycle and entitlement provisioning |
| Data Engineering | Implement data-level controls |
| Security | Risk oversight, privileged access and security requirements |

Governance should not become the default administrator for every access grant. Separate approval, implementation and independent assurance.

### 8. Official references

- [Access control overview](https://docs.snowflake.com/en/user-guide/security-access-control-overview)
- [Access control privileges](https://docs.snowflake.com/en/user-guide/security-access-control-privileges)
- [GRANT privilege](https://docs.snowflake.com/en/sql-reference/sql/grant-privilege)
- [SHOW GRANTS](https://docs.snowflake.com/en/sql-reference/sql/show-grants)
- [GRANTS_TO_ROLES](https://docs.snowflake.com/en/sql-reference/account-usage/grants_to_roles)
- [GRANTS_TO_USERS](https://docs.snowflake.com/en/sql-reference/account-usage/grants_to_users)
- [IS_ROLE_IN_SESSION](https://docs.snowflake.com/en/sql-reference/functions/is_role_in_session)
- [Dynamic Data Masking](https://docs.snowflake.com/en/user-guide/security-column-ddm-intro)
- [Row Access Policies](https://docs.snowflake.com/en/user-guide/security-row-intro)
- [Tag-based masking](https://docs.snowflake.com/en/user-guide/tag-based-masking-policies)
