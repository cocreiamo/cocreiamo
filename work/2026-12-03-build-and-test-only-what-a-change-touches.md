---
id: "2026-12-03-build-and-test-only-what-a-change-touches"
scope: infrastructure
title: "Build and test only what a change touches, with a remote cache"
type: work-item
state: dropped
owner: platform
author: platform / session (opus)
created: "2026-12-03"
closed: null
origin: founder's «si» of 2026-12-03 (backlog, not to be built now)
labels: []
satisfies: none
satisfies-reason: "Backlog not yet planned; no requirement exists for it yet."
---

# Build and test only what a change touches, with a remote cache

Backlog. Extend the `--affected` selection, which today narrows the units, to every check of the repository: a change builds and tests only what it touches, and the result of a check already run on the same input is taken from a remote cache instead of being run again.

## What is wanted

- Every check (lint, tests, generated files, models, workflows) declares its inputs, so that a change selects the checks it touches.
- A remote cache, shared by the pipeline and the agents, keyed by the inputs, so that an unchanged input is never checked twice.
- Adopt before building: look for what exists first (`infrastructure-principles`).

## Log

- 2026-12-03, platform / session (opus): created on the founder's «si». Backlog; nothing is built.
- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): Affected-target selection plus remote cache is Bazel steps 5-6
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: Bazel with target-determinator selects the affected targets (move-every-check-of-the-monorepo-into-bazel)
