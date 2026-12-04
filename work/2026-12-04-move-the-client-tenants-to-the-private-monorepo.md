---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: medium
scope: infrastructure
satisfies: none
satisfies-reason: "a step of the platform; the decision it carries out is linked"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-client-tenants-live-in-the-private-monorepo-by-client.md",
  ]
touches:
  [
    "infrastructure/tenants/**",
    "infrastructure/tenants.enc.yaml",
    "infrastructure/bootstrap/**",
  ]
---

# Move the client tenants to the private monorepo

## Description

As the decision linked above says: the units of each client tenant move to `freelance/<client>/infrastructure/` of the private monorepo and use the public modules of `infrastructure/modules` pinned by commit; a pipeline of the private repository plans and applies them; one identity of that pipeline, limited to the cloud folder of the clients, serves every client; each tenant keeps a state prefix of its own; the bootstrap adds the identity and the federation entry for the private repository; the encrypted map of tenants and the codenames of clients leave the public repository; a `catalog-info.yaml` per client describes it as a system. After the open fronts of the move to the monorepo are closed. Done when a plan of every client tenant runs from the private repository with no difference and the public repository names no client.

## Log

- 2026-12-04T05:00Z opened by copilot / parent-session (opus)
