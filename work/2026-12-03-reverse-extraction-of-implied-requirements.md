---
id: "2026-12-03-reverse-extraction-of-implied-requirements"
scope: architecture
title: "Reverse extraction of the requirements that are implied and not written"
type: work-item
state: dropped
closed: "2026-12-12"
owner: founder
assignee: copilot / cocreiamo (sonnet)
author: coordinator
priority: low
created: "2026-12-03"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "compliance/README.md"
  - "shared/requirements/traceability.sysml"
value: 5
time-criticality: 2
risk-reduction: 8
size: 20
---

# Reverse extraction of the requirements that are implied and not written

## Description

Owned by the founder with the copilot. The founder's words: «e poi potremo estrapolare requisiti sysml a ritroso non esistenti da ciò che è stato fatto per vedere livello compliance».

From what already exists (the rules of the skills, the checks, the tests and the records: decisions, work, learnings, postmortems) derive the requirements that the organization already meets without having written them, as SysML requirements of `model/`, one file each, each with its source (`@Source`: the decision, the stakeholder requirement or, once the profile exists, the clause it meets). Then compare them with the requirements of the compliance model: a clause with no such requirement behind it is a gap, a clause with one is evidence. The result is the measure of the level of compliance, and the matrix (`mise run model:matrix`) shows it.

Done when, for the standard whose profile is written first (ISO/IEC/IEEE 12207:2026), every skill rule and check of `.github` is either behind a requirement of the model or recorded as not needing one, and every applicable clause shows evidence or a gap with a work item.

This item starts when the profile of [`2026-12-03-compliance-profile-12207-2026`](2026-12-03-compliance-profile-12207-2026.md) has its first clauses; it does not change a rule (a rule that a gap needs is a work item of the platform).

## Found, not written

Rules of the skills that no requirement states yet, below the cap of forty (the cap was not reached after the merge of duplicates):

- The plan of a wave lives in the repository, never only in the notes of a session (`composing-agents`, rule 4).
- A handover states what is in flight, what was decided, what is next, what must not be done and what is unverified (`composing-agents`, rule 5).
- A report never calls a step the last before the first whole run on the real path (`reporting-to-the-leader`, rule 3).
- A report names each thing by what it does before its label (`reporting-to-the-leader`, rule 4).
- A request for a decision has one numbered line per choice and each line stands alone (`preparing-a-decision-request`, rules 2 and 4).
- A report of the lots to the founder is one table, never a narrative per agent (`running-a-lot`, rule 22).
- The work is done test first (`running-tests`, rule 15).
- A test of traceability reads the export and never the text of a file (`using-sysml-pilot`, rule 9).
- Incomplete work that is merged sits behind a flag that is off by default (`working-modes`, rule 11).
- A comment never says what the next line does, the history of a change or how the author got there (`writing-comments`, rule 3).
- A line enters the core only when it applies to every action, fits one line and is enforced (`writing-standards`, rule 2).
- A text at its size limit is split, never condensed (`writing-standards`, rule 14).
- The number of a retired rule is never reused (`writing-standards`, rule 9).
- A list that two branches both extend holds one entry per line or per file (`writing-standards`, rule 20).
- A check of a pull request reads exactly what the pull request adds (`verifying-hosted-first`, rule 8).
- What is hidden from ordinary code stays seen by the checks of what it declares (`designing-guards`, rule 2).
- A check quantifies over a set discovered from the system, never a hand-kept list (`writing-fitness-functions`, rule 3).

The technology skills (`using-keycloak`, `using-openbao`, `using-postgresql-oauth`, `using-podman`, `using-quadlet`, `using-bootc`, the local-model skills) state observed behaviour of a tool and not a rule the organization keeps, so no requirement is extracted from them. The state stays `in-progress` until the seventeen above are written or recorded as not needing one, and until the infrastructure and service models are read the same way.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: created from the founder's words on the migration plan.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: backward extraction for the platform and shared parts. The skills of `shared/skills/` were read for their "must", "never" and "shall" rules, and each was compared with the 227 requirements of `shared/requirements/`. The tests of `shared/tests/` all name a verification (no orphan test), so the gaps are in the skills. Thirty-six requirements are written (three rules about never weakening a check are one requirement; two more rules are not written because a requirement of the architecture or governance model already states them: an agent keeps no private memory is `instanceKeepsNoMemory`, an autonomous agent never changes its governing mechanism is `governancePathsChangeOnlyWithTheFoundersApproval`), ranked by risk (security and one-way doors first, then triage and judging, then records and comments), each `proposed`, with a source decision, a framed concern and its verification pending.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; no reverse extraction), founder's approval of 2026-12-12 («si per tutto come consigli»).
