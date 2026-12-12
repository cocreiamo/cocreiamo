---
id: "2026-12-09-work-records-already-done-or-never-startable"
scope: .
title: "Open work records whose work is already done on the platform: propose closing"
type: work-item
state: done
closed: "2026-12-12"
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: low
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: []
touches:
  - "work/"
value: 2
time-criticality: 2
risk-reduction: 1
size: 1
---

# Open work records whose work is already done on the platform: propose closing

## Description

Found by reading the settings the records ask for. Each needs the owner to confirm the acceptance line and set `state: done` with an activation line (rule 12 of `releasing-a-component`):

1. `2026-12-04-protect-the-main-branch-of-the-public-monorepo`: rulesets `main`, `green-refs`, `release-tags`, `work-branches` are active (`gh api repos/cocreiamo/cocreiamo/rulesets`).
2. `2026-12-03-protect-work-branches`: ruleset `work-branches` active.
3. `2026-12-04-turn-on-private-vulnerability-reporting`: `gh api repos/cocreiamo/cocreiamo/private-vulnerability-reporting` answers `enabled: true`.
4. `2026-12-04-work-index-is-not-committed`: `work/INDEX.md` is absent and `work:index:check` fails a committed one.
5. `2026-12-04-root-check-in-depends`: the root task `check` is described as running every check with none waiting for another.

Not closable: `2026-12-04-sign-the-contributor-licence-agreement-with-a-workflow` (no workflow found in `.github/workflows/`).

Severity: minor.

Acceptance: each of the five is closed or its remaining acceptance line is written in its Log.

Verified by: `mise run work:check`; counts of `state: open` in the weekly series.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity minor
- 2026-12-09T12:00Z platform / stabilise-work-records (sonnet) from cocreiamo: each record verified against the API and the files (see its own Log). Closed as done: items 1 (`protect-the-main-branch-of-the-public-monorepo`) and 5 (`root-check-in-depends`). Left open with the remaining acceptance written in their Log: item 2 (`protect-work-branches`: the code allows deletion of a `work/*` branch on purpose, the record asks to refuse it; the founder decides), item 3 (`turn-on-private-vulnerability-reporting`: the setting is on; the advisory address and the response process in SECURITY.md remain), item 4 (`work-index-is-not-committed`: the index part is met; deriving the `CHECKS` register of `test_model.py` remains). Not closable, confirmed: `sign-the-contributor-licence-agreement-with-a-workflow` (no workflow in `.github/workflows/`). This record stays open until those three are settled.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. four of the five records are now state: done (protect-main, protect-work-branches, vulnerability-reporting, root-check-in-depends); the others carry their own open record
