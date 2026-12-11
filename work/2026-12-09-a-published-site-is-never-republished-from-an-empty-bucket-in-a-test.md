---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: services/sites
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: []
touches:
  - "services/sites/**"
  - "infrastructure/sites/**"
  - "infrastructure/docs/baseline.md"
value: 3
time-criticality: 1
risk-reduction: 5
size: 3
---

# No drill shows a site can be rebuilt from nothing after its bucket is lost

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

The baseline keeps the site's own five versions in the site's bucket and nothing else: the bucket has no copy and no lifecycle, and the sites rebuild from their repositories (the company site from this monorepo, the others from the private one). That is a sound design, but it is a claim: no test or run publishes a site into an empty bucket from the repository and shows the result is served, so the unknown steps (the token of a new bucket, the first pointer, the status registration) are found on the day.

Acceptance:

1. A drill on a scratch site (a bucket the sites unit creates for tests, or the contract tests' stand-in store) publishes the home page from an empty bucket with the real action, calls the Worker for it and expects 200, then unpublishes it; the steps are written in `services/sites/README.md`.
2. The company site is republished from the repository once by the manual workflow after the drill, and the result checked on the status page.
3. A test of the action that a first publication (no `current.json`) succeeds and that a publication into a bucket whose pointer is damaged refuses to go live (`damaged-pointer-is-unpublished-site` exists; the first-publication case is the new one).

Verified by: the recorded drill; the test.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
