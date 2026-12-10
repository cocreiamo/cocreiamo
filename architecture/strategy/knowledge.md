# Knowledge of the organization

What the organization knows, where each kind lives, how long it is kept and which skills it needs. It maps what already exists; it adds no record type and no rule to another repository. It answers clauses 6.2.4, 6.2.6 and 6.3.6 of the [12207 profile](../compliance/README.md). Nothing is left to memory ([decision](../decisions/2026-11-28-nothing-left-to-memory.md)), so every row below is a place in git, except where the row says otherwise.

## Taxonomy

| Kind of knowledge       | What it holds                                       | Where it lives                                                       | Status is read from                                             |
| ----------------------- | --------------------------------------------------- | -------------------------------------------------------------------- | --------------------------------------------------------------- |
| Decisions               | What the founder decided, in their words            | `decisions/`                                                         | `supersedes` of the later record                                |
| Learnings               | What was learned before it became a rule            | `learnings/`                                                         | its `status` (captured, promoted, rejected)                     |
| Postmortems             | An incident or nonconformity, its cause and its fix | `postmortems/`                                                       | open, closed only when a protection exists                      |
| Risks                   | A risk, its treatment and its review                | `risks/`                                                             | open or closed, with the date of the last review                |
| Work                    | What is to be done and what was done                | `work/`                                                              | `state` (open, in-progress, done, dropped, future)              |
| Strategy and landscape  | Vision, operating model, stakeholders, providers    | `strategy/`, `capabilities/`, `products/`, `portfolio/`              | the file; a changed rule is a later decision                    |
| Requirements            | What is required, each with its source              | `model/` here, `requirements/` of each repository                    | the model check                                                 |
| Rules                   | Principles, standards, skills, agents, roles, terms | `shared/` (`principles/`, `standards/`, `skills/`, `agents/`)        | the file; a skill follows the open format                       |
| Technology knowledge    | What is true of a tool for anyone                   | `skills/using-*` of `shared/`                                        | the version of the tool in `mise.toml`                          |
| Standards of the field  | The norms read to decide (ISO, IEEE, TOGAF)         | outside git, in the private library; only clause numbers are written | the edition named in each requirement                           |
| The session of an agent | What one instance knew                              | nowhere: it ends with the instance                                   | not kept (`an-instance-keeps-no-memory-and-records-are-in-git`) |

A record is history. It is not rewritten to match what is true today: a later record supersedes it and names it, and the state of the earlier one says so.

## Status and retention

One table says how long each kind of thing is kept and by what. A store that is not in the table is a defect, as a store without a row in the infrastructure's erasure page is.

| What                                   | Kept                                                                                                                                                     | By what                                               | Source                                                             |
| -------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------- | ------------------------------------------------------------------ |
| Records and code in git                | For as long as the repository exists; nothing is deleted or rewritten, an old record keeps its place and its state says it is superseded, done or closed | git history of the repository                         | `records-are-markdown-in-git-tools-are-adapters`                   |
| Run logs and artifacts of the pipeline | Artifacts of the infrastructure workflows seven days (`retention-days`); run logs as long as GitHub keeps them                                           | the workflow files; GitHub                            | infrastructure `docs/privacy/records-of-processing.md`, activity 2 |
| State of the pipeline                  | Every write keeps the version before it; an earlier version goes only when it is older than a year and followed by at least ten newer ones               | the versioning and lifecycle rule of the state bucket | infrastructure `bootstrap/state.tf`                                |
| Cache of builds                        | By age, per prefix, as the variable of the cache sets                                                                                                    | the lifecycle rule of the cache bucket                | infrastructure `build-cache/cache.tf`                              |
| Backups                                | None today: the infrastructure keeps no backup of personal data                                                                                          | not applicable                                        | infrastructure `docs/privacy/records-of-processing.md`, scope      |
| Personal data                          | None in git (codenames only, real names encrypted); where a provider holds some, as long as the activity needs it and no longer                          | the erasure page of the infrastructure                | infrastructure `docs/privacy/erasure.md`, ADR 0011                 |
| Messages and sessions of the founder   | Not retained as knowledge; what matters is written as a record before the session ends                                                                   | the rule that nothing is left to memory               | `nothing-left-to-memory`, `an-agent-keeps-no-private-memory`       |

Unverified: the retention of run logs is GitHub's own and is not read from its current terms; the cache ages are the values the infrastructure sets, not repeated here.

## Skills the organization needs

What the work needs is met by a skill of the agents or by the founder with the copilot. The list of agent skills is the directory `skills/` of `shared/`, never copied here; a need is added to the table when a vertical makes it real.

| Need                                                | Met by                                                                                             |
| --------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| Decide, and take the decisions that are doors       | The founder, with `recording-decisions`, `preparing-a-decision-request`, `crossing-a-one-way-door` |
| Platform engineering: cloud, repositories, delivery | The platform team, with the `using-*` skills of each tool                                          |
| Database product                                    | The product team, with the skills of the product repository                                        |
| Judging a change                                    | The reviewer role, with `judging-a-lot` and `running-tests`                                        |
| Reading law and standards (AI Act, GDPR, ISO)       | The founder with the copilot; sources read when needed, never from memory                          |
| Support and operation of the verticals              | Not yet needed: no vertical is live                                                                |

The development of a skill is its change history: a skill is a file and changes by pull request, with a learning behind it (`learning-cycle`). The founder's own development is not written here.

## Models of the agents

An agent says which kind of model it needs (`model-class`: author or judge); the generator maps the class to a model. Both classes run on Sonnet today (`MODEL_CLASSES` of `shared/`, `mise-tasks/generate/generate_tool.py`), as the stakeholder map says of the factory agents. The exact version of the model is not pinned in git (unverified: it is what the tool resolves for that name).

A change of the model of a class is a change of that mapping: a pull request that names it, reviewed like a change of a skill, with a line in the table below. A version that the tool changes by itself is noted here when the founder sees it.

| Date       | Class            | Model  | Change                                                             |
| ---------- | ---------------- | ------ | ------------------------------------------------------------------ |
| 2026-12-03 | author and judge | Sonnet | The state when this table was written (a first line, not a change) |
