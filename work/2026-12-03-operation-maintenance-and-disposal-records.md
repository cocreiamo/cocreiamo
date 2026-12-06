---
id: "2026-12-03-operation-maintenance-and-disposal-records"
scope: architecture
title: "ISO 12207 gap: operation support, maintenance data and disposal records"
type: work-item
state: done
owner: founder
author: author / architecture-profile-12207 (sonnet)
priority: low
created: "2026-12-03"
closed: "2026-12-06"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "strategy/stakeholders.md"
  - "decisions/2026-11-29-a-destroy-may-be-approved-in-the-platform-session.md"
  - "postmortems/README.md"
---

# ISO 12207 gap: operation support, maintenance data and disposal records

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses 6.4.12 (e, f), 6.4.13 (d, e) and 6.4.14 (a, e): [`compliance/README.md`](../architecture/compliance/README.md).

Monitoring of performance exists only for the sites and the support to the users is not stated; failure and lifetime data with their cost are not collected, and the needs of maintenance are not reported as records; no constraint of disposal reaches the requirements (what happens to a tenant's data, to a decommissioned repository, to a destroyed resource), and no disposal leaves a record.

Do: state the support route to the users; collect failures with cost from the postmortems and the incidents; add the disposal constraints (portability, erasure, retention) as stakeholder requirements and a record of every disposal (a destroy approved, a repository archived, a tenant ended).

Done when the three are written; the disposal part is due before the first tenant holds data.

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-03, author / iso12207-gaps (opus): partly done. Maintenance data: the recovery time and the cost of a problem report are read by `mise run metrics:report`, not typed; disposal: a checklist in the work item of each disposal; both in [`strategy/life-cycle-records.md`](../architecture/strategy/life-cycle-records.md). Left open for two reasons: the support route to the users cannot be written while no vertical is live, and the disposal constraints (export, erasure, retention) become stakeholder requirements only when the founder asks for them (`strategy/stakeholders.md`); the count of Renovate updates is read on the platform and is not generated.
- 2026-12-04, author / close-the-12207-profile (sonnet): partly done, left open. Disposal: the first entry is written, [`the disposal of the five old repositories`](2026-12-04-disposal-of-five-old-repositories.md) (sites, build-cache, status, publish, cocreiamo-www, deleted on 2026-12-04), in the checklist of [`strategy/life-cycle-records.md`](../architecture/strategy/life-cycle-records.md). Remains: (1) the support route to the users cannot be written while no vertical is live; (2) the disposal constraints (export, erasure, retention of a tenant's data) become stakeholder requirements only when the founder asks for them, and are due before the first tenant holds data; (3) the count of Renovate updates is read on the platform and is not generated.
- 2026-12-04, author / close-the-12207-profile (sonnet): disposal constraints done ([`the-founder-answers-the-open-questions-of-the-12207-gaps`](../architecture/decisions/2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps.md)): the requirements `a-clients-data-can-leave-at-the-end`, `a-clients-data-is-erased-when-asked` and `a-clients-data-is-kept-for-a-declared-period` in `model/stakeholder/`, and the procedure [`runbooks/ending-a-client-relationship.md`](../architecture/runbooks/ending-a-client-relationship.md); the retention period in it is a proposal until the founder confirms it. Still open: the support route to the users (no vertical is live) and the count of Renovate updates, which is read on the platform.
- 2026-12-06, author / close-the-12207-profile (opus): done, with the rest split. Maintenance data (recovery time and cost read by `mise run metrics:report`), the disposal checklist with its first entry, and the disposal constraints (three stakeholder requirements and the runbook) are written. The count of Renovate updates is read on the platform and is not generated: dropped as a record, by design. The support route to the users cannot be written while no vertical is live: [`support-route-to-the-users`](2026-12-06-support-route-to-the-users.md), `future`. Until then `conformanceByProfile` stays unsatisfied for clause 6.4.12 (e).
