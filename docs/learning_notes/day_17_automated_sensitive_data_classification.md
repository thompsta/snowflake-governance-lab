# Session 17 — Automated sensitive data classification

## Outcomes
Learner reported successful additive custom classification and automatic tagging, with no exceptions. Assessment: 95/100 (B; A,C,D,F,G; missed H, native scheduling). Individual query results, AI availability, cost and background scheduling evidence were not independently captured; remain UNKNOWN.

## Native architecture
Use native classification profiles for scheduling and semantic/privacy classification. Custom classifiers extend standard detection for proprietary member identifiers. AI mode is optional augmentation; compare against labeled synthetic fixtures, measuring false positives, false negatives, coverage and cost. Classification is not authorization. Trusted affiliation metadata establishes plan entitlements.

## Risk-based publication
Restricted onboarding → native classification → approved category mappings automatically tag and activate existing masking policies; ambiguous or unmapped results go to accountable stewards → deterministic compliance and positive/negative access tests → authorized publication. FAIL or UNKNOWN required protection blocks publication. Never assume absent classification means nonsensitive. The isolated DETECTED_SENSITIVITY lab tag does not itself mask data.

## CI/CD
Manage mechanisms as code, outcomes natively. Deploy taxonomy and masking policies before classifiers, profiles, mappings and associations. Bootstrap profiles once; use native SET methods rather than replacing associated objects. Capture DESCRIBE and LIST before changes. Refresh the profile's classifier snapshot when regex changes. Supply complete intended maps and classifier sets, not assumed additive patches. Validate setter contracts and configuration in a restricted environment. Disable automatic tagging during controlled migration; reenable only after review. DDL is not assumed atomic. Roll back configuration from Git separately from existing asset tags; never remove protection blindly. Review broad APPLY TAG privileges and separate duties.

## Compliance
CLASS-001 coverage; CLASS-002 mapping accuracy; CLASS-003 effective masking; CLASS-004 freshness; CLASS-005 approved exclusions; CLASS-006 classifier snapshot synchronization; CLASS-007 unmapped categories; CLASS-008 behavioral security tests. Reuse ARCH-001–013 and shared results contract. Reconcile expected inventory, collection failures, duplicates and freshness; empty results are not PASS. Reuse earlier policy and entitlement tests. No sensitive values in evidence.

## Handoff
Session 18 expands automatic tagging and effective policy activation; Session 19 expands classifier accuracy and steward corrections. Session 23 gates publication; Session 25 integrates evidence. Native scheduling avoids custom orchestration. Preserve 35-session roadmap.

## References
- https://docs.snowflake.com/en/user-guide/classify-auto
- https://docs.snowflake.com/en/user-guide/classify-custom
- https://docs.snowflake.com/en/user-guide/classify-intro

Committed SQL is a reference implementation, not independently executed evidence.
