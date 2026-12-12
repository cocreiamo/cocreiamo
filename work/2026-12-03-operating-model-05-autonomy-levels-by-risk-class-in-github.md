---
id: "2026-12-03-operating-model-05-autonomy-levels-by-risk-class-in-github"
scope: architecture
title: "Which pull requests may enter alone, by risk class, now that auto-merge is the default"
type: work-item
state: future
owner: platform
author: coordinator
priority: high
created: "2026-12-03"
satisfies: [autonomyByRiskClass]
links:
  - "strategy/operating-model.md"
value: 5
time-criticality: 2
risk-reduction: 8
size: 5
---

# Which pull requests may enter alone, by risk class, now that auto-merge is the default

## Description

Gap 5 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)).

Auto-merge is now the default on every repository. What is left to decide is which pull requests may enter alone, by risk class, and which wait for a person: a standard in `shared/` that names the classes, and a check that a pull request of a class that must wait is not merged alone.

Acceptance: the classes and what each may do alone are written in `shared/`; a check refuses an entry alone of a class that must wait, with a test seen failing, then passing.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform).
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: rewritten, kept open, founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). New vocabulary: auto-merge is the default; the wait for the public monorepo is over.
