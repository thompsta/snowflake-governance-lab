# Architecture

VS Code + GitHub → reviewed SQL (interactive or CLI) → Snowflake trial with synthetic member, claims and provider data.

## Target architecture

```mermaid
flowchart TD
    A[Git standards and SQL] --> B[Native Snowflake controls]
    B --> C[Native metadata and thin evidence views]
    C --> D[Deterministic SQL evaluation]
    D --> E[Standardized compliance results]
    E --> F[Native reporting]
    E --> G[Agent skills and steward assistance]
    F --> H[Accountable remediation]
    G --> H
```

Prefer built-in controls and native monitoring before custom SQL; persist results only for justified retention or audit needs. The existing YAML/Python scorecard is an offline learning fixture, not a required live execution engine. Agents explain results and recommend reviewed changes, never determine objective status. Object tags are not protective policies. SQL scripts are not a complete migration/rollback system.

See [principles](principles.md), [results contract](compliance-results-contract.md) and [capstone](capstone.md). This is a target design, not a claim of deployment.
