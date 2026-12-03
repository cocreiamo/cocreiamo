---
id: "2026-11-28-coordinator-reruns-the-check"
date: "2026-11-28"
observed_by: copilot
observed: "The coordinator re-runs the full check itself before commit or push and labels agent claims as reported by."
evidence:
  - "Observed in the audit of the product session of 2026-11-28, area recommendation integrity: pipeline reports were taken for results, and agents' claims were relayed unlabelled."
proposed_home: "charter: the coordinator role"
status: "rejected: superseded under the operating model of 2026-12-03: Superseded: the coordinator never runs the full check locally (skills/running-a-lot rule 12) and in Actions the hosted check is the evidence"
---
