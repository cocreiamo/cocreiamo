---
id: "2026-12-09-the-disabled-workflows-wait-for-a-rebinding-that-now-exists"
scope: .
title: "Due, review and metrics-series are disabled until the Environment updates is entered: it now holds the App credentials"
type: work-item
state: open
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
  - ".github/workflows/review.yml"
  - ".github/workflows/metrics-series.yml"
  - ".github/workflows/publish.yml"
value: 5
time-criticality: 8
risk-reduction: 5
size: 3
---

# Review, metrics-series and publish are disabled although the Environment updates now holds the App credentials

## Description

Found by reading `gh api repos/cocreiamo/cocreiamo/environments/updates` (variables `BOT_APP_CLIENT_ID`, `GOOGLE_WORKLOAD_IDENTITY_PROVIDER`; secret `BOT_APP_PRIVATE_KEY`). Of the four workflows that were marked DISABLED, `due.yml` has its daily schedule back since (read on 2026-12-12), so its point is met except the test of its glue; three still say DISABLED and start only by hand:

1. `due.yml` (enabled): its glue (`gh pr list`, `git diff`, the `GITHUB_OUTPUT` body) has no test of its failure case (`2026-12-09-glue-in-workflows-has-no-test-of-its-failure-case`).
2. `review.yml` (monthly review, requirement `theMonthlyReviewIsPreparedByAScheduledJob`): waits for the same Environment; present now.
3. `metrics-series.yml`: waits for the history of the monorepo to be settled; `architecture/metrics/series.csv` holds only its header (see `2026-12-09-the-four-dora-measures-are-defined-and-not-measured`).
4. `publish.yml`: waits for the release rebinding to the provenance of the image and the founder's approval; the variable `RELEASE_ENABLED` does not exist, so the job stays off. This one stays off until the founder decides (a one-way door).

`AGENTS.md` says a DISABLED workflow stays disabled until the round that rebinds its credentials; nobody owns that round, so the comment waits forever.

Severity: major (stabilisation: the checks that notice due dates and the monthly review do not run).

Acceptance: for each of 1 to 3, a decision of the founder to enable it (the schedule written as the header comment says, a first dispatched run green, its failure opening a record), or a decision to keep it off with the reason and a date to read again; the header comment of each is updated; `publish.yml` gets a record "what must be true before RELEASE_ENABLED" if none exists.

Verified by: the first scheduled run of each in `gh run list`; `disabledWorkflowStartsOnlyByHand` still green for the one kept off.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. due.yml is enabled; review.yml, metrics-series.yml and publish.yml still say DISABLED.
