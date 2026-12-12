---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: services
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-04-collect-logs-and-metrics-of-the-workers.md"]
touches:
  - "services/build-cache/src/**"
  - "services/sites/src/**"
  - "services/status/src/**"
  - "services/*/wrangler.jsonc"
value: 3
time-criticality: 1
risk-reduction: 5
size: 3
---

# The three Workers write no log line of their own: observability is on and has nothing to show

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

The configuration of each Worker turns `observability` on, but a search of `src/` of the three Workers finds no call that writes a log line. The platform records the request and its result, not why: the build cache's refusals name the failed condition in the response only, the sites Worker's bucket faults and the status Worker's database faults leave no trace, and a deploy gone wrong could not be told apart from an attack. (The record on collecting logs and metrics centrally is about where lines go; this one is about their being written at all. Requirements say tokens are never logged, so the lines name classes, not values.)

Acceptance:

1. One small shared helper per Worker (or a shared one) writes a structured line with the event class, the refusal condition or fault class and the status, never a token, address of a visitor or a header.
2. Every refusal path of the build cache and every fault path of the three Workers calls it.
3. A test per Worker captures the lines for a refusal and a fault and asserts the content, and a test that a line never contains the token the request carried (the existing "token never logged" requirement gets a test over the new lines).

Verified by: the tests; one real refusal read in the platform's log view and noted in the Log.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, duplicate), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). same ask as 2026-12-04-collect-logs-and-metrics-of-the-workers, which stays open
