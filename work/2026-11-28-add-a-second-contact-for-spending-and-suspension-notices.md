---
id: "2026-11-28-add-a-second-contact-for-spending-and-suspension-notices"
scope: infrastructure
title: "Add a second contact for spending and suspension notices"
type: work-item
state: dropped
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-28"
closed: "2026-12-12"
origin: GitHub issue cocreiamo/infrastructure#17
labels: []
satisfies: [spendingReported]
value: 5
time-criticality: 2
risk-reduction: 8
size: 1
---

# Add a second contact for spending and suspension notices

## Issue body (2026-11-28, founder)

Requirement R9 asks that the maintainer and a second contact are told when spending passes the threshold. The bootstrap notifies every contact of its encrypted inputs, and today that is the maintainer alone: there is no second person yet.

When there is one, add the address to `bootstrap/inputs.enc.yaml`, apply the bootstrap, and name the test run `test_R9_spending_reported` so that the verification leaves `tests/pending.toml`. The organization restricts the domains a contact may have.

- 2026-12-12T03:00Z platform / session (opus) from cocreiamo: closed (dropped), founder's decision of 2026-12-12: «secondo contatto niente per ora».
