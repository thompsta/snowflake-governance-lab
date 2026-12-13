# Session 12 — Collision-resistant semantic-aware masking

## Outcome and evidence
Learner completed the exercises and reported no exceptions in the final assessment (9/10). The learner adapted the correlated tag inventory into quoted, escaped literal SQL generated with LISTAGG and UNION ALL. No independent live execution of committed scripts, query IDs or CI is claimed. The generalized collector and evaluator are proposed extensions pending live validation.

## Concepts and implementation
One authoritative MASKING_PROFILE tag selects protection intent; one attached policy per supported type dispatches to semantic SQL UDFs. Descriptive classification is independent. Direct masking takes precedence over tag masking; multiple applicable tag policies can collide. Inherited tags do not guarantee type coverage. Unknown profile values default to redaction or NULL only where a policy is actually attached. Test collision and direct override in isolated fixtures; remove test overrides. Consumer and unmask roles use secondary roles NONE. Trial ACCOUNTADMIN is not a production operating role.

| Profile | Type | Behavior |
|---|---|---|
| FULL_MASK | VARCHAR/DATE | Redaction or NULL |
| EMAIL_PARTIAL | VARCHAR | First/last local character and domain |
| SSN_REDACT | VARCHAR | Invalid fixed placeholder |
| PHONE_PARTIAL | VARCHAR | Area code and last four |
| DATE_YEAR / DATE_MONTH | DATE | Generalization |
| PARTIAL_MASK | VARCHAR | Legacy; migrate before retirement |

UDFs are deterministic, independently testable and do not decide authorization. Policy owner needs appropriate function privileges. Partial masking is not HIPAA de-identification; fixed placeholders are not joinable tokens. Use approved keyed tokenization with collision handling, namespace and key lifecycle; NUMBER policies must return NUMBER. Do not deploy naive hashes of low-entropy identifiers. The synthetic fixture uses reserved example.test addresses.

## Evidence architecture
```mermaid
flowchart TD
 A[Scoped column inventory] --> B[Native tag evidence collector]
 B --> C[Run-scoped evidence and collection log]
 C --> D[Set-based control evaluator]
 E[Versioned semantic profile standard] --> D
 D --> F[Shared results and reporting]
 F --> G[Publication gate with behavioral tests]
```
The learner's generator quotes each identifier component, escapes backslashes and apostrophes in SQL literals, and uses LISTAGG to generate a UNION ALL of constant-argument function calls. Script 08 preserves this pattern. Script 09 uses per-table execution for failure isolation and bound identity values; batching is an optional optimization. Database scope is LAB_GOVERNANCE_DB; schema and explicit table list are configurable. Account-wide expansion requires a trusted database inventory and scope reconciliation. Native lineage metadata should be preferred when available and sufficiently fresh. Account Usage direct assignments are not equivalent to effective inherited tags.

Script 10 starts from column inventory, joins fully qualified identities and uses the shared contract. Unclassified columns remain UNKNOWN; the fixture is not a production classifier. Exact profile compliance differs from adequate protection (FULL_MASK can be more restrictive than DATE_YEAR). Missing tag with complete collection is FAIL; missing evidence is UNKNOWN. Snapshot evidence is not immediate assurance. Script 11 checks explicit scope, reports coverage separately and inspects policy associations. Full automated policy coverage, override detection and publication gate remain future work; no grant automation is included.

## Lifecycle and operations
Expand allowed values and compatible policy body; inventory direct/inherited dependencies; migrate and test; contract only after complete verification. Removing allowed values does not erase assignments. Keep compatibility branch until verified. Isolate consumers when safe atomic changes are unavailable. Use one run ID, explicit scope, least privilege and sanitized evidence. Collection errors require investigation/retry, not automatic steward tickets. Stewards remediate confirmed classification or profile gaps. FAIL/UNKNOWN block publication.

## Validation and remaining checks
Run scripts in order on fresh synthetic fixtures, individually for expected error statements. Existing lab data may differ from committed fixtures; use isolated fresh setup or reconcile before rerun. Expected eight UDF tests and positive/negative role tests PASS; incompatible profile redacts. Confirm collision error, direct precedence, inherited/new column behavior and missing NUMBER policy. Test collector compilation, empty scopes, missing tables, quoted identifiers, duplicate keys, collection failure and stale snapshots. Reconcile inventory visibility against authoritative scope. Do not infer a pass from an empty result. Verify edition, privileges and cost before live execution.

## Assessment
1. B (3/3).
2. A,C,D,E,F,H (3/3).
3. Proposed NUMBER policy, MEMBER_ID_TOKEN and deterministic joinable UDF, column-level email correction and steward review (3/4). Strengthen immediate containment, token security and collection failure diagnosis before steward remediation. Recollect and test before publication.

## Enterprise implications and comparison
Like Databricks governed tags and column masks, separate descriptive metadata from enforcement, but Snowflake type-specific tag policy dispatch and direct precedence require native-specific validation. Keep SQL-first; no Terraform or external service unless justified. Reuse evidence for classification, taxonomy and masking controls. ARCH-011–013 extend scope independence, collection/evaluation separation and completeness. Session 13 extends the pattern to row access; sessions 17–19 replace synthetic classification, session 23 implements preventive publication.

## References
- https://docs.snowflake.com/en/user-guide/tag-based-masking-policies
- https://docs.snowflake.com/en/sql-reference/functions/tag_references_all_columns
- https://docs.snowflake.com/en/sql-reference/functions/system_get_tag_on_current_column
- https://docs.snowflake.com/en/sql-reference/sql/execute-immediate
- https://docs.snowflake.com/en/sql-reference/functions/policy_references
