---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / audit-parallelism (sonnet) from cocreiamo
created: "2026-12-04"
priority: high
scope: shared
satisfies: none
satisfies-reason: "from the parallelism audit of 2026-12-04; the requirements it serves are proposed in the audit and not yet in the model"
outcome: change
links: ["architecture/strategy/parallelism-audit.md"]
touches:
  [
    "shared/tests/test_hooks.py",
    "shared/tests/test_trace.py",
    "shared/hooks/**",
  ]
value: 5
time-criticality: 5
risk-reduction: 2
size: 3
---

# Make the slow tests of shared splittable, and find why one takes 140 s

## Description

Findings 2, 3 and 11 of the audit. Turn the cases of the three slow hook tests into parametrized rows so that pytest-xdist can spread them (the branch perf/shared-tests-in-parallel adds xdist; this adds the grain it needs, and a fixed worker count from mise.toml instead of -n auto). Profile `test_every_requirement_has_source_detects_violation` (140 s alone, four times its twin) and fix the cause. Let the adapter parse a command once for its four hooks. Done when the mise-only suite is no longer bounded by one test.

## Log

- 2026-12-04T15:00Z opened by platform / audit-parallelism (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. about pytest hook tests and pytest-xdist (shared/tests/test_hooks.py, test_trace.py); no .py left, ported to TypeScript (shared/tools/tests/hook-adapter.test.ts)
