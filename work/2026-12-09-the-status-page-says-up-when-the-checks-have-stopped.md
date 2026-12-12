---
type: work-item
state: done
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: services/status
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-04-wire-cost-and-status-alerts-to-the-backlog.md"]
touches:
  - "services/status/src/history.js"
  - "services/status/src/page.js"
  - "services/status/model/requirements/**"
value: 8
time-criticality: 3
risk-reduction: 8
size: 3
---

# The status page says a site is up when nothing has checked it for hours

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

In `services/status/src/history.js` the overall state is computed from the last recorded change, and `checkedAt` (the time of the last run) is only printed ("Last checked: ..."). If the cron of the Worker stops, the queue is paused or the consumer fails, the page keeps showing "up" with an old time and nothing marks it stale; `status.json` likewise. The monitor is the only thing that watches the sites and nothing watches the monitor except a visitor who reads the time. Not covered by any requirement of `model/requirements/` (the existing ones cover what is stored and shown, not staleness).

Acceptance:

1. A requirement: when the last run is older than three intervals (fifteen minutes), the state of every site is shown as "not checked" (page and `status.json`), with the time of the last run.
2. The tests: a fixture whose last run is old shows "not checked" and a fixture with a fresh run shows the stored state; the boundary is tested.
3. The record on alerts to the maintainer (wire-cost-and-status-alerts) uses the same staleness as its trigger.

Verified by: the requirement's test and its companion.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-09T13:30Z the page and the data say "stale" over fifteen minutes (requirement thePageSaysWhenTheChecksHaveStopped, tests and companion); the schedule tells a heartbeat declared in infrastructure/monitoring (applied by hand: the secret HEARTBEAT_URL and the check are hand steps, listed in the pull request); open until they are done
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. services/status/src/history.ts STALE_AFTER_SECONDS=900 shows not-checked; services/status/model/requirements/the-page-says-when-the-checks-have-stopped.sysml; HEARTBEAT_URL in wrangler.jsonc (hand steps of the secret remain)
