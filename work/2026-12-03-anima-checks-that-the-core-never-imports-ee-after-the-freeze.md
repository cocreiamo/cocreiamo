---
id: "2026-12-03-anima-checks-that-the-core-never-imports-ee-after-the-freeze"
scope: architecture
title: "Anima: a requirement and a check that the core never imports ee/"
type: work-item
state: dropped
closed: "2026-12-12"
owner: product
author: author / architecture-stakeholders (sonnet)
priority: low
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "decisions/2026-12-03-the-ee-boundary-is-enforced-by-a-check.md"
  - "decisions/2026-12-03-ee-takes-the-polyform-free-trial-licence.md"
value: 3
time-criticality: 1
risk-reduction: 5
size: 3
---

# Anima: a requirement and a check that the core never imports ee/

## Description

Repository: anima. State `future`: it becomes `open` when the anima freeze ends (founder, 2026-12-03). Nothing in anima is touched before.

The requirement, ready to be built as one file in anima's model (the stakeholder-level wording; the system requirement that derives from it and the check are written in anima):

```sysml
requirement coreIndependentOfEe {
    doc /* The core shall never import from ee/, and the core shall build and
         * pass its tests with ee/ deleted. */
    @Source { kind = SourceKind::decision; decision = "2026-12-03-the-ee-boundary-is-enforced-by-a-check"; }
    subject anima : Anima;
}
```

Source: [`the ee/ boundary is enforced by a check`](../architecture/decisions/2026-12-03-the-ee-boundary-is-enforced-by-a-check.md). The wording of `subject` and the verification follows the conventions of anima's model when it is written there.

Verification, a check that runs in CI:

1. Import check: no file of the core imports from `ee/`; it fails on the first one.
2. Deleted-tree check: on a copy of the tree with `ee/` deleted, the core builds and its tests pass.
3. A companion test that detects a violation: a fixture core file that imports from `ee/` must make check 1 fail, and a fixture that needs a module of `ee/` at build time must make check 2 fail. A check that cannot fail proves nothing.

Also in anima's product management: the list of the modules of `ee/` (the founder's examples are in the decision; the list itself is not decided here).

Done when the requirement exists in anima with this verification, the check and its companion test run in CI, and the list of `ee/` modules has a home in Anima's product management. This is not legal advice; the commercial contract is checked case by case.

## Log

- 2026-12-03, author / architecture-stakeholders (sonnet) from architecture: created from the ee/ boundary decision of the founder.
- 2026-12-03, author / architecture-stakeholders (sonnet) from architecture: the founder confirmed this item as backlog to build: «allora controllo etc entra in backlog come requisito da costruire». The item carries the requirement itself; target repository anima, state `future` until the freeze ends.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. asks for a requirement in anima's old SysML model; anima requirements withdrawn (decision 2026-12-11)
