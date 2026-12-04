---
id: "2026-12-03-knowledge-and-information-records"
scope: architecture
title: "ISO 12207 gap: taxonomy, retention and skills list"
type: work-item
state: done
owner: founder
author: author / architecture-profile-12207 (sonnet)
priority: low
created: "2026-12-03"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "decisions/2026-11-28-nothing-left-to-memory.md"
  - "decisions/2026-11-29-an-agent-keeps-no-private-memory.md"
  - "strategy/operating-model.md"
---

# ISO 12207 gap: taxonomy, retention and skills list

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses 6.2.4 (a, c), 6.2.6 (a, e) and 6.3.6 (d, e): [`compliance/README.md`](../architecture/compliance/README.md).

Three small gaps of the same kind: the knowledge assets are not listed by kind (skills, standards, learnings, postmortems, decisions); the use of knowledge is not analysed; the skills the projects need and the changes of the agents' models are not stated as a list; and no rule says how long a record is kept or which status it has (current, superseded, archived).

Do: one page in `strategy/` with the kinds of knowledge asset and where each lives; a rule of retention (git keeps everything; say it, and say what is archived); the list of skills the verticals need, kept with the agents' composition; a model change of an agent is recorded like a skill change.

Done when the page and the rule exist and each is reachable from `README.md`.

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-03, author / iso12207-gaps (opus): done. The taxonomy of the knowledge assets, the table of retention and status, the list of needed skills and the table of the models of the agents are one page, [`strategy/knowledge.md`](../architecture/strategy/knowledge.md), reachable from `README.md`; it maps what exists and adds no record type. Remains, in clause 6.2.6 (e): the use of knowledge is read only through the recurrence counts of the learning cycle; no other data of use is collected.
