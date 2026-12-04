---
id: "2026-12-03-stakeholder-concerns-without-a-requirement"
scope: architecture
title: "ISO 12207 gap: concerns without a requirement and the agreement of the users"
type: work-item
state: done
owner: founder
author: author / architecture-profile-12207 (sonnet)
priority: normal
created: "2026-12-03"
closed: "2026-12-04"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "strategy/stakeholders.md"
  - "decisions/2026-12-03-the-stakeholder-concerns-are-confirmed.md"
---

# ISO 12207 gap: concerns without a requirement and the agreement of the users

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses 6.4.2 (a, g): [`compliance/README.md`](../architecture/compliance/README.md).

`strategy/stakeholders.md` lists concerns that have no stakeholder requirement yet, and suppliers, partners and investors have no concerns stated. The users exist; the founder agrees the requirements for those who cannot be asked one by one.

Do: for each listed concern, either write the requirement in `model/stakeholder/` or record why not; state the concerns of the three missing stakeholder kinds; state who the users are and how each kind agrees its requirements.

Done when no concern of the map is left without a requirement or a reason.

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-03, author / iso12207-gaps (opus): not done, for a reason that is the founder's. [`strategy/stakeholders.md`](../architecture/strategy/stakeholders.md) states for suppliers, partners and investors only "concerns not stated yet" (the decision `the-stakeholder-concerns-are-confirmed` adds the three kinds with the concerns not stated), so there is no approved concern to use; and writing a requirement for each listed concern is, in that file, a step for the founder to ask for.
- 2026-12-04, author / close-the-12207-profile (sonnet): partly done, left open. Done: [`strategy/stakeholders.md`](../architecture/strategy/stakeholders.md) now states who the users are and how each kind agrees its requirements, from the decision on the tailoring and the answer of the founder of 2026-12-03. Remains, and only the founder can give it: the concerns of suppliers, partners and investors (none is stated), and the instruction to write a requirement for each concern listed under "Concerns without a requirement" or to record why not.
- 2026-12-04, author / close-the-12207-profile (sonnet): done. The founder answered «nessuno per ora» for suppliers, partners and investors ([`the-founder-answers-the-open-questions-of-the-12207-gaps`](../architecture/decisions/2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps.md)); `strategy/stakeholders.md` says so, and the requirements on the data of a client at the end of the relationship are written. The other listed concerns stay listed under 'Concerns without a requirement' with their reason: the founder has asked for no requirement for them yet.
