---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: services/status
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: []
touches:
  - "services/status/src/monitor.js"
  - "services/status/wrangler.jsonc"
  - "infrastructure/status/status.tf"
value: 3
time-criticality: 1
risk-reduction: 5
size: 2
---

# The status consumer swallows database faults silently and drops the message after three retries

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

In `services/status/src/monitor.ts` the consumer catches any error while recording a batch of checks and calls `message.retry()`; the queue is configured with three retries and no dead-letter queue (`wrangler.jsonc`), and nothing is logged. A database outage of a quarter of an hour loses the checks of that period for every site without a line anywhere, and the pages show a gap as "no data". The test `services/status/tests/status-faults.test.ts` covers the retry but not what happens after the last one.

Acceptance:

1. A dead-letter queue is declared in `infrastructure/status/` and bound in the consumer configuration; messages that exhaust their retries land there.
2. The consumer writes one structured line (class of the fault, number of checks, no address) for each retry and each hand-off to the dead-letter queue.
3. A test feeds the consumer a database that fails every time and shows the message is retried, then goes to the dead letter with the line written.

Verified by: the test; the unit's `tftest` asserting the queue.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. monitor.js is now monitor.ts; wrangler.jsonc still has max_retries 3 and no dead-letter queue.
