---
name: scheduling-checks
description: "Use when a check runs on a schedule: what a failed scheduled run does, and who notices a schedule that stopped."
metadata:
  family: organization
  paths: ".github/workflows/**"
---

# Scheduling checks

Moved whole from rule 9 of `skills/verifying-hosted-first/SKILL.md`, which keeps a pointer, so that the two skills stay within their budgets. Where checks run is `skills/verifying-hosted-first/SKILL.md`.

## Use this when

- Writing or changing a workflow that runs on a schedule.
- A scheduled run fails or stops.

## Rules

1. **A scheduled run that fails opens a work item in the backlog through a pull request, or updates the open one** (issues are off in every repository; the drift alert does the same), naming what failed and linking the run; a scheduled workflow says what it found, never only that it failed. GitHub's documentation says: "In a public repository, scheduled workflows are automatically disabled when no repository activity has occurred in 60 days" (https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows, read 2026-11-29; re-read before relying on the figure), so a repository says who notices a schedule that stopped. Source: decision `architecture/decisions/2026-11-29-a-failed-scheduled-run-opens-an-issue.md`, 2026-11-29, changed by `2026-12-03-dates-written-in-files-become-backlog-work.md` (the item replaces the issue). Enforcer: the guard `scheduledFailure` of `mise run workflows:check` (`aFailedScheduledRunOpensOrUpdatesOneWorkRecord`): every workflow that has `on.schedule`, found by reading the workflows, has a job that calls `.github/workflows/scheduled-failure.yml`, waits for every other job of the file and runs for a failed scheduled run whatever the others did; that workflow writes the record with `shared/mise-tasks/work/report-failed-run` and opens or updates its one pull request, one record per workflow. `drift.yml` keeps its own record of a difference of the resources and reports only a failure that wrote no summary. A schedule that stops is noticed by a heartbeat: the check of each scheduled workflow is declared in the unit `monitoring/` of `infrastructure/` (healthchecks.io, schedule and grace of its cron), and the workflow tells it at the end of a run that went well through a job that calls `.github/workflows/heartbeat.yml`, whose addresses are the secret `HEARTBEAT_URLS` of the Environment `updates`; `drift.yml` tells its own with `mise run pipeline:heartbeat`. Enforcer: the guard `scheduledHeartbeat` of `mise run workflows:check` (`everyScheduledWorkflowTellsAHeartbeat`): every workflow with `on.schedule` has that job, waiting for its other jobs and running only when one succeeded and none failed, and a check of the same name and cron in `monitoring/heartbeat.tf`; not checked: that the check exists on the platform, that anyone reads the work item, or notices a disabled schedule.

## Questions to answer before proposing

- Does a failure of this schedule open or update a work item, through a pull request, that names what failed?
- Who notices if the schedule is disabled?

## Where the result goes

The scheduled workflows of the repository and its work items.
