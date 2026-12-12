---
id: "2026-12-03-the-parent-sessions-memory-moves-to-git"
scope: architecture
title: "The memory of the parent session holds only preferences and pointers"
type: work-item
state: done
closed: "2026-12-12"
owner: founder
author: author / architecture-profile-12207 (sonnet)
priority: low
created: "2026-12-03"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "strategy/dispensations.md"
  - "decisions/2026-11-28-nothing-left-to-memory.md"
  - "decisions/2026-11-29-an-agent-keeps-no-private-memory.md"
value: 2
time-criticality: 2
risk-reduction: 2
size: 1
---

# The memory of the parent session holds only preferences and pointers

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses dispensation `parent-session-memory` of `strategy/dispensations.md`: [`compliance/README.md`](../architecture/compliance/README.md).

The parent session keeps a memory outside git. The declared exception ([`record`](../architecture/decisions/2026-12-03-the-parent-sessions-memory-holds-only-preferences-and-pointers.md)) is that it holds only preferences and pointers; knowledge goes to git.

Do: move the preferences and pointers to a file that the session reads from git at its start (the place is chosen with the founder, in `cocreiamo/.github` if the file is for every session), and delete the memory outside git.

Done when the session starts from git alone and the dispensation is removed from the register.

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-04, author / close-the-12207-profile (sonnet): left open: the memory of the parent session is a folder outside git that belongs to the founder's machine, so this record needs the founder's session to move the preferences and pointers and to delete the memory; it was neither read nor moved here.
- 2026-12-04, author / close-the-12207-profile (sonnet): the founder decided that the parent session moves its own memory to the private monorepo ([`the-founder-answers-the-open-questions-of-the-12207-gaps`](../architecture/decisions/2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps.md)); this record is left to that session and stays open until it is done.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (done, the memory of the session lives in git, in the private monorepo (memory/)), founder's approval of 2026-12-12 («si per tutto come consigli»).
