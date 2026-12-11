---
id: "2026-12-09-backup-recovery-point-and-time-are-24-hours"
date: "2026-12-09"
decided: "The recovery point objective (the most data that may be lost) is 24 hours and the recovery time objective (the time to be working again) is 24 hours, for the organization's data and for the register."
words: "«si»"
supersedes: none
alternatives:
  - "Shorter objectives: not chosen, one person and a nightly backup do not need them and the budget does not pay for them."
  - "No stated objectives: not chosen, a backup without an objective cannot be tested."
authorises: []
scope: ""
class: ""
end: ""
applied_in:
  - "infrastructure/backups/"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09.

It matches the nightly encrypted backup to R2 confirmed in [the right shape from day 0](2026-12-09-the-right-shape-is-built-from-day-zero.md). A restore test that shows the 24 hours are met is the verification, and is work.

## Undo

A later decision of the founder supersedes this one.
