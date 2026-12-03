---
name: composing-agents
description: "Use when adding or changing a team charter, a role, an environment profile or the way agents are composed, planned and handed over."
metadata:
  family: organization
  paths: "agents/**, environments/**, references/templates/handover.md"
---

# Composing agents

An agent is generated, never written whole: core, team charter, role, environment profile, and the index of what loads on demand.

## Use this when

- Adding or changing a charter, a role or an environment profile.
- Ending a session, or planning work that outlives one.

## Rules

1. **A team is whose things one may change; a role is what one does in this task.** They compose: any role of any team (the author of `platform`, the reviewer of `anima-team`). There are two roles, the files of `roles/`: author and reviewer. A spike (`outcome: record`) and an adopter's try (a target consumer repository) are fields of the work item, not roles (`memory/README.md`). Coordination is not a role: it is the founder with the copilot, or the deterministic workflow (`skills/running-a-lot/SKILL.md`). The teams are three: product, platform and the founder (`agents/agent-model.md`).
2. **An environment profile** is the fifth delivery, by the machine and harness a session runs in: one short file per class in `environments/<class>.md`, loaded at session start and never retyped in a brief. It holds how to wait for long commands, what the harness refuses and what to do instead, shared-resource hygiene and cleanup duties.
3. **A role file** is a few lines of what that role does and never does; it holds nothing a charter or the core already says.
4. **The plan lives in the repository** (the design note of each wave, the backlog), never only in a session's notes.
5. **Handing over** is a moment with a template, `references/templates/handover.md`: what is in flight, what was decided and where, what is next, what must not be done and why, what is unverified.
6. **The principal** (the founder) is one of the three teams, with the copilot, and `agents/founder.md`, of kind `principal`, holds both the profile and the team's charter; it is neither a role nor an environment, and is loaded at session start through a pointer in the core, not as a sixth layer. Each of its lines marks its evidence class (`[words]` or `[inferred]`), and the founder corrects it by a decision.
7. **Messages to the founder** follow `references/templates/writing-to-the-founder.md`; the charters point to it.
8. **Which model writes and which judges or studies, in a lot.** Every agent runs on Sonnet only (the founder, 2026-12-03: «e modello solo sonnet»); no role asks for a stronger model. The author of a lot and its judge are different agents; the judge never fixes. Judges, spikes and studies the copilot asks for (a reading, a comparison, an assessment before a decision) all start from a fresh context, never a fork of the copilot, which would inherit its hypothesis. The driver integrates and does not write the lot. A model is a choice of the brief, not of the agent. Example: the author of a lot and its judge are two Sonnet agents with separate contexts, and the copilot's request for a comparison of two designs goes to a fresh Sonnet agent. Not: a judge that fixes what it finds, a study given to a fork of the copilot, or a brief that asks for a stronger model. Source: the founder's decision of 2026-12-03 that autonomous agents run on Sonnet only, which replaces the copilot's rule of 2026-11-29 that the judge runs on a stronger model; the judge's side is `skills/judging-a-lot/SKILL.md`, rules 1 and 5; the size of a lot and the brief are `skills/running-a-lot/SKILL.md`. Enforcer: the brief; not checked.
9. **What is not delegated to an agent**: a lookup; a few commands; a decision that is the copilot's or the founder's; a design not yet approved; anything live or irreversible outside a tested command (`skills/one-way-doors/SKILL.md`). Why: an agent pays a fixed start cost (`skills/running-a-lot/SKILL.md`, rule 1) and these are not worth it or are not its to decide. Enforcer: review.
10. **A product charter** (`agents/product.md` is the shape; each product writes its own in its repository) holds the product's principles and map of capabilities, what the team owns, and the door to the platform, which includes what to do on seeing a secret (rotate it at its source and report it). It lives in the product's repository and follows the review checklist of `skills/writing-standards/SKILL.md`.
11. **A charter and a role carry machine-readable front matter, and a tool's files are generated from them.** Besides `name`, `description` and `kind`: `model-class` (`author` or `judge`), `tools` as capabilities from `read`, `search`, `edit`, `shell`, `web` (a judge never has `edit`), and `skills`, the skills the file names, which exist. `mise run generate` writes for Claude Code `.claude/skills/`, `.claude/rules/` (a skill with paths), `.claude/agents/` (capabilities mapped to the tool's names, `model-class` to a model) and `CLAUDE.md` importing `AGENTS.md`; `mise run generate:check` fails on any difference. A generated file is never edited by hand; another tool is another adapter of the same sources (`skills/keeping-tools-replaceable/SKILL.md`). Source: the founder, 2026-12-03 ([decision](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-the-agent-system-is-vendor-neutral.md)). Enforcer: `agentsAndRolesAreMachineReadable`, `generatedFilesEqualTheGeneratorsOutput`.

## Questions to answer before proposing

- Is this about whose things (team), what one does (role), the machine (environment) or a moment (template)?
- Does a line repeat what another layer already holds?

## Where the result goes

`agents/<team>.md`, `roles/<role>.md`, `environments/<class>.md`; the threshold of the core is `requirements/core-within-budget.sysml`.
