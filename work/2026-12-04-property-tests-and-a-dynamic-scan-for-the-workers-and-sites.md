---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: services
satisfies: none
satisfies-reason: "from the gap report against OpenSSF Scorecard, Best Practices, SLSA and OWASP DSOMM of 2026-12-04; the requirements it serves are named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["services/**", "www/**"]
---

# Property tests and a dynamic scan for the Workers and the sites

## Description

Property-based tests (fast-check) on the parsers and token logic of the Workers, and a baseline dynamic scan of a site preview. Closes Scorecard Fuzzing, the Best Practices dynamic analysis criteria and three DSOMM activities of levels 1 and 2.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
