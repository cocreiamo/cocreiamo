---
id: "2026-12-03-approve-applies-by-the-pipeline-3-versioned-recoverable-state"
scope: infrastructure
title: "Automatic approval of applies, 3 of 3: versioned, recoverable state"
type: change-request
state: dropped
owner: platform
author: platform / macro-platform-alignment (sonnet)
created: "2026-12-03"
closed: "2026-12-12"
origin: founder decision 60 of 2026-12-03, relayed by the coordinator
labels: []
value: 5
time-criticality: 3
risk-reduction: 13
size: 5
---

# Automatic approval of applies, 3 of 3: versioned, recoverable state

An apply that nobody read must be undoable at the state level. What the backend already provides, read from `bootstrap/state.tf` and ADR 0004 on 2026-12-03 (not verified against the live bucket): object versioning is on, so every write keeps the version before it; a noncurrent version is deleted only when it is older than a year and followed by at least ten newer ones; the bucket cannot be destroyed (`prevent_destroy`); the state is encrypted by OpenTofu with a key that rotates yearly; the backend locks natively.

To do: verify the live bucket matches this (versioning on, lifecycle rule, no soft-delete gap), write the runbook that restores a state version and proves it on a throwaway unit, and decide whether a recovered state needs a retention longer than a year. This item does not change the bucket before the verification.

Until the three items are merged, the founder approves every apply.

## Log

- 2026-12-03, platform / macro-platform-alignment (sonnet): created; not built in the macro pull request.
- 2026-12-03, platform / phase-3-work-records (opus): not built: the live bucket was not read here (no sign-in), so nothing is claimed about it. The switch of ADR-0021 must stay off until this item is done.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, duplicate), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). same ask as 2026-12-09-state-restore-has-never-been-drilled, which stays open
