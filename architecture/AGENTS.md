# Architecture: instructions for AI agents

This folder holds what code, tests and checks read: the requirements model, the typed tools, the series of measures and the few records they name. The rest of the architecture (strategy, most decisions, learnings, postmortems, compliance reviews) is in the private knowledge base (`README.md` has the layout and the rule that decides what stays).

## Start here

The agent of this folder is defined once, in `shared/` at the root of the monorepo (`AGENTS.md` there; a path that starts with `shared/` is from the root): `agents/core.md` (what every agent does) and `agents/founder.md`. Read them first; what follows is local. Where the two differ, say so to the founder rather than choose.

A decision is recorded as in `shared/skills/recording-decisions/SKILL.md`, from `shared/references/templates/decision.md`; a learning as in `shared/skills/learning-cycle/SKILL.md`, from `shared/references/templates/learning.md`.

## Working rules

- The founder leads: propose with one recommendation, get the decision, then write it. Nothing here is written speculatively.
- A decision of the founder quotes their words, with the date. A rule that agents wrote carries its source instead (the tests of `shared/` say which fields).
- A record is history: it is not rewritten to match what is true today. A later record supersedes it and names it.
- A rule that an agent working in another folder must follow is written in `shared/`, not here.
- Repository text is English. The repository is public: no credential, no data about a person, no name of a tenant, no commercial detail.
- Never write a person's name or e-mail address.
- Commits follow Conventional Commits and are signed; every change reaches `main` through a pull request.
- `mise run check` and `mise run format` are the entry points, locally and in CI. A tool version is exact and comes from `mise.toml`.
- When a check blocks an action, do not work around it; report it.

## Where facts live

| Kind of fact                           | Home                                              |
| -------------------------------------- | ------------------------------------------------- |
| Requirements and their sources         | `model/`                                          |
| Decision records that a check names    | `decisions/` (the others: private knowledge base) |
| Learnings that code names              | `learnings/` (the others: private knowledge base) |
| Vision, strategy, postmortems, reviews | The private knowledge base                        |
| The checks of the records              | `shared/tests/`, run by `mise run records:check`  |
| Principles, standards, skills, agents  | `shared/` at the root of the monorepo             |
| Tool versions                          | `mise.toml` and `mise.lock`                       |
