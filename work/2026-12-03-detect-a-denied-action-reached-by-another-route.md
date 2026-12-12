---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [deniedActionIsReportedNeverWorkedAround]
outcome: change
links: []
touches: []
value: 3
time-criticality: 1
risk-reduction: 8
size: 5
---

# Detect a denied action reached by another route

## Description

The hooks refuse four narrow commands and, once its test exists, a script that carries a denied command (`script-carrying-a-denied-command-is-refused`). The general rule, `principles/handling-denials.md`, is judged by reading. Find which more cases a hook can refuse from the denials recorded in the end-of-task records, and add each as a requirement of its own.

Acceptance: the list of cases a hook cannot see is written in the skill; each case that can be checked has its requirement.

Requirement: `requirements/denied-action-is-reported-never-worked-around.sysml`, followed today, written by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
