---
type: work-item
state: open
closed:
owner: founder
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "a defect of the source-control unit found by the first applies from the monorepo"
outcome: change
links:
  [
    "infrastructure/source-control/repositories.tf",
    "infrastructure/repositories.json",
  ]
touches: ["infrastructure/source-control/repositories.tf"]
value: 8
time-criticality: 8
risk-reduction: 8
size: 3
---

# An update of a created repository sends merge settings it cannot read

## Description

The apply of run 47333174454 (2026-12-04) failed on source-control: `PATCH repos/cocreiamo/cocreiamo-private: 422 ... merge_commit_allowed ... you need to allow at least one` merge method. The plan wanted to turn on vulnerability alerts on the private monorepo (they were off there). An update of `github_repository` sends the whole repository, merge settings included; those settings are in `ignore_changes`, and the identity that plans cannot read them (ADR-0019, GAP-007), so the state holds them as false and the update asks GitHub to turn off every merge method.

The alerts were turned on by hand the same day, as the code declares, so the next plan has nothing to update. Any later change of a created repository's attributes fails the same way until this is fixed.

Ways to weigh: let the apply refresh the merge settings into the state before it updates a repository; or declare the merge settings in the resource from `repositories.json` and let the identity that plans read them; or move every attribute that may change into resources that do not send the merge settings.

## Log

- 2026-12-04: found by the apply of run 47333174454; vulnerability alerts turned on by hand on the private monorepo to unblock the apply.
