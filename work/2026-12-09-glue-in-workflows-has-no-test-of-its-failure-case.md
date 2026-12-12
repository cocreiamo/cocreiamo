---
id: "2026-12-09-glue-in-workflows-has-no-test-of-its-failure-case"
scope: .
title: "Shell glue of workflows without a test that makes it fail"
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
links: []
touches:
  - ".github/workflows/due.yml"
  - ".github/workflows/site.yml"
  - ".github/workflows/check.yml"
  - ".github/workflows/deploy-build-cache.yml"
  - "shared/tests/test_workflow_shell.py"
value: 5
time-criticality: 3
risk-reduction: 8
size: 5
---

# Shell glue of workflows without a test that makes it fail

## Description

Founder's rule of 2026-12-09: glue is tested on its failure case. `shared/tests/test_workflow_shell.py` covers the required check, the secrets file, the migrations, the handover, the summary flag, the cache keys and the publish login. A scan of the run blocks of six lines or more finds four workflows with glue no test reads: `due.yml` (the step that finds the open pull request and copies its records; the step that builds the pull request body), `site.yml` (the step that asks the OIDC token and posts the status configuration with `curl | jq`, a pipe with no `pipefail`), `check.yml` (the task step: see `2026-12-09-a-failed-task-in-a-step-that-pipes-to-the-output-file-passes`) and one more block of `deploy-build-cache.yml`.

Severity: major.

Acceptance: for each step, either it is reduced to one call of a task tested for real (rule 15 of `using-github-actions`), or `test_workflow_shell.py` runs its text with stand-ins and asserts the failure case (the token request fails; `gh pr list` fails; the status POST answers 4xx) stops the step, each with a `_detects_violation` companion; `mise run check` runs them.

Verified by: the new tests red against a copy of the step with `|| true` appended and green on the real text.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. Every workflow step is now one `mise run` call of a typed task (grep run: in .github/workflows/*.yml; due.yml, site.yml, deploy-build-cache.yml have no multi-line glue), the case the record allows as the alternative.
