---
id: "2026-11-28-drift-the-resources-differ-from-the-code"
scope: infrastructure
title: "Drift: the resources differ from the code"
type: incident
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-28"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#45
labels: []
---

# Drift: the resources differ from the code

## Issue body (2026-11-28, agent)

### Plan

**dns**: no change

**edge**: no change

**email**: no change

**monitoring**: 1 to create, 1 to update

- `healthchecksio_check.drift`: create
- `output.drift_ping_url`: update

**organization**: no change

**source-control**: no change

**tenants/nimble-harbor**: no change

**tenants/silver-falcon**: no change

Addresses and actions only. The detail is in the encrypted artifact of the run: `mise run plan:show -- <run id>`.

Run: github.com/cocreiamo/infrastructure/actions/runs/46164336285 (repository deleted; its history is in the private archive)

Closed on 2026-11-28 (done).
