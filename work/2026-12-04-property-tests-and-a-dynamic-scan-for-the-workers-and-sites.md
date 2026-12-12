---
type: work-item
state: done
closed: "2026-12-12"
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
value: 3
time-criticality: 1
risk-reduction: 5
size: 3
---

# Property tests and a dynamic scan for the Workers and the sites

## Description

Property-based tests (fast-check) on the parsers and token logic of the Workers, and a baseline dynamic scan of a site preview. Closes Scorecard Fuzzing, the Best Practices dynamic analysis criteria and three DSOMM activities of levels 1 and 2.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
- 2026-12-04T11:00Z progress by copilot / subagent (opus): property tests (fast-check) in `services/sites/tests/sites-properties.test.js`, `services/build-cache/tests/build-cache-properties.test.js` and `services/status/tests/status-properties.test.js`: the resolver of a request path, the reader of the pointer, the verdict of the token claims of both writers' Workers and the daily uptime, each with a companion that runs a deliberately wrong version and must fail. The first run found a real defect, fixed in the same change: a path with an empty segment such as `//host` resolved to a redirect that began with two slashes, and `//` to a file with a leading slash; `resolve` now refuses an empty segment.
- 2026-12-04T11:00Z hypothesis for the Python parsers: not added, because the tools are tested through the commands they serve and no parser takes text from outside the repository. The dynamic scan is left to the agent that owns it; this record stays open for it.
- 2026-12-04T13:00Z copilot / parent-session (opus): zap.yml added (weekly baseline scan, reports only, hostnames from the Workers' configuration and the variable ZAP_SITE_URLS, accepted findings in .github/zap/rules.tsv with a check that each has its reason) and the fuzz target of the workflow reader (fuzzing.yml). Remaining: property tests with fast-check on the Workers; left open
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. fast-check tests in services/{sites,build-cache,status}/tests/*-properties.test.ts; zap.yml, fuzzing.yml and shared/requirements/public-endpoints-are-scanned-dynamically.sysml
