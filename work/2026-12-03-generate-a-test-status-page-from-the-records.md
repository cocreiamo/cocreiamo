---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / test-health (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: none
satisfies-reason: "a generated view of existing records, which adds no obligation; its own check is the generated-file check"
outcome: change
links: []
touches: []
value: 2
time-criticality: 1
risk-reduction: 2
size: 5
---

# Generate a test-status page from the records

## Description

Show, on one page, the health of the tests of every repository, generated from the records and never written by hand: for each repository the entries of its register of flaky tests (`tests/flaky.toml`: the test, the evidence, the owner work item, the expiry and the days left), the entries that expire within seven days, and, when the sheriff runs (`work/2026-12-03-run-the-test-sheriff-on-failed-runs.md`), the count of failures per test and per class.

Proposal: a generator `mise run flaky:status` in this repository that reads the register and the work items of a repository and writes one Markdown table (no timestamps in the body, so the same input gives the same file); the page is published by the status monitor (`cocreiamo/status`), which already builds the pages of status, and is regenerated on a change of a register. A generated page is checked equal to the generator's output, as `work/INDEX.md` is.

Acceptance: the generator has a test over a register with an active, an expiring and an expired entry; the page of the organization lists the registers of every repository that has one; the generator output is checked in `mise run check`.

## Log

- 2026-12-03T00:00Z opened by platform / test-health (sonnet)
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178 (founder 2026-12-12)
