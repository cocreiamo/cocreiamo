# architecture

The architecture repository of the cocreiamo organization, kept as TOGAF describes one. It holds what is read to decide and to remember: the strategy, the capabilities and products of the landscape, the decisions of the founder, the compliance reviews, and what was learned while working. The terms are in the [glossary](https://github.com/cocreiamo/.github/blob/main/GLOSSARY.md).

## The split by use

The architecture is in two repositories, divided by who reads a file and when.

- [`cocreiamo/.github`](https://github.com/cocreiamo/.github) holds what an agent working in any other repository must read: the glossary, the principles, the standards, the skills, the agents, the roles, the memory model, the requirements that tooling checks, and the mechanism (workflows, hooks, generator). Every repository includes it as the submodule `shared/`.
- This repository holds what is read to decide and to remember, and is read on demand: nothing here is loaded into the work of another repository. A rule that came out of a record here is written in `cocreiamo/.github`, and the record stays here as the history that explains it.

A file moves here when no agent needs it to work in another repository; it stays there as soon as one does.

## Layout

| Directory       | Holds                                                                                                                                                                                                                                        | TOGAF area                                                 |
| --------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| `strategy/`     | Vision, goals and milestones; the operating model of agentic work; the knowledge taxonomy and retention ([`knowledge.md`](strategy/knowledge.md)); the records of the life cycle ([`life-cycle-records.md`](strategy/life-cycle-records.md)) | Architecture Landscape, strategic level                    |
| `capabilities/` | What the organization and its products can do                                                                                                                                                                                                | Architecture Landscape, capability level                   |
| `products/`     | One subfolder per product or front, once there is one to describe                                                                                                                                                                            | Architecture Landscape, segment level; Solutions Landscape |
| `decisions/`    | The decision log, one file per decision of the founder                                                                                                                                                                                       | Governance Log                                             |
| `model/`        | The requirements in SysML, one file each, every one with its source: the stakeholder requirements and the profiles of standards (`compliance/README.md`)                                                                                     | Requirements Management; Architecture Requirements         |
| `compliance/`   | Reviews and dispensations                                                                                                                                                                                                                    | Governance Log                                             |
| `runbooks/`     | How to carry out a recurring procedure of the organization, one file each (the platform's own are in `infrastructure/docs/runbooks/`)                                                                                                        | Operations                                                 |
| `work/`         | Work items, one file each: `open` is ready to be taken in the order of its `priority`; `future` is approved for later and becomes `open` when its condition holds                                                                            | Architecture Roadmap                                       |
| `metrics/`      | The time series of the measures of the way of working, `series.csv`, append-only, written weekly by a pull request                                                                                                                           | ours, outside TOGAF's list                                 |
| `learnings/`    | What was learned while working, before it becomes a rule                                                                                                                                                                                     | ours, outside TOGAF's list                                 |

A design is kept in `model/design/` of the folder that has it: SysML files beside the requirements, one file per design element (a `part def` named by its role, never by a product, with a `doc` of what it is and what it is built from, and a pointer to the decision, ADR or skill that holds the reasoning), allocated with `satisfy <requirement> by <element>;`. The folder is created only when there is a design to put in it; none exists yet. The check that every requirement is satisfied by an element, and every element by a requirement, is written with the first such folder.

The other areas of TOGAF's repository (principles, requirements, standards, skills, agents, roles, memory, references) are in `cocreiamo/.github`, by the rule above. `learnings/` is ours: TOGAF's component list does not name it.

## Checks

`mise run check` is the one entry point, locally and in CI. `model:check` validates `model/` with the SysML v2 pilot of `shared/` and fails on a requirement with no source. The files of `decisions/`, `learnings/` and `compliance/` are checked by the tests of `shared/` (decision and learning front matter, unique ids, authorisations with scope, class and end, one-way doors with a decision, a review report per promotion): `records:check` runs them with `RECORDS_ROOT` pointing here. The templates of those records are in `shared/references/templates/`.

## Provenance

The records were copied, history readable there, from [`cocreiamo/.github`](https://github.com/cocreiamo/.github) at commit `dac7d5c23e5ad590f135016606709b08c03c9870` (`main` on 2026-12-03). The records are the same in `main` at `63ef872bac855277477fce302e1582b27e143c42`. Their earlier history is in that repository; from the copy on, they change only here.

The repository is public: no credential, no data about a person, no name of a tenant, no commercial detail. Licence: AGPL-3.0-only.
