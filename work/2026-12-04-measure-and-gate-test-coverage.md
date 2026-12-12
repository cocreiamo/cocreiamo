---
type: work-item
state: done
closed: "2026-12-12"
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: shared
satisfies: none
satisfies-reason: "from the gap report against OpenSSF Scorecard, Best Practices, SLSA and OWASP DSOMM of 2026-12-04; the requirements it serves are named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["shared/**"]
value: 3
time-criticality: 1
risk-reduction: 3
size: 2
---

# Measure and gate test coverage

## Description

Coverage from vitest and pytest, read per folder, with a declared threshold (80% of statements first) as a threshold of the model, and evidence that a fix adds a regression test. Closes the Best Practices test_most and test_statement_coverage80.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
- 2026-12-04T11:00Z progress by copilot / subagent (opus): coverage of statements is measured and gated, as the thresholds `minWorkerStatementCoveragePercent` (94) and `minToolStatementCoveragePercent` (78) of `shared/requirements/statement-coverage-has-a-floor.sysml`, with the dated measurement (2026-12-04, 16 vCPU developer machine: sites 98.41, status 94.05, build-cache 100, Python tools 78). The Workers fail below 94 in `mise run //services/<name>:test-coverage`, part of each `check` (4 s to 24 s); `fail_under` of `shared/pyproject.toml` holds the Python floor, and `mise run //shared:test-coverage` runs it.
- 2026-12-04T11:00Z remains, and why: (1) the Python measure takes 481 s, above the 300 s budget of a folder check, so it runs in no workflow yet: a job of its own that calls `mise run //shared:test-coverage` is for the security workflows agent, and the first hosted-runner figure (4 vCPU) is to be recorded in the threshold comment then; (2) the floor of the Workers is the lowest of the three, so sites could fall from 98 to 94 unseen: a floor for each Worker is a decision for the founder; (3) a fix adding its regression test is a rule of the test policy in `CONTRIBUTING.md` and a line of the pull request template, judged by the reviewer, not checked.
- 2026-12-04T13:00Z progress by copilot / subagent (sonnet): per-component floors at the measure rounded down (sites 98, status 94, build-cache 100, shared tools 78, infrastructure tools 81, architecture tools 87) and a ratchet that also fails when the measure is more than a point above the floor, by the founder's decision `2026-12-04-patch-times-coverage-floors-and-central-audit-logs`. The slow measurements run in `.github/workflows/coverage.yml` on a push to main. Nothing measurable: `www` and `releases`.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. Floors and ratchet in shared/requirements/statement-coverage-has-a-floor.sysml, coverage-floors-follow-the-measure.sysml and .github/workflows/coverage.yml
