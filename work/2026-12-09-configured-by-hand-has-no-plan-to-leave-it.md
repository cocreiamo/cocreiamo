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
---

# Things configured by hand have no plan to come under code, and the claim that none is undeclared is untested

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`infrastructure/configured-by-hand.yaml` lists about forty items (GitHub App settings, repository creation, the Healthchecks check, the Workspace directory, the mail account roles, private vulnerability reporting, ...), each with a reason but none with a way out. Some reasons have gone stale: the check that expects the drift heartbeat is by hand only because a read key cannot read it (GAP-008); the repository settings are by hand because of GAP-007. `test_R35_nothing_by_hand_undeclared` is pending, so nothing checks that a hand-made thing is declared.

Acceptance:

1. Each entry gets a field `exit`: `none` (with the reason), `when: <named gap or provider feature>`, or a work record that does it.
2. A test fails when an entry has no `exit`, when it names a work record that does not exist, or when it names a gap that is closed.
3. A generated list of the entries by `exit` is printed by `mise run inventory:show`, so the founder sees how much stays by hand.
4. `test_R35` is written: every resource of the inventory of production that the code does not hold is listed here (the inventory task exists).

Verified by: the tests with companions; the printed list.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-09T14:00Z by platform (sonnet): items 1, 2 and 3 done. Every entry of infrastructure/configured-by-hand.yaml now carries provider, where_set, owner_role, api, status, next_check and exit; the test fails on a missing field, a missing or closed work record; `mise run inventory:show` prints the entries by exit. Item 4 (test_R35, comparing the inventory of production with the register) is not done, so the record stays open. next_check dates are a first proposal (a quarter ahead, two weeks for pending and leaving entries) for the founder to confirm.
- 2026-12-09T16:00Z by platform (sonnet): the founder confirmed the next_check dates in the chat, 2026-12-09: «si ok» (2027-03-09 for current entries, 2026-12-23 for pending or leaving ones). The due scan now reads the inventory (due.toml, source configured-by-hand): an entry whose next_check is today or past becomes a work item "check <entry>: still by hand? exit still valid?" in the daily pull request of due.yml; requirement aHandMadeConfigurationIsRecheckedByItsNextCheckDate, with tests and companions. Item 4 (test_R35) is still not done.
