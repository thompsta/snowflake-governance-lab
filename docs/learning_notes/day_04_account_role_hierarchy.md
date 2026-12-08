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
