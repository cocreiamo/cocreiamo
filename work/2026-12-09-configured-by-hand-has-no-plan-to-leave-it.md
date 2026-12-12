---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links:
  - "work/2026-11-28-gap-008-healthchecks-read-key-cannot-read-a-check.md"
  - "work/2026-11-28-gap-007-github-hides-merge-settings-from-a-reader.md"
touches:
  - "infrastructure/configured-by-hand.yaml"
  - "infrastructure/tests/repository/**"
value: 2
time-criticality: 1
risk-reduction: 3
size: 8
---

# Things configured by hand have no plan to come under code, and the claim that none is undeclared is untested

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`infrastructure/configured-by-hand.yaml` lists about forty items (GitHub App settings, repository creation, the Healthchecks check, the Workspace directory, the mail account roles, private vulnerability reporting, ...), each with a reason but none with a way out. Some reasons have gone stale: the check that expects the drift heartbeat is by hand only because a read key cannot read it (GAP-008); the repository settings are by hand because of GAP-007. `test_R35_nothing_by_hand_undeclared` is pending, so nothing checks that a hand-made thing is declared.

Acceptance (items 1 to 3 are met: every entry of `infrastructure/configured-by-hand.yaml` carries `exit`, checked by `byHandFaults` with its companion, and `mise run inventory:show` prints them by exit; what is left is item 4):

4. `test_R35_nothing_by_hand_undeclared` (still listed in `infrastructure/tests/pending.toml`) is written: every resource of the inventory of production that the code does not hold is listed here (the inventory task exists).

Verified by: the tests with companions; the printed list.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-10T12:00Z by platform (sonnet): redone in the typed shape (the first version was written in Python, since replaced). Every entry of infrastructure/configured-by-hand.yaml carries provider, where_set, owner_role, api, status, next_check and exit, checked by `byHandFaults` (infrastructure/tools) with its companion; `mise run inventory:show` prints the entries by exit; the due scan (shared/tools/src/lib/due.ts, source configured-by-hand) opens a work item on each next_check; the founder confirmed the dates in chat on 2026-12-09 («si ok»). The entry of private vulnerability reporting was corrected: the setting is on and its record is done, so it stays by hand until the provider offers it. Item 4 (comparison with production) is still not done.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. Narrowed to item 4, the only one not met.
