---
id: "2026-11-28-pre-flight-task"
date: "2026-11-28"
observed_by: copilot
observed: "A repository task prints the pre-flight (identity, disk, load) read-only, so that agents do not compose it by hand."
evidence:
  - "Observed in the audit of the product session of 2026-11-28, area capacity and concurrency: disk near full, many agents at once, and messages that reached the wrong recipient from hand-kept agent ids."
proposed_home: "check: a pre-flight task of the repository, not built"
status: "rejected: superseded under the operating model of 2026-12-03: The pre-flight is a local copilot habit already in the profile (environments/local-shared-workstation.md); in Actions identity and capacity are fixed by the workflow"
---
