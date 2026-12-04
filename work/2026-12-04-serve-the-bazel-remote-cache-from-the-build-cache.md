---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: high
scope: services/build-cache
satisfies: none
satisfies-reason: "a step of the platform; the requirement it serves is named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["services/build-cache/**", "infrastructure/build-cache/**"]
---

# Serve the Bazel remote cache from the build cache

## Description

The build-cache bucket exists (ADR 0015). Add the HTTP cache protocol of Bazel (`/ac/<hash>`, `/cas/<hash>`) to the Worker: reads public, writes only with the token of a job of the default branch or of a green promotion, as the Worker already checks; add a lifecycle rule for the prefix; point `.bazelrc` of CI at it. Serves `buildsShareARemoteCacheAndRunOnlyAffectedTargets`. Done when a second CI run of an unchanged commit takes its results from the cache.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
