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
satisfies-reason: "a proposal for a place and a check, to be decided by the founder before a requirement is written"
outcome: record
links: []
touches: []
---

# Give every repository a place for design and allocate requirements to it

## Description

Request of the profile of ISO/IEC/IEEE 12207:2026, clause 6.4.5 (`model/compliance/iso-iec-ieee-12207-2026/` of `cocreiamo/architecture`, its pull request 16): "no uniform place of design in each repository; the allocation of requirements to design elements (b, h) is not checked". Today design lives in ADRs, skills and decisions, where the requirements cannot be allocated to it.

Proposal, to be decided by the founder:

1. **The place:** `model/design/` of each product or platform repository (`requirements/` in this one, which has no design apart from its tools): SysML v2 files beside the requirements, one file per design element, a `part def` named by role and never by product, with a `doc` that says in one paragraph what it is and what it is built from, and a pointer to the ADR, skill or decision that holds the reasoning. The reasoning stays in ADRs; the place holds the elements and their allocation.
2. **The allocation:** the SysML statement the model already uses, `satisfy <requirement> by <design element>;`, in the file of the element, replacing the generic `by toolchain` as a design element is named. No new notation.
3. **The checks, each a requirement with its test and its companion:** every requirement of a repository that has a design place is satisfied by at least one design element (a list of exceptions with reasons, as `EXCEPTIONS` of `tests/test_model.py`); every design element satisfies at least one requirement; every design element names its ADR, skill or decision. They are added to `mise run requirements:trace`, which already reads the `satisfy` relations of the export.
4. **Adoption:** the check is off in a repository until it creates `model/design/`; the platform and the products adopt one by one, the first being `cocreiamo/infrastructure`, whose ADRs are the design.

Acceptance: the founder decided the proposal or changed it; the metamodel (`METAMODEL.md`) has a row for the design element; `requirements:trace` fails on a requirement with no design element and a design element with no requirement in a fixture.

## Log

- 2026-12-03T00:00Z opened by platform / test-health (sonnet)
- 2026-12-04, author / close-the-12207-profile (sonnet): left open: the proposal (a `model/design/` in each repository, `satisfy` relations, three checks, adoption one by one) awaits the founder's decision; the confirmation of the profile of 2026-12-04 does not cover it.
- 2026-12-04, author / close-the-12207-profile (sonnet): decided yes by the founder ([`the-founder-answers-the-open-questions-of-the-12207-gaps`](../architecture/decisions/2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps.md)); partly done. The convention is written in [`README.md`](../architecture/README.md) of the architecture folder: `model/design/` in the folder that has a design, one SysML file per element, allocated with `satisfy`; the folder is created only where there is a design, and none exists yet. Remains: the three checks (every requirement satisfied by an element, every element satisfying a requirement and naming its reasoning), written with the first `model/design/`, the first being `infrastructure`; and the row of the metamodel.
- 2026-12-06, author / close-the-12207-profile (opus): done, with the rest split. The convention is in `architecture/README.md` and the metamodel (`shared/METAMODEL.md`) has a row for the design element. The three checks are written with the first `model/design/`, none of which exists, and they change the trace tool owned with the requirements model: [`checks-of-the-design-place`](2026-12-06-checks-of-the-design-place.md), `future`. Until then `conformanceByProfile` stays unsatisfied for clause 6.4.5 (b, h).
