---
type: work-item
state: done
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [pushCancelsSupersededRunAndNeverAPromotion]
outcome: change
links: []
touches: []
---

# Add concurrency to the commit-moment workflows

## Description

`ci.yml` and `check.yml` of this repository declare no `concurrency`, so a push does not cancel the run it supersedes (`skills/verifying-hosted-first/SKILL.md`, rule 2); `site.yml` already does it, for pull requests only, and never for a publication. Add the group per branch with cancellation for pull requests, with a static check over the workflows and its companion that also fails on a cancelling group in a workflow that applies or publishes. The same gap is in the workflows of `cocreiamo/architecture`: a request to its owner after this lands.

Acceptance: both workflows declare it; the check exists; the pending entry is removed.

Requirement: `requirements/push-cancels-superseded-run-and-never-a-promotion.sysml`, not met today, a violation found by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-04T12:00Z done by copilot / parent-session (opus): ci.yml and pull-request.yml cancel superseded runs; checked by workflowsCancelOnlySupersededCheckRuns
