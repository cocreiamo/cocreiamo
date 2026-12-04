---
id: "2026-12-04-owasp-dsomm-is-a-compliance-profile-run-in-parallel"
date: "2026-12-04"
decided: "OWASP DSOMM is a compliance profile like the others: its activities are written as SysML requirements with sources, applicability and verification, and the profile runs in parallel with the profiles of the standards as the security profile, not after them. This amends the order of rule 1 of compliance/README.md (12207:2026, then 29148, then ISO/IEC 42001) of decision 2026-12-03-conformance-lives-in-compliance-profiles for this one profile; that order still holds for the three standards."
words: "«OWASP DSOMM voglio che scrivi i requisiti etc sono tutte cose che voglio compliance tracciata», «DSOMM non è tracciato come compliance. dovresti», «si fai tutto»"
supersedes: none
alternatives:
  - "Keep one profile at a time and start DSOMM after 42001: the founder asked for it now, and the security gaps were already being opened as work items without a trace to the model."
  - "Track DSOMM as a table in compliance/ written by hand: a table is not checked and drifts; the founder asked for requirements."
  - "Write all five levels now: levels 1 and 2 are what the platform can meet today; levels 3 to 5 are one summary line per sub-dimension until the founder has read the matrix."
applied_in:
  - "architecture/compliance/README.md"
  - "architecture/model/compliance/owasp-dsomm-5-1-0/"
  - "work/2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md"
recorded_by: copilot
---

## Context

The gap report of 2026-12-04 against OpenSSF Scorecard, the Best Practices badge, SLSA and OWASP DSOMM opened work items that cite DSOMM activities, but the activities themselves were nowhere in the model, so nothing showed which were met, which did not apply and which waited.

## Decision

- The activities of levels 1 and 2 of DSOMM 5.1.0 are one requirement file each, in `architecture/model/compliance/owasp-dsomm-5-1-0/`, with the standard string `OWASP DSOMM 5.1.0`, the applicability and the reason, and a verification that is the founder's validation until a system requirement derives from it.
- The licence of the data is GPL-3.0; no text of an activity is copied, and an activity is identified by dimension, sub-dimension, level and id.
- The profile runs in parallel with 12207, 29148 and 42001 and is listed in the table of `compliance/README.md`.

## Consequences

Gaps become work items that the profile links; `mise run model:matrix` prints the DSOMM section. The profile stays open until the founder confirms the matrix.

## Undo

Delete the directory of the profile and the row of the table, and restore rule 1 of `compliance/README.md` by a new decision.
