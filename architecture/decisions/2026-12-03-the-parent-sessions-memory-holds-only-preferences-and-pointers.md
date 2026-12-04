---
id: "2026-12-03-the-parent-sessions-memory-holds-only-preferences-and-pointers"
date: "2026-12-03"
decided: "The memory of the parent session outside git is a declared exception to the rule that nothing is left to memory: it holds only preferences and pointers, and knowledge goes to git. The exception is the dispensation `parent-session-memory` of strategy/dispensations.md."
words: "si a tutto"
supersedes: none
applied_in:
  - "strategy/dispensations.md"
  - "work/2026-12-03-the-parent-sessions-memory-moves-to-git.md"
recorded_by: copilot
---

The founder approved item d of the proposal of the copilot on 2026-12-03 (evening) with «si a tutto».

## Context

[`nothing-left-to-memory`](2026-11-28-nothing-left-to-memory.md) and [`an-agent-keeps-no-private-memory`](2026-11-29-an-agent-keeps-no-private-memory.md) put every piece of knowledge in git. The parent session keeps a memory outside git that it reads at its start.

## Decision

The memory outside git of the parent session holds only preferences (how the founder wants to be answered) and pointers (where in git a thing lives). A fact, a rule or a decision is written in git. The departure is recorded as a dispensation, so that it is visible and has an end.

## Consequences

The dispensation ends when the session reads its preferences and pointers from git ([`the-parent-sessions-memory-moves-to-git`](../../work/2026-12-03-the-parent-sessions-memory-moves-to-git.md)).

## Undo

Remove the dispensation when that work item is done, or by a new decision.
