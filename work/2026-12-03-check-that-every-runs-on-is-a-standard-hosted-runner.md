---
type: work-item
state: done
closed: "2026-12-04"
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [workflowsRunOnStandardHostedRunners]
outcome: change
links: []
touches: []
---

# Check that every runs-on is a standard hosted runner

## Description

Add a static check over `.github/workflows/`: every `runs-on` names a standard hosted runner from a short allowed list, and fails on a larger or self-hosted label. The decision holds until revoked, so the list is the one place to change.

Acceptance: the check exists with its companion; the pending entry is removed.

Requirement: `requirements/workflows-run-on-standard-hosted-runners.sysml`, followed today, written by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-04T07:20Z done by copilot / parent-session (opus): the guard hostedRunner of workflow_guards.py checks every runs-on against the declared standard runners, with its companion; the pending entry is removed
