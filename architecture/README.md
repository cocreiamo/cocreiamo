# architecture

The folder `architecture/` of the cocreiamo monorepo holds what code, tests, checks and pipelines read: the requirements model, the typed tools that check it, the series of measures, and the few records that those name. The terms are in the [glossary](../shared/GLOSSARY.md).

The rest of the architecture of the organization (the strategy, the decision log, the learnings, the postmortems, the compliance reviews, the runbooks that no code names) is kept in the private knowledge base. A record that code still names stays here, at the same path, so the name keeps resolving.

## The split by use

- [`shared/`](../shared) holds what an agent working in any other folder must read: the glossary, the principles, the standards, the skills, the agents, the roles, the requirements that tooling checks, and the mechanism (hooks, generator, mise tasks).
- This folder holds what a check reads. A file belongs here only when code, a test, a generated file, a CUE fact, a workflow or a check reads or names it. Anything else belongs in the private knowledge base.

## Layout

| Path            | Holds                                                                                                                                                           |
| --------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `model/`        | The requirements in SysML, one file each, every one with its source: the stakeholder requirements and the profiles of standards, with the lists the checks keep |
| `tools/`        | The typed commands of the folder: the sources of the model, the compliance matrix, the monthly review (with their tests)                                        |
| `metrics/`      | The time series of the measures of the way of working, `series.csv` (append-only, written weekly by a pull request) and `flow.csv` (written daily)              |
| `decisions/`    | The decision records that a model source, a baseline, a readiness item or an infrastructure document names by id; the others are in the private knowledge base  |
| `learnings/`    | The learning records that code or a model source names by id; the others are in the private knowledge base                                                      |
| `strategy/`     | The records that readiness items and the register of providers name (`allowed-providers.md`, `security-case.md`, `stakeholders.md`)                             |
| `runbooks/`     | The runbooks that workflows and the catalog of the components name                                                                                              |
| `risks/`        | The risk records, read by the monthly review                                                                                                                    |
| `capabilities/` | Named as evidence by readiness items                                                                                                                            |
| `portfolio/`    | Named by `CODEOWNERS` and by the practice check                                                                                                                 |

## Checks

`mise run check` is the one entry point, locally and in CI. `model:check` validates `model/` with the SysML v2 pilot of `shared/` and fails on a requirement with no source, or whose decision record is not in `decisions/`. The records left in `decisions/` and `learnings/` are checked by the tests of `shared/`: `records:check` runs them with `RECORDS_ROOT` pointing here. The templates of the records are in `shared/references/templates/`.

## Provenance

The records were copied from the former `.github` repository (now `shared/`) at commit `dac7d5c23e5ad590f135016606709b08c03c9870` (`main` on 2026-12-03). Their earlier history is in the history of the former repository.

The monorepo is public: no credential, no data about a person, no name of a tenant, no commercial detail. Licence: AGPL-3.0-only.
