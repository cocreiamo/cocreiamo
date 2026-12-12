---
id: "2026-12-03-anima-applies-the-decisions-on-the-contradictions-after-the-freeze"
scope: architecture
title: "anima applies the decisions on the contradictions after the freeze"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-contradictions (sonnet)
priority: low
created: "2026-12-03"
satisfies: [contradictionsResolvedOneByOne]
links:
  - "strategy/gap-analysis.md"
  - "decisions/2026-12-03-anima-is-widened-to-the-engine-of-the-verticals.md"
  - "decisions/2026-12-03-observability-and-metering-are-capabilities-of-anima.md"
value: 5
time-criticality: 1
risk-reduction: 3
size: 8
---

# anima applies the decisions on the contradictions after the freeze

## Description

Anima is frozen: nothing is changed until the founder says so. Then, in `cocreiamo/anima`:

- widen the text of the product (C14, C27) and the name rule for the App;
- write the direction for end users (token to role for operators, a backend per transaction for end users) and the external identity provider through the port (C12, C15);
- certificates only by OpenBao inside the container, mutual TLS where traffic leaves it (C21);
- observability and metering as capabilities, with OpenMeter as adapter of the second (C18, C20);
- Podman and Bazel stay; the images keep the names made from the hash of their inputs (C09, C10);
- the licence text of `ee/` (the earlier decision on the PolyForm Free Trial License) and the wording of the open source claim (C23).

Done when the freeze has ended and each is merged.

## Log

- 2026-12-03, author / architecture-contradictions (sonnet) from architecture: created from the resolution of the contradictions (strategy/gap-analysis.md).
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. anima requirements withdrawn and anima restarts from scratch (decision 2026-12-11); every bullet widens the withdrawn product text
