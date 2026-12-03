---
number: 20
title: Nine requirements written with the work that built them are confirmed by the founder
status: accepted
date: 2026-12-03
decision-makers:
  - founder
---

# Nine requirements written with the work that built them are confirmed by the founder

## Context and Problem Statement

Nine requirements of `model/infrastructure.sysml` were written together with the work that built them, and no ADR or decision asked for them, so their source was `unknown`. A requirement without a source cannot be traced to a decision. Does the founder stand behind them?

## Decision Drivers

- Every requirement names the record that asked for it.
- A requirement nobody decided is either removed or confirmed; it is not left unowned.

## Considered Options

- The founder confirms the nine requirements, and this record is their source
- Remove the requirements and the checks that verify them
- Leave the source `unknown`, with a warning

## Decision Outcome

Chosen: the founder confirms the nine requirements. On 2026-12-03 the platform asked whether each stands; the founder answered «si per tutti». Each requirement now names this ADR as its source.

- R5: every known gap of an adopted component is recorded in one register, and every workaround names its entry.
- R6: every derivable file is generated, and a check fails when a generated file is out of date.
- R36: every deadline no platform reminds of is declared in one register, and the maintainer is told at least 30 days before.
- R37: every stored credential declares how often it is replaced, or why never, and an overdue one is reported.
- R38: the domains whose expiry is watched are exactly the domains the repository declares as owned.
- R42: the permissions of the tokens the pipeline uses are a declaration given by the pipeline when it applies; a permission is added and never removed that way.
- R43: the credential with which a site's repository publishes reaches that site's storage alone; two sites never share storage.
- R45: one page, drawn from a declaration, shows what the platform holds and what each thing gives to another; the declaration is refused when it leaves something out.
- R47: the sites are listed once, and every service that needs the list reads it from where the pipeline writes it.

### Consequences

- Good: no requirement has the source `unknown`; the shared check stops warning.
- Good: the confirmation is recorded in the founder's words, in `architecture/decisions/2026-12-03-adrs-accepted-and-unsourced-requirements-confirmed.md`.
- Neutral: R22, R23, R24 and R32 still cite ADRs by a reading, tracked in `work/2026-12-03-resolve-the-unknown-sources-and-adopt-the-source-library.md`.

### Confirmation

The check of the model that every requirement names a source.

## Pros and Cons of the Options

### The founder confirms the nine requirements

- Good: the checks that exist keep their reason.
- Bad: none found.

### Remove the requirements

- Good: nothing left without a decision.
- Bad: it removes working checks (deadlines, rotation, the map) that the founder wants.

### Leave the source unknown

- Good: no work.
- Bad: the requirement stays untraceable and the check keeps warning.
