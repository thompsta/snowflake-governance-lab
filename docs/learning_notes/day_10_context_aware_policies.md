# Session 10 — Context-aware masking policies

## Scope and prerequisites
SQL-first synthetic experiment following Session 09. Requires existing Plan A/B and enterprise actuary roles, member/claims/enterprise unmask roles, delegated masking administrator and lab warehouse. Run scripts in order, interactively, in the isolated lab only. They are reference scripts, not an idempotent deployment or production pipeline. Inspect existing grants, future grants, fixture row count and policy definitions before provisioning access. No RAP on this fixture: masking is isolated from row filtering. Seven distinct VARCHAR columns each receive one direct policy; MEMBER_ID is intentionally unmasked.

## Architecture
Functional account roles represent personas. CONTEXT_READ grants database/schema usage and table/view SELECT; CONTEXT_UNMASK_PII is a separate database entitlement. Enterprise account roles can inherit database roles across domains. Two identical views differ in ownership: standard owner has read access only; privileged owner initially inherits member account and database unmask entitlements. Neither owner is granted to consumers. Managed access schema ownership constrains ownership transfer; ACCOUNTADMIN is the lab schema owner, not a production recommendation.

| Policy | Authorization | Tradeoff |
| --- | --- | --- |
| PRIMARY | CURRENT_ROLE | Explicit primary persona; organizational coupling |
| SESSION | IS_ROLE_IN_SESSION | Active account entitlements; secondary roles matter |
| INVOKER | INVOKER_ROLE | Explicit invoking role; ownership-dependent |
| HIERARCHY | IS_GRANTED_TO_INVOKER_ROLE | Inherited invoking entitlement; indirect exposure or denial |
| AND | Session and hierarchy | Both conditions required, not necessarily independent |
| OR | Session or hierarchy | Alternative disclosure path; exceptional use only |
| DB_ROLE | IS_DATABASE_ROLE_IN_SESSION | Database-local entitlement; validate relative resolution |

Native comments describe each policy's architectural intent. Direct masking is one policy per column; direct policies take precedence over tag-based masking. Multiple applicable tag-based policies can conflict; investigate effective precedence and RAP signature constraints in Sessions 11–13 rather than generalizing the direct fixture check.

## Observed behavioral evidence
Learner confirmed Plan B NONE matrix and supplied ALL matrix. T = original synthetic value visible, F = not equal to original value. Columns D/S/P are direct table, standard view, privileged view.

| Policy | NONE D/S/P | ALL D/S/P |
| --- | --- | --- |
| PRIMARY | F/F/F | F/F/F |
| SESSION | F/F/F | T/T/T |
| INVOKER | F/F/T | F/F/T |
| HIERARCHY | F/F/T | F/F/T |
| AND | F/F/F | F/F/T |
| OR | F/F/T | T/T/T |
| DB_ROLE | F/F/F | T/T/T |

Correction to earlier displayed totals: NONE 3/21 clear; ALL 12/21 clear; 9 changed. Standalone ALL query: CURRENT_ROLE and INVOKER_ROLE both LAB_PLAN_B_ANALYST; session and invoker hierarchy checks both TRUE. Secondary roles included Plan A, enterprise actuary and administrative roles. In actual policy context, hierarchy remained false for direct and standard paths. Precise cause unresolved; do not extrapolate standalone diagnostics to enforcement. ALL is a broad lab identity, not representative least-privilege production access.

Plan A and actuary exercises reported complete with no exceptions; individual matrices and cross-database resolution output not supplied. Expected Plan A primary true everywhere; actuary primary false everywhere; both session and DB role true everywhere, invoker F/F/T, hierarchy and AND T/F/T, OR T/T/T. These are expectations, not independently captured evidence.

## Validation design
Learner's UNPIVOT/PIVOT query is canonical. Normalized POLICY_RESULTS supports machine assertions; pivot supports review. MAX detects any clear row, appropriate for one-row fixture and negative disclosure tests. For larger fixtures verify exact expected outputs, nulls, expected row counts and missing cases; MIN alone ignores nulls. A SQL query returning FAIL does not fail CI unless the runner checks results and exits nonzero.

## Governance principles
1. Security validation is a prerequisite for data publication.
2. Object access does not imply sensitive data authorization.
3. Architectural intent should be discoverable through native comments.
4. Metadata may be flexible, but enforcement must be deterministic.
5. Object ownership is a security boundary.
6. Normalize evidence for automation; pivot for human consumption.
7. Evaluate authorization capabilities rather than enumerate personas.
8. Validate effective authorization, not merely selected roles.
9. Validate controls in their actual enforcement context.
10. Revoke sensitive authorization independently of ownership and legitimate access.

## Preventive governance CI/CD
PR static checks: SQL, contracts, taxonomy, comments, impact. Deploy into restricted schema; inspect future grants, inherited privileges, views and shares before creating assets. Apply protections, verify effective associations and test positive/negative access via representative identities. Gate publication on required PASS; FAIL or UNKNOWN blocks. Publish only after approval; verify post-publication effective controls. Monitor drift and remediate. Central governance owns standards; platform owns execution templates; engineering implements; security reviews exceptions; stewards validate classification. Proposed MASK-002 ownership entitlement review, MASK-003 invoker authorization review, MASK-004 direct/indirect negative tests. TAG-007 policy description coverage. These are proposed controls, not deployed CI infrastructure.

## Audit and cleanup
Account Usage pending latency: UNKNOWN, not PASS. Query history is operational evidence, not proof of behavioral assertions. Textual policy-body searches are discovery signals, not semantic analysis; INVOKER_ROLE substring also matches IS_GRANTED_TO_INVOKER_ROLE.
Learner supplied privileged owner grants after revocation: USAGE on LAB_MEMBER_DB.CONTEXT_READ and OWNERSHIP on LAB_MEMBER_DB.CONTEXT_LAB.V_PRIVILEGED only. Direct unmask grants removed; transitive access and consumer denial not confirmed. Complete cleanup script and test all three consumer roles with NONE; investigate any unexpected access. Preserve Session 09 grants. Retain synthetic objects for reproducibility. No independent live SQL execution or CI validation.

## Assessment — 9/10
Q1 B (3/3); Q2 A,B,D (3/3); Q3 (3/4). Strong role separation, domain database entitlements, enterprise composition and controlled positive/negative tests. Refine: omitting invoker checks does not inherently expose data; session-based checks can protect consumers independently of view ownership. AND can deny legitimate consumers, OR can disclose via owner. Prefer domain session entitlement with least-privilege ownership; use enterprise account role to aggregate database roles. Learning complete; operational cleanup and audit pending.
