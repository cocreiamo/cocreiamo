---
id: "2026-12-03-event-based-watchers-instead-of-polling"
scope: architecture
title: "Event-based watchers instead of polling"
type: work-item
state: future
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
owner: platform
author: coordinator
links:
  - 'Jon Udell, InfoWorld, 2026-09-22, "The agent coordination protocol hiding in plain sight: GitHub issues"'
value: 2
time-criticality: 1
risk-reduction: 2
size: 8
---

# Event-based watchers instead of polling

## Description

An agent that waits on a record is woken by an event, such as a change in git or a webhook, instead of polling for it. Done when a waiting agent holds no polling loop.

State `future`: approved by the founder on 2026-12-03 as backlog for later, relayed by the coordinator. It is not started and is not in the states of `shared/memory/README.md` for a work item (open, in progress, in review, done, dropped); the state names the approval, and the item becomes `open` when its condition holds.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform).
