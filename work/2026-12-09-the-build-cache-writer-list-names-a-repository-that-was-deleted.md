---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: services/build-cache
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-04-serve-the-bazel-remote-cache-from-the-build-cache.md"]
touches: ["services/build-cache/writers.json", "services/build-cache/tests/**"]
value: 2
time-criticality: 3
risk-reduction: 1
size: 1
---

# The writer list of the build cache holds the identifier of the deleted product repository

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`services/build-cache/writers.json` allows `cocreiamo/anima` by the numeric identifier of the repository that existed until 2026-12-05. The repository was deleted and created again that day with another identifier (read through the API on 2026-12-09), so the entry can never match: a job of the product's new repository is refused with 403, which fails closed and is correct, but the list claims a writer that does not exist, and the only test of the list checks its shape. The monorepo itself is listed with its current identifier and one workflow that does not yet use the cache (the record on serving the remote cache is open).

Acceptance:

1. The entry of the product is removed or marked, with the reason, until the product is unfrozen (the decision is the founder's).
2. A scheduled or on-demand check reads each listed repository through the API and fails when its name no longer has the listed identifier, or the workflow file is absent from its default branch (it does not need a secret: the repositories are public).
3. A test over the check with a fixture of a renamed repository.

Verified by: the check run once; the test and its companion.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
