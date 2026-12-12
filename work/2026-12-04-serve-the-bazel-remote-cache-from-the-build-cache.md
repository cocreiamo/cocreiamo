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
value: 8
time-criticality: 5
risk-reduction: 5
size: 8
---

# Serve the Bazel remote cache from the build cache

## Description

As ADR 0002 of `services/build-cache` decides: the Worker speaks the Bazel HTTP cache protocol (`/ac/<hash>`, `/cas/<hash>`) and writes through its bucket binding; reads go straight to the bucket's public name; a write presents the job's token through Bazel's credential helper and is accepted only from a push of the default branch or a promotion; a `/cas/` write whose SHA-256 differs from its key is refused. Remove the signing of temporary credentials (the `/credentials` route of `services/build-cache/src/index.ts`). Add a lifecycle rule for the prefixes. The routes `/ac` and `/cas` and the `remote-cache` and `remote-cache-write` configurations of `.bazelrc` (with the credential helper `shared/tools/src/bin/bazel-credential-helper.ts`) exist; what is left is the removal, the lifecycle rule, the deploy of the Worker and the proof below. Serves `buildsShareARemoteCacheAndRunOnlyAffectedTargets`. Done when a second CI run of an unchanged commit takes its results from the cache and a pull request's write is refused.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
- 2026-12-09T00:00Z platform / audit-shared-ci (opus): still open; .bazelrc holds only --disk_cache and no --remote_cache. The client side is split into work/2026-12-09-wire-the-bazel-remote-cache-in-bazelrc-and-ci.md.
- 2026-12-09T12:00Z checked by copilot / parent-session (opus) for the CI wiring, not built: the Worker (`services/build-cache/src/index.js`) still answers only `POST /credentials` and signs temporary credentials; it has no `/ac/` or `/cas/` route, no binding to the bucket in `wrangler.jsonc`, and no check of the hash of a `/cas/` body. `ci.yml` jobs have no `id-token: write`, so none can ask the token the credential helper presents; no credential helper script exists; `.bazelrc` has no `--remote_cache`. Missing, in order: (1) the routes and the binding of ADR 0002 with their tests; (2) the deploy of the Worker and a read-only name for the bucket checked from a runner; (3) a credential helper that returns the job token, and `id-token: write` on the jobs that write (push to main) only; (4) `--remote_cache=<name>` for every job, `--remote_upload_local_results=false` on pull requests and merge queue, true on main; (5) a second run of an unchanged commit read back from the cache.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. The log below is stale: the routes, the credential helper and the .bazelrc configurations now exist; the removal of the credential signing, the lifecycle rule, the deploy and the cache-hit proof are unverified.
