---
id: "2026-12-03-the-private-repository-rogita-has-no-github-merge-queue-on-team"
scope: architecture
title: "The private repository rogita has no GitHub merge queue on the Team plan"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-contradictions (sonnet)
priority: low
created: "2026-12-03"
satisfies: [twoSpeedsMainAndMainGreen]
links:
  - "decisions/2026-12-03-github-native-merge-queue-is-the-default.md"
  - "strategy/allowed-providers.md"
value: 2
time-criticality: 1
risk-reduction: 2
size: 2
---

# The private repository rogita has no GitHub merge queue on the Team plan

## Description

GitHub's native merge queue is not available for private repositories on the Team plan; it is for public repositories of an organization and for Enterprise Cloud (the source and its date are in the decision record). The repository `rogita` is private, so the criterion for Trunk.io of the decision already holds for it without any volume measure.

Do: when `rogita` needs a queue, set up Trunk.io for it, which is on the list of allowed providers; until then it merges without a queue. Re-read the plan page of GitHub first, because the source is the announcement of 2023. The founder approves any purchase.

Done when `rogita` has the queue that the decision allows, or the founder says it needs none yet.

## Log

- 2026-12-03, author / architecture-contradictions (sonnet) from architecture: created from the resolution of the contradictions (strategy/gap-analysis.md).
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the private repository uses Trunk, not the GitHub merge queue), founder's approval of 2026-12-12 («si per tutto come consigli»).
