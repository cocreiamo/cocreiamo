---
id: "2026-12-09-an-automatic-block-has-no-break-glass"
scope: .
title: "No automatic block of the monorepo documents how the founder passes it in an emergency"
type: work-item
state: open
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: []
touches:
  - "shared/principles/handling-denials.md"
  - "architecture/runbooks/"
  - "shared/hooks/README.md"
value: 5
time-criticality: 3
risk-reduction: 8
size: 5
---

# No automatic block of the monorepo documents how the founder passes it in an emergency

## Description

Found by searching the repository for "break-glass": no skill, runbook or check names one. The automatic blocks are: the hooks of `shared/hooks/` (bare interpreters, GitHub polling, recursive removal, sleep loops), the one-way-door patterns, `workflows:check`, `secrets:check` and the pre-push scan, the `main`, `work-branches`, `green-refs` and `release-tags` rulesets with the required check, `flaky:check`, and the kill switch of the agent port (`AGENTS_ENABLED`). The rule is "when a check blocks an action, do not work around it; report it", which is right for an agent and leaves the founder, when a block is wrong and the pipeline is red, with the platform settings as the only way (a change of setting is a one-way door).

Severity: major (a block with no exit is worked around under pressure, outside the record).

Acceptance: one runbook `architecture/runbooks/break-glass.md` (it does not exist yet; the skill `shared/skills/providing-a-break-glass` is the nearest) lists, for each block above, who may pass it (the founder only), the exact act (the bypass actor of the ruleset, a named label, a variable such as `AGENTS_ENABLED`), what it logs (a record in `work/` opened by the act, the audit log), and how it is closed again; a test asserts that every ruleset and hook named in `shared/` appears in the runbook, with a `_detects_violation` companion. No agent uses it: the skill `handling-denials` says so.

Verified by: the test; the founder's confirmation of the summary in chat (decision of 2026-12-04: a summary confirmed, quoted).

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. The text named hooks written in Python, which are gone.
