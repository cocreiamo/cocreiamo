---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: shared
satisfies: none
satisfies-reason: "the requirement it serves, parsersAreFuzzedOnChangeAndWeekly, is named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-adopt-the-security-workflows-of-the-gap-report.md",
  ]
touches: [".clusterfuzzlite/**", ".github/workflows/fuzzing.yml"]
value: 2
time-criticality: 1
risk-reduction: 5
size: 5
---

# Fuzz the other parsers of the monorepo

## Description

`fuzzing.yml` (ClusterFuzzLite) starts with one target, the reader of workflows in `shared/mise-tasks/workflows`. Add one target per parser that takes text from outside: the other Python tools of `shared/mise-tasks` that read records (work records, decisions, the model export), and the TypeScript parsers of the Workers in `services/` (the token and request parsing of `build-cache` and `status`), for which the language is `javascript` and the target is written with Jazzer.js. Keep `.clusterfuzzlite/build.sh` and the Dockerfile one line per target. Decide where the corpus is kept between runs (a storage repository or the cache of the runs) once the first runs show how fast the reader is exhausted. Serves `parsersAreFuzzedOnChangeAndWeekly`; closes the Scorecard fuzzing check for the Python side.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus) with the first target and its workflow (decision 2026-12-04-adopt-the-security-workflows-of-the-gap-report); the workflow cannot run until the organization's list of allowed actions is applied
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
