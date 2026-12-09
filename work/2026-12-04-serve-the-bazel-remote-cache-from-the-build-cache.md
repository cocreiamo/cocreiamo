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

As ADR 0002 of `services/build-cache` decides: the Worker speaks the Bazel HTTP cache protocol (`/ac/<hash>`, `/cas/<hash>`) and writes through its bucket binding; reads go straight to the bucket's public name; a write presents the job's token through Bazel's credential helper and is accepted only from a push of the default branch or a promotion; a `/cas/` write whose SHA-256 differs from its key is refused. Remove the signing of temporary credentials. Add a lifecycle rule for the prefixes and point the `.bazelrc` of CI at the cache. Serves `buildsShareARemoteCacheAndRunOnlyAffectedTargets`. Done when a second CI run of an unchanged commit takes its results from the cache and a pull request's write is refused.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
- 2026-12-09T00:00Z platform / audit-shared-ci (opus): still open; .bazelrc holds only --disk_cache and no --remote_cache. The client side is split into work/2026-12-09-wire-the-bazel-remote-cache-in-bazelrc-and-ci.md.
