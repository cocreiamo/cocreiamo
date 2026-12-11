---
id: "2026-12-03-monorepo-rebind-the-pipeline-and-the-deploys"
scope: architecture
title: "Monorepo: rebind the credentials, the pipeline and the deploys to the monorepo"
type: work-item
state: open
owner: platform
author: copilot / monorepo-whole (opus)
priority: high
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement is the one-monorepo target of the founder's decision; no requirement names the rebinding yet."
links:
  - "decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md"
touches:
  - ".github/workflows/"
  - "infrastructure/"
value: 20
time-criticality: 20
risk-reduction: 13
size: 8
---

# Monorepo: rebind the credentials, the pipeline and the deploys to the monorepo

## Description

The import made the tree whole and green (`mise run check` at the root), and moved every workflow to the root `.github/workflows/`. The workflows that need a credential or an identity bound to an old repository are moved but disabled: they have no trigger but `workflow_dispatch`, or their job is guarded off. This item lists what infrastructure must provide, in the order of the rounds, before each is enabled. Acceptance: each workflow below has its trigger back, its first run on the monorepo is read, and the old repository's copy is frozen.

Disabled workflows and what each needs:

- `deploy-build-cache.yml`, `deploy-sites.yml`, `deploy-status.yml` (no trigger but `workflow_dispatch`): an Environment `deploy-<worker>` of `cocreiamo/cocreiamo` limited to `main`, holding `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID` (and, for build-cache, the three `R2_*` secrets) written by the units `build-cache`, `sites` and `status` of infrastructure (today they write repository secrets of the old repositories, `var.worker_repository`). Then the trigger returns as `push` to `main` with the `paths` of the service. `services/build-cache/writers.json` must list the monorepo and `.github/workflows/ci.yml@refs/heads/main`.
- `apply.yml`, `plan.yml`, `drift.yml` (no trigger but `workflow_dispatch`): the identity federation (`bootstrap/identity.tf`) trusts the id of the old repository; widen it to both ids, add the AWS trust for the new `sub`, create the Environments `plan`, `apply` and `apply-auto` and their variables (`GOOGLE_SERVICE_ACCOUNT`, `AWS_ROLE_ARN`, `GOOGLE_WORKLOAD_IDENTITY_PROVIDER`) in the monorepo, and install the Apps on it (a person's step). The workflows already run in `infrastructure/` and read their paths with that prefix; the pipeline tasks that read changed paths (`pipeline:classify`, the `paths-ignore` of `apply.yml`, the `HEAD~1` diff of the handovers) see paths with the `infrastructure/` prefix in a monorepo and must be adapted, with `tests/repository/test_classify.py`, in the round that enables them. Their tool install is one attempt: move it to the pattern of `check.yml`.
- `updates.yml` (no trigger but `workflow_dispatch`): the Environment `updates` with `BOT_APP_CLIENT_ID` and `BOT_APP_PRIVATE_KEY`; its list of repositories shrinks to the monorepo and `anima`.
- `publish.yml` (job guarded by the repository variable `RELEASE_ENABLED`): the release rebuilt on the provenance of the image and the approval in an Environment `release` (design of the monorepo, section 3a); `releases/README.md` still describes the `repository_dispatch` of the old repository.
- `metrics-series.yml` (no schedule): enable the weekly schedule when the series of the monorepo is settled; the pull request it opens needs a token of an App to start its checks.
- `due.yml` (no schedule): the repository secret `DUE_SCAN_TOKEN`, an installation token or key of the App that proposes updates (`cocreiamo-updates`), limited to `contents: write` and `pull-requests: write` on this repository; infrastructure writes it with the other handovers. Then add `schedule: cron: "41 5 * * *"` to `due.yml`. The scan reads `work/` of the repository root: it needs the one backlog at the root (see `2026-12-03-monorepo-one-backlog-with-a-scope`).
- `www-site` in `ci.yml` runs the build and the checks of the site on a pull request, and publishes nothing: the publication needs the Environment `publish` of the monorepo with the bucket variable and the three site secrets written by the site unit, and the status monitor's claim list and `sites.tf` map carrying the new repository and workflow; then the job runs on `push` too.

Tests skipped in `infrastructure/tests/repository/` until the workflows return (each carries the reason `SKIPPED_UNTIL_THE_PIPELINE_IS_REBOUND`): `test_moments_within_budget`, `test_hosted_jobs_within_budget` (budgets of the jobs of the old pipeline shape), `test_every_change_planned`, `test_drift_reported` and its companion (the triggers `pull_request` and `schedule` of `plan.yml` and `drift.yml`), and `test_required_check_never_skipped_detects_violation` (it edits the job `check` of the old `ci.yml`). Remove each skip in the round that enables its workflow.

Rulesets: `cocreiamo-main` requires `required` (workflow `ci`) and the two jobs of the workflow `pull-request`; verify the exact names GitHub reports for a called workflow in the first pull request, then set them in `rules.tf` with `queue = true`.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened with the pull request that makes the tree whole.
- 2026-12-04, infrastructure agent (opus): the code trusts the monorepo (both repository ids during the switch), its Environments and the deploy credentials of the three Workers are written by the units, the triggers of `plan`, `apply`, `drift`, `updates` and the three `deploy-*` workflows are back, the six skipped tests run, and a failed unit prints its error summaries. What stays open: the AWS trust and the first bootstrap apply (by hand, listed in the pull request), the Apps installation on the monorepo (a person), `publish`, `metrics-series`, `due`, the `www-site` publication and the rulesets.
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (info): Checked on 2026-12-09: plan, apply, drift, updates, mirror and the three deploy workflows run from the monorepo and the Environments exist (`apply`, `apply-auto`, `backup`, `deploy-*`, `mirror`, `publish`, `publish-roadmap`, `updates`). Still dispatch-only or guarded: `due.yml`, `review.yml`, `metrics-series.yml` (no schedule) and `publish.yml` (guard variable). The first is a blocker now: see `deadlines-are-watched-by-nothing`.
