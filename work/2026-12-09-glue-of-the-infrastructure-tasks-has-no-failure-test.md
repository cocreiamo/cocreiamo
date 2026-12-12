---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links:
  - "work/2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell.md"
touches: ["infrastructure/mise-tasks/**", "infrastructure/tests/repository/**"]
value: 5
time-criticality: 5
risk-reduction: 8
size: 5
---

# Shell glue of the infrastructure tasks that touch the platform is tested for success only

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Founder's rule of 2026-12-09: glue without a test of its failure case is a gap. The Python helpers (`edge_log.py`, `classify_tool.py`) and the heartbeat have tests, but the shell around the platform calls has none for what happens when they fail: in `mise-tasks/audit/fetch-edge-log` the sealing and the archive copy (the two steps that failed in production on four days), in `pipeline/handover` the writing of a secret to an Environment, in `pipeline/update-token-permissions` the token call, and in `pipeline/apply` the refusal of a stale plan. The tests read the text of the task or run only the passing path.

Acceptance:

1. A table in this record's Log of each task and each external call inside it, with the test that covers its failure (or "none").
2. For each "none": a test that runs the task with stand-ins for the platform commands (a stub on the path answering 403, 500, a timeout) and asserts a non-zero exit, a message naming the step, and that nothing is printed that came from a secret.
3. A shared stand-in helper in `tests/repository/standins.py` so the next task gets its failure test cheaply.

Verified by: the tests; the table fully filled.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. The shell and Python it names are gone: tasks are typed (infrastructure/tools/src/pipeline, audit/edge-log.ts) with injected stand-ins and failure tests (apply.test.ts, handover.test.ts, edge-log.test.ts); a gap, if any, is per task and no longer this record.
