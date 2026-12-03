---
id: "2026-12-03-simplification-of-the-agent-system"
date: "2026-12-03"
decided: "The agent system is simplified: two autonomous identities (author, reviewer) plus the OpenClaw App; two roles (author, reviewer); coordination is deterministic workflow in the autonomous mode and product management, the founder with the copilot, in the human one; one backlog format, work/; duplicate skills are merged."
words: "coordinatore è il product management stesso / noi con copilota"
supersedes: none
applied_in:
  - "strategy/operating-model.md"
  - "work/2026-12-03-operating-model-02-autonomous-identity-a-github-app-per-role.md"
recorded_by: copilot
---

The quoted words were said in Italian on 2026-12-03. The rest of point 2 of the founder's answer is relayed by the coordinator, not verbatim; the founder approved the simplification as proposed.

## Context

The operating model of the morning of 2026-12-03 had a coordinator agent per team and for the organization, an App per role, several roles (including spike and adopter) and two backlog formats in practice (`work/`, anima's TASK-NNN, infrastructure's `gaps.toml`).

## Decision

- Identities: two autonomous identities, author and reviewer (a different agent, as in `2026-12-03-a-team-is-an-agent`), plus the OpenClaw App, the founder's assistant. Coordination is a deterministic workflow, not an identity.
- Roles: two, author and reviewer. Spike and adopter become a field of the work item (`outcome: record` for a spike; `target: <consumer repository>` for an adopter).
- Coordination: the coordinator is product management itself, that is the founder with the copilot. There is no coordinator agent; the autonomous side is deterministic workflows (events on main, dispatch of an author job, a reviewer job on a pull request, merge queue).
- Backlog: one format, `work/`, everywhere.
- Skills: duplicates are merged.
- Teams: see `2026-12-03-teams-are-product-platform-founder`.

## Consequences

- The App gap of the operating model needs two Apps (author, reviewer) plus the OpenClaw App, not one per role.
- The router stays deterministic; no model decides who receives or what runs.
- The "coordinator" of earlier records (for example `2026-11-28-naming-choices-of-the-coordinator`) is read as the founder's copilot in the human mode.

## Undo

Reintroduce an identity, a role or a second backlog by a new decision.
