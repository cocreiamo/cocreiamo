---
type: work-item
state: done
closed: "2026-12-12"
owner: platform
assignee:
author: platform / audit-parallelism (sonnet) from cocreiamo
created: "2026-12-04"
priority: normal
scope: .
satisfies: none
satisfies-reason: "from the parallelism audit of 2026-12-04; the requirements it serves are proposed in the audit and not yet in the model"
outcome: change
links: ["architecture/strategy/parallelism-audit.md"]
touches:
  [
    ".bazelrc",
    "shared/bazel/**",
    "shared/mise-tasks/requirements/sysml_reader.py",
  ]
value: 5
time-criticality: 5
risk-reduction: 5
size: 5
---

# Start Bazel from one environment and release idle servers

## Description

Finding 6 of the audit. The client environment of Bazel differs between a plain shell, mise and CI (JAVA_HOME is the first difference seen), the server pid changed on every call across them, five servers were resident on a 14 GB machine, and eight test files call bazelisk from inside pytest. Reproduce exit 36 first, then pin the environment, set max_idle_secs and build once per session. Done when two calls from different shells reach the same server.

## Log

- 2026-12-04T15:00Z opened by platform / audit-parallelism (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. .bazelrc has startup --max_idle_secs=600, mise.toml pins JAVA_HOME, test shared/tools/tests/tree/ci-parallelism.test.ts (environmentFaults) enforces it
