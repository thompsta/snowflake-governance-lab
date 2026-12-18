# Enterprise data governance operating model

Status: reference design, not a deployed organizational model or regulatory certification. Applies to the fictional healthcare affiliation lab. The four portfolios are durable accountabilities, not mandatory departments.

## Mission and principles

Make data understood, trusted, protected and accountable. Prefer native Snowflake capabilities, then thin SQL extensions justified by a documented gap. Federate business ownership; centralize reusable controls and evidence. Automate routine work, retain human judgment for semantic approval, access authorization and risk acceptance. Require effective security before publication. Use one backlog, shared engineering practices and measurable outcomes.

See [architecture principles](principles.md), [results contract](compliance-results-contract.md), [prototype](../../prototype/README.md) and [capstone](capstone.md).

## Capability catalog and curriculum traceability

IDs are stable portfolio identifiers, not control IDs. Lesson references indicate learning coverage, not proof of deployment. Gaps are intentional where production organizational processes exceed lab scope.

| ID | Capability | Reference implementation / operating service | Lessons |
|---|---|---|---|
| META-01 | Technical inventory | Native catalog, SHOW, Information Schema, Account Usage | 3,15,24 |
| META-02 | Business semantics | Approved definitions, glossary, ontology, canonical concepts | 16,26,30,32,33,36 |
| META-03 | Domains and ownership | Domain assignment, native contacts and effective accountability | 15,16,25,31 |
| META-04 | Classification | Profiles, scheduling, AI/conventional comparison, custom classifiers | 17,19 |
| META-05 | Tag taxonomy | Allowed values, inheritance, propagation, reviewed mappings | 11,18,36,37 |
| META-06 | Lineage | Native dependencies, impact analysis, targeted reevaluation | 15,29 |
| META-07 | Metadata quality | Completeness, semantic review, AI candidates | 16,19 |
| META-08 | Stewardship and discovery | Review routing, native endorsement, catalog search | 15,16,26,27,36,37 |
| DQ-01 | Quality standards and profiling | Dimensions, thresholds, baseline and critical elements | 20–22 |
| DQ-02 | Rule library | System DMFs first, custom metrics for gaps | 20,21 |
| DQ-03 | Monitoring and observability | Scheduling, expectations, freshness and anomaly review | 22,25 |
| DQ-04 | Contracts | Canonical schema, producer-consumer expectations | 23,28 |
| DQ-05 | Issue management | Route failures to producers, verify remediation | 25,27 |
| DQ-06 | Trust and certification | Fitness-for-use review, endorsement distinct from compliance | 16,25,30 |
| SEC-01 | Access architecture | Account/database roles, managed access, future grants | 4–6 |
| SEC-02 | Entitlements | Functional and entitlement roles, contextual access | 8–10 |
| SEC-03 | Column protection | Masking, semantic UDFs, unmask entitlements | 9,10,12 |
| SEC-04 | Row protection | Direct and tag-driven policies, signatures | 8,13,14 |
| SEC-05 | Policy lifecycle | Collision prevention, safe migrations, regression tests | 11–14,18,37,38 |
| SEC-06 | Affiliation isolation and sharing | Trusted plan scope, partner access, negative tests | 23,28,29,38,39 |
| SEC-07 | Access lifecycle | Approval, provisioning, recertification, revocation | 4–6,29; production IAM integration gap |
| SEC-08 | Privacy engineering | PHI/PII handling, approved protection and de-identification patterns | 9,12,17–19; formal privacy assessment gap |
| SEC-09 | Agent identity and access governance | Agent identity, RBAC, RSS, context-aware masking and row isolation, tool authorization, audit and assurance | 34,35,23,25,27,30,33 |
| COMP-01 | Standards and controls | Versioned requirements and deterministic evaluators | 23–25 |
| COMP-02 | Continuous monitoring | Drift, coverage, scope and freshness reconciliation | 24,25 |
| COMP-03 | Evidence and audit | Native evidence, run IDs, historical results where justified | 24,25 |
| COMP-04 | Exceptions and remediation | Approved, expiring exceptions; reviewed recommendations | 26,27,30 |
| COMP-05 | Asset lifecycle | Publication, clone ownership/expiry, retirement | 23,24,30,38 |
| COMP-06 | Retention and regulatory alignment | Approved retention, legal holds, contractual requirements | Production policy/process gap; not a lab certification |
| COMP-07 | Change assurance | Impact assessment, release validation, regression | 11–14,23,27,36–39 |
| COMP-08 | Governance reporting | Scorecards, unknowns, risk and maturity | 25,30 |
| ENG-01 | Delivery and automation | SQL-first CI/CD, native tasks, repeatable deployment | 23–27,37,39 |
| ENG-02 | AI enablement | CoCo skills, reviewed proposals, SQL fallback | 7,16,26,27 |
| ENG-03 | Shared architecture and testing | Evidence contract, reusable evaluators, security tests | 8–14,23–30 |
| ENG-04 | Service operations | Runbooks, costs, failures, support and native-first evaluation | 2,17,25,27,39 |

## Team topology

```mermaid
flowchart TD
 M[Governance manager] --> A[Metadata and stewardship lead]
 M --> B[Quality and trust lead]
 M --> C[Security and privacy lead]
 M --> D[Compliance and assurance lead]
 A --- E[Shared governance engineering]
 B --- E
 C --- E
 D --- E
 E --- P[Platform / IAM / Security / Privacy / Architecture]
 E --- F[Domain owners and stewards]
 F --> G[Claims / Member / Provider / Affiliates]
```

Manager owns portfolio prioritization, staffing, stakeholder alignment and outcomes. A principal engineer owns shared technical direction; capability leads own service health, backlog, documentation and adoption. Every capability has a primary and backup owner. Domain owners approve meaning, use and quality expectations; stewards review metadata and issues; producers fix source data. Platform owns runtime reliability and infrastructure; IAM owns identity lifecycle; security/privacy/legal own their respective policy decisions; independent audit remains independent.

Illustrative staffing (including manager): 4 people = manager, metadata/quality generalist, security/compliance generalist, automation engineer; 7 = manager, principal, four portfolio engineers, analyst/coordinator; 12–15 = manager, principal, 2–3 each in metadata/quality/security, 2 compliance, automation engineer and analyst. Scale by demand, risk, coverage and skills rather than creating four management silos.

## Decision rights (RACI)

A = accountable, R = responsible, C = consulted, I = informed. G = governance, P = platform, S = security/IAM, L = privacy/legal, O = domain owner, T = steward, D = producer, U = independent audit. Named local authorities must be confirmed before adoption.

| Decision / activity | A | R | C | I |
|---|---|---|---|---|
| Governance technical standards | G | G | P,S,L,O | T,D |
| Business definition and quality threshold | O | T | G,D | P |
| Security policy and entitlement approval | S | S | O,L,G | P,D |
| Implement reusable protection framework | G | G | S,P | O |
| Platform deployment and reliability | P | P | G,S | O |
| Regulatory interpretation | L | L | S,G,O | P |
| Source data correction | O | D | T,G | P |
| Publication authorization | O | D | G,S,P | T |
| Continuous control evaluation | G | G | P,S,O | U |
| Risk exception approval | S (security) or designated risk authority | G | L,O,P | U |
| Independent assurance | U | U | G,S,L | O |

Publication authorization cannot override a failed or unknown mandatory security gate. Legal requirements cannot be waived by a technical exception. Escalate unresolved ownership to governance council; council assigns accountability rather than becoming the permanent owner.

## End-to-end service workflows

| Workflow | Trigger and steps | Owner / handoff | Evidence and failure behavior |
|---|---|---|---|
| Data product onboarding | Restricted build → inventory/contact → classify → steward review → approved tags and policies → quality → gate → publish | Producer coordinates; each portfolio supplies controls | Scope, run ID, positive/negative tests; required FAIL/UNKNOWN blocks publication |
| Classification and protection | New/changed asset → profile execution → compare expected categories → reviewed mapping → effective policy test | META-04 to SEC-03/04 | Classification accuracy, coverage, tag provenance; no probabilistic authorization or automatic reduction of protection |
| Metadata enrichment | Missing definitions → approved concept lookup → metadata-only AI candidate → steward approval → publish comment | META-07 to domain steward | Candidate provenance and review; missing ownership escalated; AI never self-certifies |
| Quality incident | Metric breach → severity → owner routing → producer fix → rerun → close | DQ-05 to producer | Metric, threshold, impact, evidence of recovery; missing evidence not PASS |
| Access change | Request → owner/policy approval → least-privilege grant → test → periodic review/revoke | SEC-07 with IAM/platform | Approved request, grant evidence, access tests; deny unauthorized requests |
| Clone lifecycle | Discover clone → resolve owner, purpose, expiry and protection → evaluate → remediate or approved disposition | COMP-05 with platform/owner | Native inventory plus justified supplemental evidence; unknown origin or expiry routed, not silently deleted |
| Control exception | Finding → impact/risk assessment → authorized decision → compensating control → expiry/retest | COMP-04 to designated risk authority | Original result preserved; exception separate from PASS; expired exception escalates |
| Policy change | Impact inventory → expand → migrate → regression → contract → monitor | SEC-05/COMP-07 with platform | Versioned policy, positive/negative tests, rollback plan; block unsafe release |

## Engineering and operating standards

Use version-controlled SQL and non-secret configuration for policy definitions, tag schemas, approved mappings, DMFs, evaluators and deployment. Promote reviewed changes through isolated environments with least-privilege service roles. Business metadata may be steward-authored in the authoritative production interface; do not overwrite approved values with stale deployment snapshots. Record provenance, approvals and change history using native evidence where adequate; reconcile drift and promote reusable definitions separately from asset-specific values. Never store real PHI, secrets or employer data in the lab.

Separate evidence collection, deterministic evaluation and reporting. Reconcile inventory, scope, freshness and collection failures. Follow the existing results contract rather than introducing a competing schema. Agents consume authorized evidence and suggest changes; humans approve sensitive changes. Prefer native UI/reporting before building applications.

Definition of done: approved requirements, named owner/backup, versioned implementation, least privilege, repeatable deployment, tests including negative security cases, evidence and known limitations, monitoring, runbook, rollback and consumer documentation.

## Operating rhythm and prioritization

| Cadence | Forum / output |
|---|---|
| Daily | Async service health, failures, incident triage |
| Weekly | One backlog planning, dependency review, 1:1 coaching |
| Biweekly | Technical design review and steward office hours |
| Monthly | Scorecard, risk/exception review, platform/security alignment |
| Quarterly | Capability maturity, OKRs, roadmap and capacity review |

One backlog: portfolio → capability ID → initiative → feature → story. Prioritize mandatory risk and contractual obligations, then impact, reach, dependencies and effort. Example capacity: 55% roadmap, 20% operations, 15% enablement, 10% learning; adjust to measured demand. Rotate operational coverage and cross-train backups. Severity and response targets are locally agreed; suspected unauthorized exposure follows the security incident process immediately.

## Measurement and maturity

Maturity: 0 absent; 1 manual; 2 standardized; 3 automated; 4 measured; 5 optimized. Score each capability with evidence, assessor, date, current/target level, gap and next action. Unknown maturity is unassessed, not zero. Do not average away critical security gaps.

| KPI | Definition | Illustrative target |
|---|---|---|
| Ownership coverage | Critical assets with valid effective owner / in-scope critical assets | 95% |
| Classification coverage | Eligible columns with fresh successful classification / eligible columns | Baseline then target |
| Sensitive recall | Correctly detected sensitive fixture columns / expected sensitive fixture columns | Risk-based; report sample size |
| Quality monitoring coverage | Critical elements with active approved metrics / critical elements | 90% |
| Secure publication | New affiliation assets passing required gates / all newly published affiliation assets | 100% |
| Automated control coverage | Priority controls with validated automated evaluation / priority controls | 90% |
| Remediation timeliness | Findings resolved within agreed severity target / due findings | Baseline then target |

Report denominator, scope, time window, UNKNOWN count and evidence freshness; do not treat zero denominator as 100%. Targets are examples, not approved commitments. Quarterly OKRs should tie measurable outcomes to initiatives and named owners.

## Reusable capability charter template

- ID / name / portfolio:
- Objective and consumers:
- Primary owner / backup / decision authority:
- Scope, exclusions and dependencies:
- Native capabilities and justified gaps:
- Trigger, workflow, handoffs and human review:
- Control IDs, evidence, tests and failure behavior:
- Service health, KPI formula, baseline and target:
- Runbook, escalation, repository and rollback:
- Current/target maturity, next initiative and review date:

Example META-04: metadata lead owns classification, security lead backs up; native profiles and approved mappings; trigger new/changed assets; compare conventional and AI mode on labeled synthetic data; measure coverage/precision/recall and unknowns; steward reviews ambiguity; security validates effective protection; no consumer grants before required controls pass. Lessons 17–19 supply implementation evidence.

## Adoption and capstone

Days 1–30: inventory services, map actual responsibilities, assess maturity and existing commitments. Days 31–60: agree decision rights, assign leads/backups, pilot clone lifecycle and prioritize gaps. Days 61–90: publish evidence-backed scorecard, establish cadence and quarterly objectives, demonstrate reusable controls.

At lesson closeout, identify relevant capability IDs and operational implications in existing notes (no extra checkpoint). Session 25 maps MVP controls to capability owners and metrics; Session 30 demonstrates affiliation onboarding, protection, quality, evidence, stewardship and remediation handoffs with a capability scorecard. Mark each capability demonstrated, partially demonstrated, deferred or organizational-only, with evidence links; never claim live execution without evidence. Preserve the V12 39 core sessions and optional Python track. Sessions 31–33 extend META-02/META-03 and ENG-02 through domain, ontology and context governance; follow the V12 execution order.

SEC-09 is owned by Security & Privacy with Governance Engineering implementing reusable native controls; IAM/platform and cybersecurity approve identity and execution boundaries. See [agent security](agent-security.md) for AGT-001–009 and evidence requirements.

## Governance state decision rights (ARCH-020–021)

Governance defines authority and required controls; domain stewards approve native business state; engineering owns designated code/model intent; platform owns scoped deployment, account bindings and replication/DR; security owns required policy/entitlement approval; authorized publisher gates access with fresh destination evidence. Conflicts route to the designated field authority and security where applicable, not automated overwrite. Use existing review/change management references. Replication is an explicit platform/security/data-owner decision. Measure approved change throughput and reconciliation time, drift/conflicts, fresh target evidence coverage, blocked publication attempts, and replica lag where applicable. Establish baseline and scope before targets. Sessions 36–39 extend the existing capability IDs, not a parallel portfolio.

## Session 19 classification and protection handoff

META-04 owns labeled classification benchmarks and native scope-level profile/map lifecycle; SEC-03 owns stable policy activation, compatible signatures and masking behavior; SEC-04 owns row isolation. Accountable domain stewards review ambiguous detections, approved descriptions and intentional restrictive exceptions under designated authority; security reviews any weakening. Platform owns restricted boundaries, deployments and native scheduling; authorized publisher acts only after fresh target PASS. Track precision/recall and unknown coverage separately from conflicts, exception review age, actual security coverage and release time. No probabilistic raw access grants, no competing writers or approval catalog. Use [authority migration](classifier-ownership-migration.md) and [multi-tag masking](multi-tag-masking.md) as proposed reference designs; any untested behavior remains UNKNOWN.
