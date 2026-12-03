---
id: "2026-12-03-conformance-lives-in-compliance-profiles"
date: "2026-12-03"
decided: "No skill per standard. Conformance to a standard lives in architecture/compliance/<standard>.md, a clause-by-clause matrix (clause, applies?, evidence, gap to work item) citing clause numbers, never text; one standard at a time: ISO/IEC/IEEE 12207:2026, then 29148, then ISO/IEC 42001."
words: "(relayed by the coordinator, not verbatim) Point 7 of the founder's answer of 2026-12-03: no skill per standard; conformance in compliance profiles; one standard at a time, 12207:2026 first, then 29148, then 42001."
supersedes: none
applied_in:
  - "compliance/README.md"
  - "work/2026-12-03-compliance-profile-12207-2026.md"
recorded_by: copilot
---

## Context

The standards of the private library (ISO, IEEE and others) are read to anchor the operating model. A skill per standard would copy their text into agent context and could not show what is met.

## Decision

- No skill per standard.
- A profile per standard in `compliance/<standard>.md` with the format of `compliance/README.md`. Evidence points to a skill rule, a check or a record; a gap points to a work item.
- Order: 12207:2026, 29148, 42001. The next starts when the previous profile is done.

## Consequences

Gaps found by a profile become work items in the normal backlog. The private library stays private; only clause numbers are written here.

## Undo

Change the order or the format by a new decision.
