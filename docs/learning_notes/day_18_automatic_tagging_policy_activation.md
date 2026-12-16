# Session 18 — Automatic tagging and policy activation

## Assessment and evidence
95/100: Q1 B (20/20), Q2 A,C,D,F,G,H,I,K (40/40), Q3 35/40. Learner proposed restricted staging, compatible numeric masks, conflict reports, expand–migrate–contract and plan-level RBAC/RAP. Refine ON_CONFLICT (propagation only), trusted plan membership (classification is discovery), and explicit publication gate. No learner-reported exceptions in final submission; earlier SHOW PARAMETERS returned no rows. Background execution, individual security test results, telemetry payload and committed SQL remain unverified.

## Central control plane
LAB_GOVERNANCE_DB owns reusable TAGS, CLASSIFICATION, POLICIES, COMPLIANCE and REPORTING. Separate administrative roles and environment deployments; domain owners retain accountability. Validate cross-database cloning, sharing, replication and privileges. Session-specific tag/roles isolate experiments; production reuses enterprise taxonomy. Detection metadata is not authorization. Approved semantic mappings activate type-compatible policies; RBAC determines unmasking. Numeric columns need compatible numeric policies. Restrictive ELSE only protects columns with effective policies.

## Scope-first automation (ARCH-019)
Associate reusable profiles at database scope; schema override replaces rather than extends inherited configuration. Restricted LAB_AFFILIATION_DB has ONBOARDING and CORE inheriting MEMBER_PROFILE; REVIEW overrides with auto_tag false. Create three synthetic tables after association; do not call SYSTEM$CLASSIFY for these fixtures. Native scheduling has initial delay; eligibility is not completion. No custom scheduler required. Use SYSTEM$SHOW_SENSITIVE_DATA_MONITORED_ENTITIES rather than SHOW PARAMETERS; inspect raw response and privilege visibility. Resolve effective associations against schema inventory. Account Usage latency and eligibility must be reconciled against timely expected inventory. Bulk schema classification is a separate capability; verify preview and custom mapping support before adoption. Iterate only for targeted remediation or evidence gaps.

## Provenance-aware reconciliation (ARCH-018)
Desired profile configuration, actual assignments and effective behavior are separate states. Manual versus classification conflict can produce TAGGING_ERROR / MANUALLY_APPLIED_VALUE_PRESENT. ON_CONFLICT is for competing propagated values, not manual classification conflicts. Manual assignment is not approval. Capture APPLY_METHOD, native event telemetry, current effective tags and policy references. Historical errors do not prove active failures. Restoring a tag manually does not restore classified provenance. Steward decides retain approved override or safely remove/reclassify under restricted access. Never remove protection automatically. Verify exact event payload and reclassification behavior in lab.

## Deployment lifecycle
Analyze semantic mapping and profile associations; inventory impacted assets and provenance; expand allowed values and compatible policies; review security regressions and overrides; reconcile full desired SET_TAG_MAP configuration; migrate through native scheduling or targeted cohort; validate actual assignments and behavioral security; contract obsolete values only after dependencies cleared. Configuration rollback is not asset rollback. Use Git for mechanisms, native UI for stewardship and outcomes. Preserve custom classifiers and existing mappings. Review-only profile requires its own classifier configuration. No blanket consumer future grants in staging.

## Assurance
AUTO-001 approved mapping; 002 effective tag; 003 type-compatible policy; 004 conflicts; 005 negative test; 006 positive test; 007 restricted unvalidated assets; 008 authorized overrides; 009 error monitoring; 010 manual override approval; 011 reconciliation; 012 provenance; 013 impact analysis; 014 post-deployment validation; 015 obsolete dependencies. Separate evidence collection and evaluation; use shared contract, run IDs, fully qualified identity, freshness, expected inventory and duplicate checks. Missing evidence UNKNOWN. Coverage view is a freshness projection, not publication assurance; LAST_DDL conservative and 30-day threshold illustrative. Direct tag inventory does not include all inherited effective assignments. Event payload paths require verification. Publication requires applicable controls PASS or explicitly authorized exceptions where permitted; mandatory security FAIL/UNKNOWN blocks. Trusted affiliation mapping establishes plan membership; test RAP aliases and positive/negative isolation. No sensitive values in evidence.

## References
- https://docs.snowflake.com/en/user-guide/classify-auto
- https://docs.snowflake.com/en/user-guide/tag-based-masking-policies
- https://docs.snowflake.com/en/sql-reference/functions/system_show_sensitive_data_monitored_entities

## Handoff
Session 19 accuracy and reclassification; 23 publication; 24 evidence; 25 MVP; 26 assisted stewardship; 27 migration; 28 affiliation scale; 30 capstone. SQL is a reference implementation, not live evidence. Review mapping example before execution; exact custom semantic category must be supplied from observed results. Publication fixture intentionally blocks and does not grant access.
