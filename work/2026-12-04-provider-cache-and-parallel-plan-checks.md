---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / audit-parallelism (sonnet) from cocreiamo
created: "2026-12-04"
priority: low
scope: infrastructure
satisfies: none
satisfies-reason: "from the parallelism audit of 2026-12-04; the requirements it serves are proposed in the audit and not yet in the model"
outcome: change
links: ["architecture/strategy/parallelism-audit.md"]
touches:
  - "infrastructure/mise-tasks/pipeline/plan"
  - "shared/bazel/tofu_test.sh"
value: 3
time-criticality: 2
risk-reduction: 1
size: 2
---

# Share the provider downloads and plan the Apps and merge settings beside the units

## Description

Finding 9 of the audit. No provider cache is set for the twelve units of a plan or the eleven tofu tests, and the Apps and merge-settings checks run after the plan though they do not need it. Use the provider cache of Terragrunt and start the two checks before the run. Done when a plan downloads each provider once.

## Log

- 2026-12-04T15:00Z opened by platform / audit-parallelism (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the infrastructure and pipeline decisions behind it changed or its subject is gone), founder's approval of 2026-12-12 («si per tutto come consigli»).
