---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: services
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links:
  - "work/2026-12-04-attest-the-published-sites-and-verify-attestations-at-deploy.md"
touches:
  - ".github/workflows/deploy-sites.yml"
  - ".github/workflows/deploy-status.yml"
  - ".github/workflows/deploy-build-cache.yml"
  - "services/*/docs/**"
value: 8
time-criticality: 3
risk-reduction: 13
size: 5
---

# A deploy of a Worker has no check after it and no written way back; one Worker serves every site

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Read on 2026-12-09: the three deploy workflows run the tests, apply the migrations (status) and call `wrangler deploy`; none calls the Worker afterwards, and none of `services/*/docs`, the three READMEs or the infrastructure runbooks says how to go back to the previous version of a Worker (the site publication has a rollback; the Worker itself has none written). The sites Worker serves every client site and the company site: a bad deploy takes all of them down at once (the folder's own rule says an error in `src/` reaches every site). Google's production readiness review asks for a rollback that has been tried, and the Serverless Lens asks for gradual deployment or a smoke test.

Acceptance, for each of the three Workers:

1. After `wrangler deploy` a step calls a named endpoint or page and checks the status and one expected field (for build-cache, the 404 of the unknown path and the 401 of a request with no token; for status, the data of the page; for sites, the company site's home), and fails the run if it does not match.
2. A step that fails the smoke test rolls the Worker back to the previous version (`wrangler rollback`) and says so, and the run stays red.
3. A short runbook per Worker (or one shared) that tells the owner how to roll back by hand and how to check which version is live; tried once on the sites Worker with a deliberately failing smoke test on a branch, recorded in the Log.
4. A test over each deploy workflow that the smoke test is the step after the deploy and the rollback is conditioned on its failure.

Verified by: the tests; the recorded trial.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-09T12:00Z a smoke test (with retries, no secret) and a rollback step conditioned on its failure added after the deploy of each of the three Workers; runbook `architecture/runbooks/rolling-back-a-worker.md`; tests in `shared/tests/test_workflow_shell.py` (the smoke test is the step after the deploy, the rollback follows its failure, each smoke test passes and fails against stand-ins). Open: the trial of the rollback on `sites` with a deliberately failing smoke test on a branch (it deploys, so it needs the founder's yes); the record stays open until it is logged here. PR #113 does not touch these workflows.
