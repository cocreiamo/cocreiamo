---
id: "2026-12-03-process-and-risk-review-cycle"
scope: architecture
title: "ISO 12207 gap: periodic review of the processes and of the risks"
type: work-item
state: open
owner: founder
author: author / architecture-profile-12207 (sonnet)
priority: normal
created: "2026-12-03"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "risks/README.md"
  - "work/2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md"
  - "work/2026-12-03-effectiveness-review-in-learnings-owner-and-treatment.md"
---

# ISO 12207 gap: periodic review of the processes and of the risks

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses 6.2.1 (d), 6.2.5 (d, e), 6.3.4 (f) and 6.3.8 (d, e): [`compliance/README.md`](../architecture/compliance/README.md).

The only assessment of the life cycle model and of quality is the learning cycle; there is no periodic review of whether the processes fit, no analysis of check results, and no check that every incident has a record. For risks, the register and the review cycle are written ([`risks/README.md`](../architecture/risks/README.md)), the founder approved impact and likelihood of the six new risks on 2026-12-03.

Do: state a periodic review (the founder with the copilot) of the process model, of the check results and of the risk register, using the measures of [`operating-model-06`](2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md) when they exist; add a check that every incident (an issue opened by a failed scheduled run) has a postmortem or a learning, or is closed as not needing one; impact and likelihood of all seven risks are confirmed.

Done when the first review is held and recorded, the check exists and no impact or likelihood says "to confirm".

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-03, author / iso12207-gaps (opus): partly done. The periodic review of the processes is folded into the quarterly review of the risks ([`risks/README.md`](../architecture/risks/README.md)): the register, the measures of the way of working and the incidents of the period, one meeting. Left open for two reasons: the first review has not been held (the founder with the copilot), and the check that every incident has a postmortem or a learning is a test of `cocreiamo/.github`, not a record. The impact and the likelihood of the seven risks are confirmed.
- 2026-12-04, author / close-the-12207-profile (sonnet): left open, for two reasons that need others. (1) The first review of the cycle (the founder with the copilot: the register, the measures, the failed checks and the incidents of the period) has not been held; it needs the founder's session, and impact and likelihood of all seven risks are already confirmed. (2) The check that every incident has a postmortem or a learning is a test of `shared/`, and the platform owns it; no work item for it exists yet apart from this line.
- 2026-12-04, author / close-the-12207-profile (sonnet): the founder decided that the first quarterly review is held with them in the next session ([`the-founder-answers-the-open-questions-of-the-12207-gaps`](../architecture/decisions/2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps.md)). Scheduled, not held: the record stays open until it is held and written in the Review section of each risk. The check that every incident has a postmortem or a learning remains a platform test, not yet written.
