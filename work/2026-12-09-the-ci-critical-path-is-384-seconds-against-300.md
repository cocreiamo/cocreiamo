---
id: "2026-12-09-the-ci-critical-path-is-384-seconds-against-300"
scope: .
title: "The commit moment takes a median 384 s against a budget of 300 s: the weekly check is red"
type: work-item
state: open
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: high
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: ["work/2026-12-04-ci-critical-path.md"]
touches:
  - ".github/workflows/ci.yml"
  - ".github/workflows/check.yml"
  - "shared/mise-tasks/ci/"
value: 8
time-criticality: 8
risk-reduction: 5
size: 8
---

# The commit moment takes a median 384 s against a budget of 300 s: the weekly check is red

## Description

Found. Runs of `ci.yml` on `main` between 2026-12-02 and 2026-12-08 took 352 to 441 s (median 384 s). The weekly job `critical-path` (`mise run ci:check-critical-path`, `shared/tools/src/bin/critical-path.ts`) failed on 2026-12-07 for it (`2026-12-09-red-scheduled-runs-of-the-last-week`). The record `2026-12-04-ci-critical-path` (open, high) measured 284 to 295 s and set the target; the path grew by a hundred seconds since. Causes read in run 48266231832 (382 s): `changes` 131 s then `affected` 230 s in series (361 s of the path) while `folders (infrastructure)` and `whole-tree` take 220 s each in parallel; `changes` does the checkout (21 s), the cache restore, the mise install and the retry pauses before running the 61 s target determination (read on 2026-12-09; check the pauses again in `.github/workflows/ci.yml` and the actions it calls before acting, the old `shared/mise-tasks/ci` is gone). Every job pays the same set-up (about 40 s) again.

Severity: major.

Acceptance: median of ten consecutive runs of `ci.yml` on `main` under 300 s, read with `mise run ci:check-critical-path`; the levers, in order: (1) take `affected` off the path of `changes` by computing the tests in the same job or in parallel from the diff; (2) one warm cache for the mise install shared by the jobs; (3) remove the fixed pause of the retry or make it a retry of the failed step only; (4) the remote cache (`2026-12-09-wire-the-bazel-remote-cache-in-bazelrc-and-ci`).

Verified by: the weekly job green on the next Monday.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. `ci.yml` still has `changes` then `affected` in series and the median is unproven; the paths of the text were stale.
