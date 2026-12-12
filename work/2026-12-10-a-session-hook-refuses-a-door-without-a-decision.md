---
id: "2026-12-10-a-session-hook-refuses-a-door-without-a-decision"
scope: .
title: "A session hook refuses a one-way-door command that no decision authorises"
type: work-item
state: done
closed: "2026-12-10"
owner: enabling
author: "enabling / skill-intent"
priority: normal
created: "2026-12-10"
satisfies: [doorCommandIsRefusedWithoutSessionDecision]
outcome: change
links: []
touches:
  - "shared/skills/crossing-a-one-way-door/SKILL.md"
  - "shared/hooks/"
  - "shared/tests/pending.toml"
value: 8
time-criticality: 3
risk-reduction: 13
size: 5
---

# A session hook refuses a one-way-door command that no decision authorises

## Description

Rule 5 of `skills/crossing-a-one-way-door/SKILL.md` is specified and not built: a hook before each shell command of an agent session matches it against `standards/one-way-doors.toml` and refuses it unless a decision with `authorises: <door id>:session` exists. Today the workflows and tasks are checked (R24, R25) and a session relies on the agent reading the skill.

Found by the audit of the skills of 2026-12-10 (rule 22 of `skills/writing-standards/SKILL.md`): the rule is enforceable, so it is a check first and prose second. Until the check exists the skill keeps the know-how and says so.

Acceptance: the hook exists as a source that belongs to no tool plus a thin adapter; the line `test_door_command_is_refused_without_session_decision` leaves `pending.toml`, with its `_detects_violation` companion; rules 2 and 5 of the skill are deleted from prose.

## Log

- 2026-12-10T00:00Z opened by enabling / skill-intent
- 2026-12-10T12:30Z done by enabling / checks: The hook refuse-door-without-decision (shared/tools/src/lib/hook-door.ts, called by hook-pre-bash.ts) refuses a door command with no decision authorising <door id>:session; test_door_command_is_refused_without_session_decision and its companion exist; the pending line is removed; rules 2 and 5 of the skill are deleted from prose.
