---
type: work-item
state: done
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
closed: "2026-12-04"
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
- 2026-12-04T22:00Z done by platform / test-health (sonnet): cause READ in run 47410092380 (attempt 1: every test 5 to 10 times slower than in attempt 2, which still took 99 s, 108 s and 40 s for the three) and reproduced under `bazel test` on a workstation. `test_coverage_floor` and `test_practice` use the `model` fixture, which ran a nested `bazelisk test //shared:model_check //shared:model_export`; under `bazel test` the variable `TEST_TMPDIR` makes that nested call start a second Bazel server on a second output base, which analyses the whole workspace and runs the model check (pilot JVM) again from nothing, so a slow hosted runner passed 300 s; the nested call also rewrote the `bazel-bin` link of the checkout. `test_secrets` also scanned this repository's own history with gitleaks (a second full scan under load), which `secrets:check` of the root check already runs on the whole history. Fix: the two tests receive `//shared:model_export` as data and read it from the runfiles (no nested Bazel; `mise` runs unchanged), and the own-history scan leaves `test_secrets`, the scratch-repository scans stay. Nothing raised, skipped or weakened. Unverified: the leg on a slow hosted runner; the pull request's run is the first evidence.
