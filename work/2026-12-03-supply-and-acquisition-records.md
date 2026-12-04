---
id: "2026-12-03-supply-and-acquisition-records"
scope: architecture
title: "ISO 12207 gap: acquisition and supply records"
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
  - "strategy/allowed-providers.md"
  - "strategy/dispensations.md"
  - "decisions/2026-12-03-the-freelance-projects-are-clients-and-the-brands-live-in-anima.md"
---

# ISO 12207 gap: acquisition and supply records

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses 6.1.1 (a, d, e) and 6.1.2 (a to f): [`compliance/README.md`](../architecture/compliance/README.md).

No provider has an acceptance record (what was requested, how the provider was accepted, where its terms are kept), and no client or tenant has an agreement or a delivery record. Today a provider is admitted by an entry of `strategy/allowed-providers.md` and a decision record, and the agreement is the provider's own terms of service.

Do: (1) add to the register of allowed providers a column for the acceptance (the decision record and the date) and for where the terms are kept; (2) state for the freelance work what a supply record is (a codename of the client, the scope, the acceptance of the delivery), with codenames only, real names encrypted (ADR 0011 of infrastructure), never in this public repository; (3) state the same for a tenant when the first one exists.

Done when every provider of the register names its acceptance and the form of a supply record is written, with the founder's confirmation of what counts as a client agreement.

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-03, author / iso12207-gaps (opus): partly done. The register of [`strategy/allowed-providers.md`](../architecture/strategy/allowed-providers.md) now names, for each provider, its acceptance (decision record and date) and where its terms are kept; the supply record is three lines of the Log of the delivery work item, with codenames only ([`strategy/life-cycle-records.md`](../architecture/strategy/life-cycle-records.md)). Left open for one reason: the item's own acceptance asks for the founder's confirmation of what counts as a client agreement, which only the founder can give.
- 2026-12-04, author / close-the-12207-profile (sonnet): done. The founder confirmed on 2026-12-04 («per i contratti per ora consideriamoli consulenza quindi ogni caso è a sé ok? per i freelance») that for now each freelance contract is a consulting engagement, each case on its own; this is the confirmation of what counts as a client agreement (decision [`the-12207-profile-is-confirmed-and-freelance-supply-is-consulting`](../architecture/decisions/2026-12-04-the-12207-profile-is-confirmed-and-freelance-supply-is-consulting.md)). The supply record is now one per engagement, with its template and rule in [`strategy/life-cycle-records.md`](../architecture/strategy/life-cycle-records.md); the records of real clients live in `cocreiamo-private` under `freelance/<client>/` and never here. Acquisition was done on 2026-12-03: each provider of the register names its acceptance and where its terms are kept (the server provider is added with the decision of its purchase). No record of a real client is written in this repository; opening the first one in the private monorepo is a step of the founder's session.
