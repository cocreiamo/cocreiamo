---
id: "2026-12-03-order-of-the-simplification-migration"
date: "2026-12-03"
decided: "Repositories are brought to the simplified model in this order: .github, then architecture, then infrastructure; then the sites family (sites, cocreiamo-www, mellow-river-www, status, build-cache, publish); anima last."
words: "(relayed by the coordinator, not verbatim) Point 8 of the founder's answer of 2026-12-03, the order of the repositories."
supersedes: none
applied_in:
  - "strategy/operating-model.md"
recorded_by: copilot
---

## Decision

1. `.github`
2. architecture
3. infrastructure
4. the sites family: sites, cocreiamo-www, mellow-river-www, status, build-cache, publish
5. anima, last.

## Consequences

Work items of a later repository wait for the earlier ones when they depend on the shared mechanism.

## Undo

Reorder by a new decision.
