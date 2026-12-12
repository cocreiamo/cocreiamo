---
id: "2026-12-09-wire-the-bazel-remote-cache-in-bazelrc-and-ci"
scope: .
title: "The Bazel remote cache is not wired on the client side: .bazelrc has only a disk cache"
type: work-item
state: done
closed: "2026-12-12"
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: ["work/2026-12-04-serve-the-bazel-remote-cache-from-the-build-cache.md"]
touches:
  - ".bazelrc"
  - ".github/workflows/check.yml"
  - "shared/bazel/"
value: 8
time-criticality: 5
risk-reduction: 5
size: 5
---

# The Bazel remote cache is not wired on the client side: .bazelrc has only a disk cache

## Description

Found. `.bazelrc` holds `build --disk_cache=~/.cache/bazel/disk` and no `--remote_cache`; CI restores that directory through `actions/cache`. The server side is `2026-12-04-serve-the-bazel-remote-cache-from-the-build-cache` (open, services/build-cache; not this record). Requirement `buildsShareARemoteCacheAndRunOnlyAffectedTargets` is met for the affected targets only. This record is the client side, which can be written once the Worker answers: `--remote_cache` and the credential helper in `.bazelrc` (CI only; a person without the token reads, never writes), `--remote_upload_local_results` on a push to the default branch only, `--remote_timeout`, and a fallback to the disk cache when the cache is down (the build never fails because the cache is down).

Severity: major (it is a lever of the path of `2026-12-09-the-ci-critical-path-is-384-seconds-against-300`).

Acceptance: a second run of the same commit shows a cache hit rate above 90 percent in `bazel test --remote_cache` output and its Bazel time under half of the first; a run with the cache unreachable still passes; a pull request cannot write the cache (a test over `.bazelrc` and the workflow with its `_detects_violation` companion).

Verified by: two consecutive runs of `affected` with the job summary of hit rates.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. .bazelrc has remote-cache and remote-cache-write configs, check.yml runs ci:setup-remote-cache; shared/tools/tests/tree/remote-cache.test.ts and requirement a-pull-request-never-writes-the-build-cache.sysml (PR #181)
