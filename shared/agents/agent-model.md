---
name: agent-model
description: "The agent model: team, agent, instance, role, and how agents are managed as good developers are."
kind: model
status: reviewed
---

# The agent model

Approved by the founder on 2026-12-03; simplified the same day (two roles, three teams, no coordinator). Terms are in `GLOSSARY.md`.

## Owns

- Three teams, each one agent treated as one person: its background, the skills it may use, what it owns. `product` (one agent per product, `anima-team` for Anima), `platform` (the cloud, the hosting platform and the shared repository; the enabling of the other teams is its activity: standards, skills, learnings) and `founder` (the founder with the copilot: product management, coordination and, with the copilot, `cocreiamo/architecture`). "The platform team" is the platform agent, never one of its instances.
- An instance is one running session of that person, a brain and a body. Many may run at once; it keeps nothing when it ends (`memory/README.md`).
- Two roles (`roles/`), the way of working on one piece of work, uniform for every agent: the author and the reviewer, a different agent from the author. Exploring a decision (`outcome: record`) and trying the product as an adopter (a target consumer repository) are fields of the work item, not roles.
- Two autonomous identities, the author and the reviewer, plus the founder's assistant (OpenClaw). Coordination is not an identity: it is the founder with the copilot, delegating to subagents, or the deterministic workflow in GitHub Actions (`skills/working-modes/SKILL.md`).
- The source is neutral; a tool such as Claude Code is one adapter, replaceable without changing the source.

## Managed as good developers are

- Onboarding is a start procedure: load the core, the agent, the role and the work item, then follow the links.
- One work item per instance; a work-in-progress limit per agent.
- Coordination goes through records in git, never through an instance's memory.
- Everything is said on the record: no private channel, no writing in another agent's name, no query to another agent outside a record; every record and commit is signed by its author (`memory/README.md`).
- Whoever finds a problem files it with the owner of the thing, with its evidence, as a record in the owner's `work/`.
- The loop belongs to the organization: it is "agent in the loop", not "human in the loop"; deliberate friction keeps work legible.
- Review is by another agent, against the change and its checks.
- One working agreement, the core, the same for all.

## Not owned

The content of each charter (`agents/product.md`, `agents/platform.md`, `agents/founder.md`) and of each role.
