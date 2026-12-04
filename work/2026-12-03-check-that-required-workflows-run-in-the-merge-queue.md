---
type: work-item
state: done
closed: "2026-12-04"
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [requiredChecksRunInTheMergeQueueAndAreNeverSkipped]
outcome: change
links: []
touches: []
---

# Check that required workflows run in the merge queue

## Description

Add a static check over `.github/workflows/` of the repository and of the callers: the workflow that provides a required check lists the merge queue event, and no required job carries a condition that can skip it. Reuse the logic of the check in `cocreiamo/infrastructure` (`test_required_check_never_skipped`) rather than write it again.

Acceptance: the check exists with its companion; the pending entry is removed.

Requirement: `requirements/required-checks-run-in-the-merge-queue-and-are-never-skipped.sysml`, followed today, written by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-04T07:20Z done by copilot / parent-session (opus): the guard mergeQueue checks that the workflow of the required job runs on pull requests and the merge queue and that the job runs always, with its companion; the pending entry is removed
