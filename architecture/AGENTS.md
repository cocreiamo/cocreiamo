# Architecture: instructions for AI agents

This repository is the architecture repository of the organization in its part read to decide and to remember: strategy, capabilities, products, the decisions of the founder, compliance reviews and learnings (`README.md` has the layout and the rule that splits it from `cocreiamo/.github`).

## Start here

The agent of this repository is defined once, in `shared/` at the root of the monorepo (`AGENTS.md` there; a path that starts with `shared/` is from the root): `agents/core.md` (what every agent does) and `agents/founder.md`. Read them first; what follows is local. Where the two differ, say so to the founder rather than choose.

A decision is recorded as in `shared/skills/recording-decisions/SKILL.md`, from `shared/references/templates/decision.md`; a learning as in `shared/skills/learning-cycle/SKILL.md`, from `shared/references/templates/learning.md`.

## Working rules

- The founder leads: propose with one recommendation, get the decision, then write it. Nothing here is written speculatively.
- A decision of the founder quotes their words, with the date. A rule that agents wrote carries its source instead (the test of the shared repository says which fields).
- A record is history: it is not rewritten to match what is true today. A later record supersedes it and names it.
- A rule that an agent working in another folder must follow is written in `shared/`, not here.
- Repository text is English. The repository is public: no credential, no data about a person, no name of a tenant, no commercial detail.
- Never write a person's name or e-mail address.
- Commits follow Conventional Commits and are signed; every change reaches `main` through a pull request.
- `mise run check` and `mise run format` are the entry points, locally and in CI. A tool version is exact and comes from `mise.toml`.
- When a check blocks an action, do not work around it; report it.

## Where facts live

| Kind of fact                              | Home                                             |
| ----------------------------------------- | ------------------------------------------------ |
| Vision, goals, milestones                 | `strategy/`                                      |
| What the organization and products can do | `capabilities/`, `products/`                     |
| Decisions of the founder                  | `decisions/`                                     |
| Stakeholder and compliance requirements   | `model/` (`compliance/README.md`)                |
| Compliance reviews and dispensations      | `compliance/`                                    |
| Design of a folder (SysML elements)       | `model/design/` of that folder, once it has one  |
| Procedures to carry out                   | `runbooks/`                                      |
| Work approved for later                   | `work/`                                          |
| What was learned before it became a rule  | `learnings/`                                     |
| The checks of the records                 | `shared/tests/`, run by `mise run records:check` |
| Principles, standards, skills, agents     | `shared/` at the root of the monorepo            |
| Tool versions                             | `mise.toml` and `mise.lock`                      |
