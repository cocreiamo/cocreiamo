---
id: "2026-12-09-write-the-requirements-of-the-remote-cache-for-many-agents"
scope: .
title: "Write the requirements of the remote build cache for many agents, with their tests"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: "platform / copilot (sonnet)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "phase 2 of the reorganisation: the requirement of this group is written here, so none exists yet to be named; the record's closing adds the names"
outcome: change
links:
  [
    "architecture/decisions/2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches.md",
  ]
touches:
  - ".bazelrc"
  - "services/build-cache/"
value: 5
time-criticality: 5
risk-reduction: 5
size: 5
---

# Write the requirements of the remote build cache for many agents, with their tests

## Description

Phase 2 of `2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches`. One group, one pull request: full checks in CI with the remote build cache (services/build-cache) connected. It names and does not redo the open work on the server side (`work/2026-12-04-serve-the-bazel-remote-cache-from-the-build-cache.md`) and on the client side (`work/2026-12-09-wire-the-bazel-remote-cache-in-bazelrc-and-ci.md`); it adds the requirements that many agents and the local builds depend on (a pull request never writes the cache, the build passes with the cache down) and their tests.

Acceptance: each requirement has a test seen to fail and then to pass; the two linked records are met or named as its dependency.

## Log

- 2026-12-09T00:00Z opened by platform / copilot (sonnet)
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, duplicate), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). same ask as 2026-12-04-serve-the-bazel-remote-cache-from-the-build-cache, which stays open
