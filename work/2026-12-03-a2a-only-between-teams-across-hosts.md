---
id: "2026-12-03-a2a-only-between-teams-across-hosts"
scope: architecture
title: "A2A only between teams across hosts, if ever needed"
type: work-item
state: dropped
closed: "2026-12-12"
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
owner: platform
author: coordinator
links:
  - 'Jon Udell, InfoWorld, 2026-09-22, "The agent coordination protocol hiding in plain sight: GitHub issues"'
value: 1
time-criticality: 1
risk-reduction: 1
size: 13
---

# A2A only between teams across hosts, if ever needed

## Description

The Agent2Agent protocol (A2A) is considered only if teams run on separate hosts and need to talk across them; inside one host and through records in git it is not used. Condition to start: such a need exists.

State `future`: approved by the founder on 2026-12-03 as backlog for later, relayed by the coordinator. It is not started and is not in the states of `shared/memory/README.md` for a work item (open, in progress, in review, done, dropped); the state names the approval, and the item becomes `open` when its condition holds.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform).
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178, which replaces apps, roles and the coordinator (founder 2026-12-12: «si agent port rende inutili»)
