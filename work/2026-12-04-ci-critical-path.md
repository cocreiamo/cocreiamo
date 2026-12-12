---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / audit-parallelism (sonnet) from cocreiamo
created: "2026-12-04"
priority: high
scope: .
satisfies: none
satisfies-reason: "from the parallelism audit of 2026-12-04; the requirements it serves are proposed in the audit and not yet in the model"
outcome: change
links: ["architecture/strategy/parallelism-audit.md"]
touches:
  - ".github/workflows/ci.yml"
  - "shared/mise-tasks/components/show"
  - "mise.toml"
value: 8
time-criticality: 8
risk-reduction: 5
size: 5
---

# Shorten the critical path of CI: compute the affected targets once

## Description

Finding 1 of the audit. A CI run takes 284 s to 295 s from start to green because `folders` waits for `changes` (109 s), and `changes` and `affected` each run target-determinator (61 s and 56 s). Compute the affected targets once and give both the component list and the target list as outputs, or read the components without Bazel. Done when the median run of the default branch is under the 300 s of R23 with a margin of at least 60 s, measured on the runs of GitHub. Does not change a budget or a timeout; the founder decides those.

## Log

- 2026-12-04T15:00Z opened by platform / audit-parallelism (sonnet)
- 2026-12-09T00:00Z platform / audit-shared-ci (opus): the median of the runs of ci.yml on main (2026-12-02 to 2026-12-08) is 384 s, range 352 to 441 s; the weekly critical-path job failed on 2026-12-07. Cause read in run 48266231832: changes (131 s) then affected (230 s) in series. Details and levers in work/2026-12-09-the-ci-critical-path-is-384-seconds-against-300.md.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, duplicate), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. 2026-12-09-the-ci-critical-path-is-384-seconds-against-300 restates it with newer measures and levers (changes now computes once in ci.yml but median is 384 s)
