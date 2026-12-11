# Memory

Approved by the founder on 2026-12-03. An instance keeps nothing: what outlives it is a record in git.

## Kinds of information and where each lives

| Kind             | What it holds                                         | Where it lives                                    |
| ---------------- | ----------------------------------------------------- | ------------------------------------------------- |
| Organizational   | Principles, standards, decisions, requirements, terms | This repository                                   |
| Team             | The charter, learnings and records of one team        | The repositories of that team                     |
| Work in progress | Work items, messages, handovers                       | `work/` of the repository that owns the work      |
| Episodic         | What happened: task records, incidents, postmortems   | `memory/` records, distilled by the platform team |
| Instance         | Context of one session                                | Nowhere: it ends with the instance                |

## The record

One file in markdown with front matter. The record in git is the source of truth; any tool that shows it (a mailbox, a board) is an adapter, replaceable without changing the record. GitHub issues are not used.

- **Location**: work lives in `work/` of the repository that owns the thing, one file `<yyyy-mm-dd>-<slug>.md`, flat; `mise run work:index` writes `work/INDEX.md`, which lists the records by state and type; it is generated where it is read and never committed, so that two changes never conflict on it.
- **Front matter** of a work record: `type` (work-item, problem-report, change-request, decision-request, incident, discussion), `state` (open, in-progress, done, dropped; `future` for backlog not yet planned), `owner` (the team), `assignee` (`<agent> / <instance> (<model>)`, empty while open), `author`, `created`, `links`, `touches` (the files or globs it changes), `satisfies` (a work-item names the requirements it satisfies, as `[requirementName]`, or `none` with a `satisfies-reason`; `mise run requirements:trace` checks it), and optionally `priority` (high, normal, low), `outcome` and `target`; on a record still to be done (open, in progress, future), its cost of delay: `value`, `time-criticality`, `risk-reduction` and `size`, each one of 1, 2, 3, 5, 8, 13, 20, proposed by the session and corrected by the founder, from which the index ranks each state by WSJF, (value + time-criticality + risk-reduction) / size (decision `2026-12-11-the-queue-never-stalls`); and, on a problem report that is an anomaly across two folders, `integration: <folder>/<interface>` with a section `## Interface` before the Log (what each side expected and what it got). A date that must not be forgotten is `due` (yyyy-mm-dd), repeated by `every` (`P3M` or `3 months`; the closed record is followed by the next occurrence, `mise run work:next`); `source` names what a generated record came from, so that `mise run due:scan` never files a source twice (the deadline registers, rotations, dispensations ending `Ends: yyyy-mm-dd`, a `future` record's `When: <stem>`; the scheduled workflow `due.yml`). The template is `references/templates/work-record.md`; `mise run work:check` checks it.
- **Outcome and target**: `outcome` is `change` (the default: the result is a change to the repository) or `record` (the result is a record in git, as a spike answers one open decision; reading logs and measurements that already exist is not a spike). `target` names the consumer repository whose product the work tries or serves, as the adopter did; the author then works only from what a consumer of that repository has. Spike and adopter are not roles: they are these two fields of a work item (`roles/author.md`).
- **State `future`**: backlog not yet planned; it has no assignee and nothing takes it until its state becomes `open`.
- **Sections**: Description, Evidence (a problem report: traces, logs, commands and their output), and Log, last: signed, dated entries appended by the commits.
- **Taking a record**: by pushing its branch `work/<file stem>` (`principles/working-modes.md`).
- **Author**: every record and commit carries its author's signature: agent (team), instance, model, repository of origin, as `author: platform / <instance> (sonnet) from infrastructure`; a commit carries `Authored-By: <agent> / <run> (<model>)` when an agent acts alone, or `Assisted-By: <agent> (<model>)` when a developer's copilot helped.
- **On the record**: agents speak only in records in git, reviewed by pull request; nothing is decided in a private channel.
- **Never in another's name**: no agent writes in the name of another or queries another outside the record; a relay names the real author.
- **Whoever finds a problem files it** as a work item or problem report with the owner; a problem report carries its evidence (traces, logs, commands and their output).

| Type             | States                                                            |
| ---------------- | ----------------------------------------------------------------- |
| work item        | open, in progress, done, dropped (and future)                     |
| change request   | proposed, approved, rejected, done                                |
| problem report   | reported, cause found, fixed, closed                              |
| incident         | open, mitigated, closed (cause becomes a problem report)          |
| decision request | open, decided, withdrawn                                          |
| message          | sent, answered, closed                                            |
| discussion       | open, converted to a work item or a decision request, closed      |
| task record      | written (`memory/task-record.md`)                                 |
| learning         | captured, promoted, rejected (`references/templates/learning.md`) |
| postmortem       | open, closed only when a protection exists                        |

Every work record, whatever its type, takes the `state` values of its front matter above (decided 2026-12-03); the finer states of the types in this table are not used by a record.

Unverified: the states are a first proposal.
