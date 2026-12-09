---
id: "2026-12-03-require-the-shared-checks-on-the-repositories-that-lack-them"
scope: infrastructure
title: "Require the shared checks on .github, publish and the two sites, and open their merge queue"
type: change-request
state: dropped
owner: platform
author: platform / macro-platform-alignment (sonnet)
created: "2026-12-03"
closed: null
origin: inventory of implied requirements, 2026-12-03 (IN-03, IN-15)
labels: []
---

# Require the shared checks on .github, publish and the two sites, and open their merge queue

A required check that no workflow reports blocks every merge of its repository, and the change that adds the workflow could not merge either. So the names are not in `source-control/rules.tf` yet; each is one line there once its repository reports it.

| Repository                          | What its repository must do first                                                                      | Then in `rules.tf`                                                                     |
| ----------------------------------- | ------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------- |
| `.github`                           | `ci.yml` calls its own `pull-request.yml` as a job `pull-request`                                      | add `pull-request / Conventional Commits title` and `pull-request / Dependency review` |
| `cocreiamo-www`, `mellow-river-www` | `ci.yml` runs on `merge_group` and calls `cocreiamo/.github` `pull-request.yml` (pinned)               | add the same two names; set `queue = true`                                             |
| `publish`                           | a workflow that checks a pull request (the shared `check.yml`) and the two above, on `merge_group`     | add `check / check` and the two above; set `queue = true`                              |
| `cocreiamo` (the monorepo)          | the first workflow that calls the shared `check.yml` and `pull-request.yml` (pinned), on `merge_group` | add `check / check` and the two above; set `queue = true`                              |
| `rogita` (private)                  | a workflow with the same checks; the platform's queue does not exist for it on the Team plan           | add the names; no queue (Trunk.io only if the founder wants one)                       |

Not done on purpose: `judge/verdict` as a required status. The record `2026-11-30-require-the-verdict-of-the-judge-on-the-products-main` and `docs/handover.md` say it waits for a real pull request to have written it, and the reviewer App is installed on the product's repository alone.

## Log

- 2026-12-03, platform / monorepo-repository (opus): the repository `cocreiamo` is created by the code with no check required and no queue; it is one more row of the table.
- 2026-12-03, platform / macro-platform-alignment (sonnet): created with the macro pull request.
- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): Table is per old repository; one `required` job in ci.yml replaces it; rule step stays in bring-the-monorepo-into-service step 4
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: one required job in ci.yml replaces the table per repository; the rule of main is protect-the-main-branch-of-the-public-monorepo
