# publish: instructions for AI agents

This repository is the one place from which a container image of the organization is released: a request names an image by digest and the workflow copies exactly that image (`README.md`).

## Start here

The agent of this repository is defined once, in `shared/` at the root of the monorepo (`AGENTS.md` there; a path that starts with `shared/` is from the root): `agents/core.md` (what every agent does), `agents/founder.md`, and `agents/platform.md` (the door to everything of the platform). What follows is what is local to this repository; where the two differ, say so to the founder rather than choose.

## Working rules

- The founder leads: propose with one recommendation, get the decision, then build.
- Nothing is built here, and no workflow other than `publish.yml` may write a release package.
- This repository has one branch; a change arrives as a pull request from a fork.
- `mise run check` is the one entry point, here and in CI.
- The repository is public: no credential and no data about a person.
- The rules of the repository and the role it has on each package are requested with a work item in `infrastructure/work/` (`cocreiamo/infrastructure`), never done from here.
- When a check blocks an action, do not work around it; report it.

## Where facts live

| Kind of fact                                  | Home                                        |
| --------------------------------------------- | ------------------------------------------- |
| What holds, and how to ask for a publication  | `README.md`                                 |
| What may be released where                    | `routes`                                    |
| Names and their formulas                      | `shared/naming.toml` and `naming.toml`      |
| The shared standards                          | `shared/` at the root of the monorepo|
| Rules of the repository, roles on the packages | `cocreiamo/infrastructure`                  |
| What is still to decide, verify or do         | work records in `work/`                     |
