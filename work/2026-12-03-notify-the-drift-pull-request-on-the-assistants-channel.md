---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: platform / drift-issues-reqs (sonnet) from infrastructure
created: "2026-12-03"
priority: normal
satisfies: [driftReported]
outcome: change
links: []
touches: [".github/workflows/drift.yml", "mise-tasks/pipeline/drift-report"]
value: 2
time-criticality: 1
risk-reduction: 2
size: 2
---

# Tell the maintainer of a drift pull request on the AI assistant's channel

## Description

The daily drift check no longer opens an issue: when the resources differ from the code it opens a pull request that adds a problem report to `work/` (or updates the one that is open), and the maintainer finds it among the pull requests. Nothing yet tells the maintainer on a channel they read.

When the bot of the AI assistant exists (the router of the architecture repository, record `2026-12-03-operating-model-23-router-in-actions-delivering-to-openclaw`, not built), the job `report` of `.github/workflows/drift.yml` sends one message on that channel: that a drift pull request was opened or is still open, with its address and the run, and never a value of a resource (ADR-0008).

Done when a day on which the resources differ ends with a message on the channel, and a day on which the pull request is only updated sends no second message.

State `future`: it waits for the bot and for the secret that holds its token, which the founder sets with a command they run.

## Log

- 2026-12-03T22:00Z opened by platform / drift-issues-reqs (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. waits for the assistant bot and router (record operating-model-23), dropped with OpenClaw; .github/workflows/drift.yml has no notify step
