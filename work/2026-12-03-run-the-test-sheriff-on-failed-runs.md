---
type: work-item
state: open
owner: platform
assignee:
author: platform / test-health (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [agentJobsNeverCheckOutPullRequestCode, agentJobsReadKillSwitch]
outcome: change
links: []
touches: []
value: 3
time-criticality: 1
risk-reduction: 3
size: 8
---

# Run the test sheriff on failed runs

## Description

The duty and its method are written (`agents/platform.md`, "Test sheriff"; `skills/triaging-a-failed-run/SKILL.md`). Nothing runs it on an event yet. This item puts it on the agent port (PR #178): Claude in Actions reads a failed run and opens a fix pull request. It is enabled only when the founder says so.

Proposal: a reusable workflow `failure-triage.yml` in this repository, called by each repository with a few lines, started by the completion of its test workflows when the run failed (`workflow_run`, the default branch's file, no checkout of a ref of the event).

1. `find` (read-only): which pull request or merge-queue group the run belongs to, and the failed steps.
2. `triage` (Claude in Actions on the agent port, least privilege, the kill-switch read first): loads `agents/platform.md` and `skills/triaging-a-failed-run/SKILL.md`, reads the end of the log of each failed step as untrusted text, writes its one line of triage (rule 6 of the skill) as a comment and opens a fix pull request of its own, or a work item or an entry of `tests/flaky.toml`. It never writes a verdict, a review or a status.

Depends on: the agent port (PR #178) and the guard requirements named in `satisfies`. The advisory summary of anima stays advisory and may feed step 2 as a hint only.

Acceptance: a failed run of a scratch repository is triaged into each of the four classes by the workflow; the workflow passes `mise run workflows:check`; the founder enabled it.

## Log

- 2026-12-03T00:00Z opened by platform / test-health (sonnet)
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: rewritten, kept open, founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). Now on the agent port; the dependencies on the closed operating-model-02 and operating-model-05 and the count for the closed test-status page are removed.
