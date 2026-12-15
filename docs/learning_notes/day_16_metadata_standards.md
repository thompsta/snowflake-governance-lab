# Session 16 — Metadata standards and AI-generated descriptions

Assessment 8.5/10: B (3/3), A C D E F (2.5/3; missed G, failed evidence UNKNOWN), architecture (3/4). Learner proposed targeted inventory, steward review, certification tag, Governance Council ownership escalation and domain definition reuse. Critical correction: absence of policy is not evidence of nonsensitivity. Use metadata-only generation by default, require approved positive eligibility for sample data. Cortex unavailable per learner; AI generation, accuracy and cost UNKNOWN. No other exceptions reported. Individual live outcomes not independently verified.

## Metadata quality architecture

Descriptive comments, accountability contacts, semantic tags and enforcement policies are separate dimensions. Presence, structural completeness, semantic accuracy and business approval require distinct evidence. META-001 table description and META-002 column description use deterministic illustrative minimum length 10, nonblank, no placeholders, no exact name echo. META-003 business purpose/grain and META-004 semantic accuracy require contract or steward evidence; not implemented by the UDF. Version requirements and reconcile IDs against registry before deployment.

## Implementation

Run sql/16_metadata_standards/01–09; prerequisites Session 15 bootstrap, ASSET_INVENTORY_V, contacts and existing POLICIES schema. Skip 04 when Cortex unavailable. Fresh synthetic fixture only; inspect future and effective grants, no consumer access needed. 02 projects explicit column metadata from three approved databases and quoted FQNs. 03 shares SQL UDF and table/column views scoped to base tables/views. Corrected expected baseline: MEMBER_ID 'Member identifier' actually passes the structural rule (not equal to 'MEMBER ID'); DATE_OF_BIRTH passes; six other columns fail. Thus 25% initial column completeness, not 12.5% stated during lesson. This illustrates structural vs semantic difference. Table initially fails. 05 manual approved synthetic descriptions preserve DATE_OF_BIRTH; expected final table 1/1 and columns 8/8, not independently observed. 09 tests UDF fixtures. Current views only evaluate visible rows; missing scope must be represented as UNKNOWN in run-scoped evaluator. 07 reports visible-row pass rate and evidence coverage with zero denominators NULL; not enterprise coverage until expected scope reconciled.

## Native AI generation

04 preserves optional AI_GENERATE_TABLE_DESC metadata-only call, JSON capture via RESULT_SCAN and proposal comparison. Verify actual response shape, options, maturity, region, model, privileges and cost before execution; Cortex unavailable, no live confirmation. SELECT and Cortex privileges may be required; least privilege, no cross-region enablement merely for lab. Do not sample sensitive or unclassified data without approved eligibility. Metadata itself can contain sensitive information; review inputs. Do not invent uniqueness or grain: member ID may be plan-scoped. Prefer approved domain terms and canonical contracts, then AI candidates for remaining gaps. Similar names alone do not prove equivalent semantics. Preserve existing valid metadata; compare current identity/comment with reviewed proposal before update. No automatic overwrite. Manual fallback remains operational independently of AI.

```mermaid
flowchart TD
 I[Native asset and column inventory] --> E[Deterministic completeness checks]
 E --> D[Deficient assets]
 D --> T[Approved domain definitions]
 D --> A[Metadata-only AI candidates if available]
 T --> R[Steward review]
 A --> R
 R --> U[Authorized SQL update]
 U --> V[Reevaluate and record results]
```

## Accountability

OWN-001 steward, OWN-002 approver, OWN-003 support, OWN-004 security/compliance where applicable, OWN-005 approved identity/override, OWN-006 configured method. Session 15 example combines method checks with first three; standalone remaining controls deferred. Native inheritance per purpose; use GET_CONTACTS optional contact name filter for approved identity, not email comparison. Learner identified GET_CONTACTS output EMAIL, not EMAIL_DISTRIBUTION_LIST (DDL parameter). Corrected Session 15 SQL and notes. 06 checks effective contacts and adds support at schema level only after reviewing existing assignment. Missing stewardship escalates to Governance Council for domain alignment; no automatic ownership assignment. Successful complete collection with absent required contact FAIL; failed/invisible collection UNKNOWN. Configured contact is not delivery or authorization proof.

## Certification proposal

Use direct table-level METADATA_CERTIFICATION tag with PENDING_REVIEW, CERTIFIED, REVIEW_REQUIRED. No inherited/propagated certification accepted; tag is indicator not proof. 08 optional design creates tag and pending state, simulated evidence cases CURRENT PASS, CHANGED FAIL, NO_APPROVAL FAIL, MISSING_EVIDENCE UNKNOWN, PENDING FAIL. No actual approval issued. Proposed META-005 current steward certification, subject to registry review. Store minimal approved asset lifecycle identity, canonical fingerprint of reviewed table/column definitions, schema and contract version, steward identity, timestamp, expiry and approval reference only where audit gap justifies persistence. Canonical ordered serialization and hash must distinguish nulls and identifiers; validate current identity and fingerprint before publication. New columns or changed descriptions invalidate prior review; never accept inherited tag or stale fingerprint. Separate tag assignment privileges from review evidence; authorized workflow applies approved updates and tag, no broad APPLY TAG to stewards by default. Reconcile concurrency; no atomic DDL/approval claim.

```mermaid
flowchart LR
 P[Pending review] -->|Authorized approval plus evidence| C[Certified]
 C -->|Schema or metadata change| R[Review required]
 R -->|New approval| C
```

## NGF and Steward Assistant

Scheduled native inventory plus pipeline invocation discovers new and unevaluated assets. Prioritize restricted new assets and risk-ranked backlog; batch by domain, cap AI calls and measure credits/runtime, avoid regenerating all 5000 tables daily. Reuse approved definitions before AI. Route by effective steward; missing contacts to Council. Steward Assistant reads authoritative findings, suggests definitions and reviewed SQL, summarizes activity and coverage; never independently certifies or reduces protection. Existing Snowsight/Git review first, persistent queue only if justified. Track table/column completeness, semantic approval coverage, fresh certification coverage, steward coverage, unknowns, time to review and cost per accepted proposal. Baseline before targets. Session 23 gate applicable requirements, 25 consolidate run-scoped results, 26–27 steward skills, 30 demo. AI unavailability does not block deterministic controls. ARCH-001–013; no external infrastructure, no additional core sessions.

Databricks comparison: native contacts reduce need for custom ownership tags; SQL comments and catalog metadata remain comparable concepts, but feature and privilege semantics differ.

## References
- https://docs.snowflake.com/en/user-guide/sql-cortex-descriptions
- https://docs.snowflake.com/en/sql-reference/stored-procedures/ai_generate_table_desc
- https://docs.snowflake.com/en/user-guide/ui-snowsight-cortex-descriptions
- https://docs.snowflake.com/en/sql-reference/functions/get_contacts

Live SQL, AI availability beyond learner report, CI and costs not independently verified. Prototype deployment remains Sessions 23–25.
