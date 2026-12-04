---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
closed:
priority: normal
scope: shared
satisfies: none
satisfies-reason: "a problem report: a check of the commit moment that fails without a change of what it tests"
outcome: change
links: []
touches: ["shared/tests/**", ".github/workflows/ci.yml"]
---

# Three shared tests time out in the affected leg

## Description

On run 47410092380 (pull request #35, the fix of the promotion task) the leg `affected / check` failed with `//shared:test_coverage_floor`, `//shared:test_practice` and `//shared:test_secrets` each at the Bazel timeout of 300 s; the rerun of the same commit passed. The same tests pass in seconds on a workstation, and #36, which changes the same kind of files, passed the leg at the same hour. Find why these three can run past five minutes on a hosted runner (contention with the other tests of the leg, a network fetch, a lock), reproduce it, and fix the cause; the timeout is not raised and no test is skipped.

## Log

- 2026-12-04T20:20Z opened by copilot / parent-session (opus): both outcomes on one commit, so flaky by the triage rule; the rerun gathered the evidence and is not the fix. No `tests/flaky.toml` exists yet to register them.
