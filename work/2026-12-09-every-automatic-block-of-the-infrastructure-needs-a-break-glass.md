---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-03-activate-the-approval-of-applies-by-the-pipeline.md"]
touches:
  - "infrastructure/docs/runbooks/pipeline.md"
  - "infrastructure/doors.toml"
  - "infrastructure/docs/runbooks/leaked-credential.md"
value: 5
time-criticality: 3
risk-reduction: 8
size: 5
---

# Automatic blocks of the pipeline have no written break-glass (decision of pull request 94)

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

The decision of pull request 94 says every automatic block has a break-glass for the owners. In this folder the blocks are: the gate that refuses an automatic apply on a destroy, a replace, an import or a one-way door (`doors.toml`) and treats anything not recognised as a door; the apply that runs only the saved plans of its own run; the leak check that fails the drift run when a value is in a public log; the rule of the main branch, which has no bypass actor at all (read through the API on 2026-12-09: the list is empty), so a broken `required` check or a failed merge queue stops every merge, including the fix; the Environments that only `main` enters; the protection that stops destruction of the state store and keys. The runbook says how to reject an apply but not how the owner overrides a block when the block itself is wrong or unavailable.

Acceptance:

1. A section "Break-glass" in the pipeline runbook with one entry per block: who may use it (the owner), the exact steps, what the act records (a work record with the reason, written in the same change or immediately after), and how the block is restored.
2. For the main branch: the way an owner merges when the required check cannot run, without leaving the rule open afterwards.
3. A test that every block named in `doors.toml` and in the list above has an entry (by a stable name), and that each entry names the record it writes.

Verified by: the test; the founder's confirmation in chat of the one-line summary of each entry, quoted in the Log.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, duplicate), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. Same runbook-per-block acceptance as 2026-12-09-an-automatic-block-has-no-break-glass, which covers the whole monorepo and stays.
