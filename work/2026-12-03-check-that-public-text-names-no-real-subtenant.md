---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [publicTextNamesNoRealSubtenant]
outcome: change
links: []
touches: []
value: 8
time-criticality: 3
risk-reduction: 13
size: 5
---

# Check that public text names no real subtenant

## Description

No check reads the text of this repository for the real name of a subtenant; `cocreiamo/infrastructure` has one for its own text. The list of real names cannot be public: design a check that compares hashes or runs where the encrypted list can be read, then write its test and companion.

Acceptance: a pull request that adds a real name to a public text fails the check; the pending entry is removed.

Requirement: `requirements/public-text-names-no-real-subtenant.sysml`, followed today, written by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the reorganization removes the clients from the public monorepo (they live in the private one), so the check has nothing to guard), founder's approval of 2026-12-12 («si per tutto come consigli»).
