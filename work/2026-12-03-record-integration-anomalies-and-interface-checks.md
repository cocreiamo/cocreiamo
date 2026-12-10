---
type: work-item
state: done
owner: platform
assignee:
author: platform / test-health (sonnet) from .github
created: "2026-12-03"
closed: "2026-12-06"
priority: normal
satisfies: none
satisfies-reason: "a proposal for a record form and a check, to be decided by the founder before a requirement is written"
outcome: record
links: []
touches: []
---

# Record integration anomalies and check the interfaces across repositories

## Description

Request of the profile of ISO/IEC/IEEE 12207:2026, clause 6.4.8 (`model/compliance/iso-iec-ieee-12207-2026/` of `cocreiamo/architecture`, its pull request 16): "interfaces across repositories are checked only through the adopters' trial; no record of integration anomalies (e)".

Proposal, to be decided by the founder:

1. **Integration anomaly = a problem report with a class.** The work record type `problem-report` already exists (`memory/README.md`). Add one optional front-matter field, `integration: <repository>/<interface>` for the other side of the anomaly, and the section `## Interface` (the interface by its neutral name, the two repositories, what each side expected and what it got). The record lives in the `work/` of the repository that owns the interface and links the other repository's record, as every problem is filed with the owner of the thing (`agents/agent-model.md`). `work:check` accepts the field and the section when `integration` is present.
2. **An interface is declared once, in the model of the repository that provides it:** a SysML `interface def` or a requirement named by the interface, with a `@Source`, and a verification that is a contract test of the interface (the shape of the call or the file, never the provider's product name).
3. **The cross-repository check:** a consumer repository lists, in `model/interfaces.toml`, the interfaces it depends on, each with the provider repository and the commit it pins (as `shared/` is pinned); a scheduled workflow of the platform runs the provider's contract tests against the pinned commit and against the provider's default branch, and opens a problem report with `integration` when they differ. It runs at the runtime moment and costs one job a day (`skills/verifying-hosted-first/SKILL.md`).
4. **Order of integration** (the "planned order" of the clause) is the order of the epics in `portfolio/` of the architecture repository, and is not checked here.

Acceptance: the founder decided the proposal or changed it; the metamodel has a row for the interface; a fixture shows `work:check` accepting an integration anomaly and refusing a malformed one; the scheduled check opens a record for a deliberately broken interface of a scratch repository.

## Log

- 2026-12-03T00:00Z opened by platform / test-health (sonnet)
- 2026-12-04, author / close-the-12207-profile (sonnet): left open: the item itself asks for the founder's decision on the proposal (the `integration` field and the section `Interface` of a problem report, the declaration of an interface in the model, the scheduled cross-repository check). The confirmation of the profile of 2026-12-04 does not cover it. Also note: the clause 6.4.8 of the profile now says that integration is the merge queue on main, not an integration branch of a wave.
- 2026-12-04, author / close-the-12207-profile (sonnet): decided yes by the founder ([`the-founder-answers-the-open-questions-of-the-12207-gaps`](../architecture/decisions/2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps.md)); partly done. Done: the field `integration: <folder>/<interface>` and the section `## Interface` of a problem report are accepted by `work:check` and refused when malformed (requirement `anIntegrationAnomalyNamesItsInterface`, with its test and its `_detects_violation` companion, and the field in `shared/memory/README.md`); the contract tests of an interface are the requirement `componentInterfacesHaveContractTests`. Remains: the line of the template `shared/references/templates/work-record.md` and the field in the pull request template (both owned by other changes); `model/interfaces.toml` and the scheduled check that runs the provider's contract tests against the consumer's pin; the row of the metamodel for the interface.
- 2026-12-06, author / close-the-12207-profile (opus): done, with the rest split. The line of the template `shared/references/templates/work-record.md` (section `## Interface`) is added and `shared/METAMODEL.md` has a row for the interface; the pull request template carries no field of its own for it, since the anomaly is a problem report. `model/interfaces.toml` and the scheduled check wait for the first interface that two folders share, as the founder decided: [`scheduled-check-of-interfaces-across-folders`](2026-12-06-scheduled-check-of-interfaces-across-folders.md), `future`. Until then `conformanceByProfile` stays unsatisfied for clause 6.4.8 (the cross-folder check).
