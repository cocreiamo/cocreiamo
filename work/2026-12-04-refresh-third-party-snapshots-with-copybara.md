---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
satisfies: none
satisfies-reason: "the requirement it serves is named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["third_party/**", ".github/workflows/**"]
value: 3
time-criticality: 2
risk-reduction: 3
size: 5
---

# Refresh third-party snapshots with Copybara

## Description

One Copybara workflow per fork imports its upstream into `third_party/<name>/` on a schedule and opens one pull request per fork; the same tool later feeds the public mirrors. Serves `thirdPartySnapshotsAreRefreshedFromUpstream`. After the third_party pull request is merged.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
- 2026-12-10T13:00Z by platform (sonnet): redone in the typed shape. The forks are one list (shared/facts/third-party.cue, a fork has the name of its upstream); copy.bara.sky is generated from it, one workflow `third-party-<name>` per fork that exists (27 of the 28 snapshots: the fork of opentelemetry-js was deleted); `mise run third_party:update` checks the list against every METADATA.toml, or with names refreshes a snapshot with Copybara and rewrites its commits, ahead_by, behind_by and date (shared/tools/src/lib/third-party-update.ts, with tests). Not done and not run: the refresh itself against third_party/, and the scheduled workflow that opens one pull request per fork (it needs the Environment of the mirror App).
