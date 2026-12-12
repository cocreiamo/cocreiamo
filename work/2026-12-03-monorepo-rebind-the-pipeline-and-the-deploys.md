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

The import made the tree whole and moved every workflow to the root `.github/workflows/`. Plan, apply, drift, updates, the three `deploy-*` workflows, `due.yml` (daily schedule) and the Environments they need run from the monorepo (read on 2026-12-09 and 2026-12-12). What is left is the workflows that still have no trigger but `workflow_dispatch`, or whose job is guarded off. This item lists what infrastructure must provide, in the order of the rounds, before each is enabled. Acceptance: each workflow below has its trigger back and its first run on the monorepo is read.

- `review.yml` (no schedule): the monthly review record; with the Environment `updates` entered from this repository, the schedule `cron: "17 6 1 * *"` returns.
- `metrics-series.yml` (no schedule): the weekly schedule returns when the series of the monorepo (`architecture/metrics/series.csv`) is settled; the pull request it opens needs a token of an App to start its checks.
- `publish.yml` (job guarded by the repository variable `RELEASE_ENABLED`): the release rebuilt on the provenance of the image and the approval in an Environment `release`; `releases/README.md` still describes the `repository_dispatch` of the old repository. It follows `releases-carry-provenance-an-sbom-and-a-signature`.
- `www-site` in `ci.yml` runs the build and the checks of the site on a pull request, and publishes nothing: the publication needs the Environment `publish` of the monorepo with the bucket variable and the site secrets written by the site unit, and the status monitor's claim list and the `sites.tf` map naming this workflow; then the job runs on `push` too.

Rulesets: `cocreiamo-main` already requires `required` of `ci.yml` with the merge queue (`queue = true` in `infrastructure/source-control/rules.tf`); nothing is left to do for it.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened with the pull request that makes the tree whole.
- 2026-12-04, infrastructure agent (opus): the code trusts the monorepo (both repository ids during the switch), its Environments and the deploy credentials of the three Workers are written by the units, the triggers of `plan`, `apply`, `drift`, `updates` and the three `deploy-*` workflows are back, the six skipped tests run, and a failed unit prints its error summaries. What stays open: the AWS trust and the first bootstrap apply (by hand, listed in the pull request), the Apps installation on the monorepo (a person), `publish`, `metrics-series`, `due`, the `www-site` publication and the rulesets.
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (info): Checked on 2026-12-09: plan, apply, drift, updates, mirror and the three deploy workflows run from the monorepo and the Environments exist (`apply`, `apply-auto`, `backup`, `deploy-*`, `mirror`, `publish`, `publish-roadmap`, `updates`). Still dispatch-only or guarded: `due.yml`, `review.yml`, `metrics-series.yml` (no schedule) and `publish.yml` (guard variable). The first is a blocker now: see `deadlines-are-watched-by-nothing`.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»): the parts done (plan, apply, drift, updates, deploy-*, due, the rulesets, the skipped tests) are pruned, the old repositories and the product repository are no longer named; what is left is review, metrics-series, publish and the publication of the site.
