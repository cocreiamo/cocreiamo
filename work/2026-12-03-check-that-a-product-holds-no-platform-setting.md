---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [platformThingsAreRequestedFromThePlatform]
outcome: change
links: []
touches: []
value: 2
time-criticality: 1
risk-reduction: 3
size: 3
---

# Check that a product repository holds no platform setting

## Description

`agents/platform.md` and `agents/platform/product-contract.md` say what a product requests instead of doing. Find which of those things leave a trace in the files of a product repository (a ruleset file, a secret declaration, an application manifest) and add a check that a product repository holds none; what leaves no trace stays with the review.

Acceptance: the list of traces is written in the contract; the check exists with its companion, or the item is closed with the reason that none can be seen.

Requirement: `requirements/platform-things-are-requested-from-the-platform.sysml`, followed today, written by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
