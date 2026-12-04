---
id: "2026-12-03-gaps-handed-to-other-repositories"
scope: architecture
title: "ISO 12207 gaps owned by other repositories (requests)"
type: work-item
state: dropped
closed: "2026-12-04"
owner: founder
author: author / architecture-profile-12207 (sonnet)
priority: normal
created: "2026-12-03"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "work/2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md"
  - "work/2026-12-03-reverse-extraction-of-implied-requirements.md"
---

# ISO 12207 gaps owned by other repositories (requests)

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses 6.2.2, 6.3.3 (b), 6.3.5 (e), 6.4.3, 6.4.5, 6.4.7 (a), 6.4.8 (e) and 6.4.9: [`compliance/README.md`](../architecture/compliance/README.md).

These gaps are not owned by this repository; each is a request to the repository that owns the fix. This item tracks them until each has its own work item there.

- `.github`: an alternatives field in the decision form and its check (6.3.3 b); the uniform place of design in each repository and the allocation of requirements to design elements (6.4.5); a secrets scan in the check task (6.4.7, gap DG-01 of the inventory) and the feedback of implementation constraints to design (6.4.7 a); a record of integration anomalies and the interface checks across repositories (6.4.8 e); CODEOWNERS approval enforced (6.3.5 e, gap DG-03).
- `infrastructure`: sources on requirements R1 to R49 (6.4.3), the 19 pending verifications of `tests/pending.toml` (6.4.9), the needs of the target platform before Cozystack (6.2.2 a) and configuration audits beyond drift checks (6.3.5 e). The sources are in an infrastructure pull request.
- Measurement (6.3.2 a, d and 6.3.7) is [`operating-model-06`](2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md), a work item of the platform.

Done when each request has a work item in its repository and this one links them.

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): Requests to `.github`/other repositories; no other repository (items live on as give-every-repository-a-place-for-design and record-integration-anomalies)
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: no other repository is left to hand them to; the live items are records of their own
