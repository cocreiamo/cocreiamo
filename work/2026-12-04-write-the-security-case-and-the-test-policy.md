---
type: work-item
state: done
closed: "2026-12-12"
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: architecture
satisfies: none
satisfies-reason: "from the gap report against OpenSSF Scorecard, Best Practices, SLSA and OWASP DSOMM of 2026-12-04; the requirements it serves are named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["architecture/**", "CONTRIBUTING.md", ".github/**"]
value: 3
time-criticality: 1
risk-reduction: 5
size: 2
---

# Write the security case and the test policy

## Description

One page of architecture: threat model and trust boundaries, security requirements, secure design principles, roadmap, governance and roles, with a patch policy and its timelines; the test policy in CONTRIBUTING and the pull request template. Closes about nine Best Practices criteria (assurance case, governance, roadmap, test policy) and the DSOMM patch policy.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
- 2026-12-04T11:00Z progress by copilot / subagent (opus): `architecture/strategy/security-case.md` holds the threat model and trust boundaries, the security requirements (by pointer), the secure design principles, reporting and patching, governance and roles and the roadmap (a pointer to `work/`), each claim with the requirement or record that proves it; the test policy is the Tests section of `CONTRIBUTING.md` and a line of the pull request template.
- 2026-12-04T11:00Z remains, and why: the patch policy has no timelines. The repository states none today and nothing measures time to patch yet, so the page says so; the number of days for each severity is the founder's decision (proposal: decide it after the first weeks of the series of `work/2026-12-04-security-metrics-and-central-audit-logs.md`).
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. architecture/strategy/security-case.md with patch times 2/7/30 days, CONTRIBUTING.md Tests section, PULL_REQUEST_TEMPLATE.md line
