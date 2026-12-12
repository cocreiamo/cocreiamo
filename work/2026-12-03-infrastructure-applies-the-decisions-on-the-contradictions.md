---
id: "2026-12-03-infrastructure-applies-the-decisions-on-the-contradictions"
scope: architecture
title: "infrastructure applies the decisions on the contradictions"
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
  - "decisions/2026-12-03-identity-secrets-and-certificates.md"
  - "decisions/2026-12-03-the-freelance-projects-are-clients-and-the-brands-live-in-anima.md"
value: 3
time-criticality: 2
risk-reduction: 3
size: 5
---

# infrastructure applies the decisions on the contradictions

## Description

In `cocreiamo/infrastructure`:

- ADR 0005: write the emergency credentials that stay offline as an exception (C11);
- the principle "no machine to keep running" becomes "no machine except those declared in architecture" (C01);
- principle 7 "no extra party" points to the list of allowed providers of architecture (C25);
- the declarations of the cluster live in infrastructure when Cozystack comes; no new repository (C29);
- the GCP projects of `infrastructure/tenants/` are subtenants of the tenant `freelance`: move them to a folder of that name as normal infrastructure work, with a plan and an apply that the founder approves, later and not now (decisions on tenancy);
- the deploy step after publish (pull by digest, Podman auto-update) when the lean server exists (C07).

Done when each is merged, or recorded as waiting for the server.

## Log

- 2026-12-03, author / architecture-contradictions (sonnet) from architecture: created from the resolution of the contradictions (strategy/gap-analysis.md).
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the infrastructure and pipeline decisions behind it changed or its subject is gone), founder's approval of 2026-12-12 («si per tutto come consigli»).
