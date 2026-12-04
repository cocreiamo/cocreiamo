---
id: "2026-11-30-a-build-cache-and-a-mirror-of-pinned-downloads-for-the"
scope: infrastructure
title: "A build cache and a mirror of pinned downloads for the product"
type: change-request
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-30"
closed: null
origin: GitHub issue cocreiamo/infrastructure#99
labels: []
---

# A build cache and a mirror of pinned downloads for the product

Owning repository: build-cache (the request is exported here, where it was filed).

## Issue body (2026-11-30, founder)

Requested by the product's agent on 2026-11-30, with the founder's approval of the request relayed by that session; recorded by the platform's agent (Claude). No design is decided here.

**What is wanted**

1. A remote cache for the product's builds (the cache protocol of its build tool, over HTTP or gRPC), with a size limit and eviction chosen by the platform. Artifacts of a few gigabytes for each build of the default branch.
2. Two ways in: writing, reachable only by jobs no branch can start (a push to the default branch, the schedule, or the protected Environment of the promotion); reading, for every other job, or anonymous reading if the platform accepts the bandwidth. The repository, its sources and what is built from them are public.
3. A mirror of the pinned external downloads, addressed by content, which keeps a file as long as a pin refers to it; the product sends every download there by a rewrite rule of its build tool.
4. The same rule of trust as the mirror of base images: the product never writes from a branch, and nothing it publishes is believed on a key a branch can write.

**Proposed by the requester**: an open-source cache server on object storage with basic-auth credentials. The requester accepts another form, including a managed one, and will adapt its workflows to the names the platform gives.

**Evidence of the need**: two failures of external archives on 2026-11-30 and the gap the product tracks for unpinned downloads. Until this exists the product uses the workflow cache of the hosting platform, written only from the default branch.

**To decide (founder)**: the form. A first reading by the platform, not verified: the build tool can use a storage bucket directly as its cache, with the federated identity the workflows already can get, which would need no server and no stored credential; to be checked against the tool's documentation before it is proposed.

- 2026-12-04T12:00Z done by copilot / parent-session (opus): Remote cache exists; mirror of pinned downloads now comes from Bazel fetch-by-checksum
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: the remote cache exists (services/build-cache, ADR-0015 of infrastructure) and Bazel fetches pinned downloads by checksum (decision 2026-12-04-the-whole-monorepo-builds-with-bazel-hermetically)
