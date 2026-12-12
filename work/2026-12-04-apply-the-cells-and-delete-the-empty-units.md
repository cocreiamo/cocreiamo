---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: copilot / parent-session from cocreiamo
created: "2026-12-04"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "a step of the platform; the decision it carries out is linked"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request.md",
  ]
touches:
  [
    "infrastructure/cells/**",
    "infrastructure/dns/**",
    "infrastructure/edge/**",
    "infrastructure/tenants/**",
  ]
value: 13
time-criticality: 8
risk-reduction: 8
size: 13
---

# Apply the cells and delete the empty units

## Description

Run `mise run cells:generate-inputs`, commit the inputs, and have the founder approve the plan of each tenant, the company's own first (runbook `infrastructure/docs/runbooks/cells.md`). When every cell is applied and plans clean: delete the units `dns`, `edge` and `tenants/` and their state objects, and the per-tenant `removed` blocks of `sites`, `status` and `email`.

Open points the first real plans decide: the import identifiers of the GitHub and Cloudflare resources; the condition on an object name for a key of the clients' state; the check that a client cell holds no platform permission (requirement `a-client-cell-holds-no-platform-permission`).

## Log

- 2026-12-04T00:00Z created with the pull request of the cells
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, duplicate of `move-the-client-tenants-to-the-private-monorepo`, which stays open), founder's approval of 2026-12-12 («si per tutto come consigli»).
