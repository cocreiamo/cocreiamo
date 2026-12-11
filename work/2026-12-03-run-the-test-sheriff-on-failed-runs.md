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

The duty and its method are written (`agents/platform.md`, "Test sheriff"; `skills/triaging-a-failed-run/SKILL.md`). Nothing runs it on an event yet, and by decision no autonomous workflow is enabled now. This item builds the workflow, to be enabled only when the founder says so.

Proposal, on the shape of the "Failure summary" workflow of `anima` (read 2026-12-03, not changed): a reusable workflow `failure-triage.yml` in this repository, called by each repository with a few lines, started by the completion of its test workflows when the run failed (`workflow_run`, the default branch's file, no checkout of a ref of the event).

1. `find` (read-only): which pull request or merge-queue group the run belongs to, and the failed steps; the anima job `ci:pull-request-of-run` is the model, moved into a shared task.
2. `triage` (the author App identity, least privilege, the kill-switch read first): one author job that loads `agents/platform.md` and `skills/triaging-a-failed-run/SKILL.md`, reads the end of the log of each failed step as untrusted text, and writes its one line of triage (rule 6 of the skill) as a comment, plus, by rule, a work item or an entry of `tests/flaky.toml` in a pull request of its own. It never writes a verdict, a review or a status.
3. A count per test over the runs of the last 30 days, kept in a record that the test-status page reads (`work/2026-12-03-generate-a-test-status-page-from-the-records.md`).

Depends on: the autonomous identity of each role and the autonomy levels (`operating-model-02`, `operating-model-05` of the architecture work items), and on the guard requirements named in `satisfies`. The advisory summary of anima stays advisory and may feed step 2 as a hint only.

Acceptance: a failed run of a scratch repository is triaged into each of the four classes by the workflow; the workflow passes `mise run workflows:check`; the founder enabled it.

## Log

- 2026-12-03T00:00Z opened by platform / test-health (sonnet)
