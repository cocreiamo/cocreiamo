---
type: work-item
state: open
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
---

# Shorten the critical path of CI: compute the affected targets once

## Description

Finding 1 of the audit. A CI run takes 284 s to 295 s from start to green because `folders` waits for `changes` (109 s), and `changes` and `affected` each run target-determinator (61 s and 56 s). Compute the affected targets once and give both the component list and the target list as outputs, or read the components without Bazel. Done when the median run of the default branch is under the 300 s of R23 with a margin of at least 60 s, measured on the runs of GitHub. Does not change a budget or a timeout; the founder decides those.

## Log

- 2026-12-04T15:00Z opened by platform / audit-parallelism (sonnet)
