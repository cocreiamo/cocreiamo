# .github

This is the part of the architecture repository of the cocreiamo organization that every other repository needs: what an agent working in any repository must read (the glossary, principles, requirements, standards, skills, agents, roles and memory model). The part read to decide and to remember (strategy, capabilities, products, decisions, compliance reviews and learnings) is in [`cocreiamo/architecture`](https://github.com/cocreiamo/architecture), split by use: a file stays here only if an agent working in another repository needs it. This repository also holds the shared mechanism that carries them out: reusable workflows, hooks, tool adapters, mise tasks and their tests. Other repositories include it as the submodule `shared/`. The terms are in `GLOSSARY.md`.

GitHub applies its community health files (code of conduct, contributing guide, security policy, issue forms and pull request template) to every repository that has none of its own. The organization profile is in `profile/README.md`. The default licence of the organization's repositories is AGPL-3.0-only, and a repository may override it with its own, stated in that repository; this repository uses the default.

## Layout

| Directory       | Holds                                                                                                                                                  | TOGAF area                           |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------ |
| `GLOSSARY.md`   | The terms, one meaning each                                                                                                                            | Architecture Metamodel               |
| `METAMODEL.md`  | The element types the organization writes: where each lives, its format and the links it must carry                                                    | Architecture Metamodel               |
| `principles/`   | The principles that decide between options                                                                                                             | Architecture Principles              |
| `requirements/` | The requirements, in SysML v2, and how they are written                                                                                                | Architecture Requirements Repository |
| `standards/`    | Adopted technologies and conventions: the naming register (`naming.toml`) and the one-way doors (`one-way-doors.toml`)                                 | Standards Information Base           |
| `skills/`       | Written methods, one directory each holding `SKILL.md` in the Agent Skills open format, loaded by the paths they name, including the technology skills | Standards Information Base           |
| `agents/`       | One file per team (product, platform, founder): a team is an agent                                                                                     | Architecture Capability              |
| `roles/`        | The way an instance works on one piece of work (author, reviewer)                                                                                      | Architecture Capability              |
| `environments/` | Profiles of the machine and harness an instance runs in                                                                                                | Architecture Capability              |
| `memory/`       | Which kinds of information exist, and the end-of-task record                                                                                           | Architecture Capability              |
| `work/`         | The work records of this repository (types, states, claims), replacing issues; `INDEX.md` is generated                                                 | Architecture Capability              |
| `references/`   | Reference models and guidance adopted from others; `references/templates/` holds the templates of the records the organization writes                  | Reference Library                    |

`principles/` is ours: TOGAF's component list does not name it as a repository of its own. The other areas of TOGAF's repository are in [`cocreiamo/architecture`](https://github.com/cocreiamo/architecture):

| Directory       | Holds                                                    | TOGAF area                                                 |
| --------------- | -------------------------------------------------------- | ---------------------------------------------------------- |
| `strategy/`     | Vision, goals and milestones                             | Architecture Landscape, strategic level                    |
| `capabilities/` | What the organization and its products can do            | Architecture Landscape, capability level                   |
| `products/`     | One subfolder per product or front                       | Architecture Landscape, segment level; Solutions Landscape |
| `decisions/`    | The decision log, one file per decision                  | Governance Log                                             |
| `compliance/`   | Reviews and dispensations                                | Governance Log                                             |
| `learnings/`    | What was learned while working, before it becomes a rule | ours, outside TOGAF's list                                 |

The templates of those records stay here, in `references/templates/`; the tests that check the records are here too, and `cocreiamo/architecture` runs them with `RECORDS_ROOT` set to its own root.

The mechanism is outside the TOGAF areas: `.github/` (workflows, templates), `hooks/` (with `hooks/adapters/`), `mise-tasks/` (with the generator of the agent tool's files, `mise-tasks/generate/`), `tests/`, `default.json` (the Renovate preset). `.claude/skills/`, `.claude/rules/` and `.claude/agents/` are generated and never edited by hand.

Unverified: the TOGAF component list is from TOGAF 9.1 as recalled and from secondary sources; the official text was not readable without login.
