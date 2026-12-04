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
- 2026-12-04T13:00Z copilot / parent-session (opus): zap.yml added (weekly baseline scan, reports only, hostnames from the Workers' configuration and the variable ZAP_SITE_URLS, accepted findings in .github/zap/rules.tsv with a check that each has its reason) and the fuzz target of the workflow reader (fuzzing.yml). Remaining: property tests with fast-check on the Workers; left open
