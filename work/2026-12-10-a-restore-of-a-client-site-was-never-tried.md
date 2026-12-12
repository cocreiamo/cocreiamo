---
type: work-item
state: open
owner: platform
assignee:
author: copilot (sonnet) from cocreiamo
created: "2026-12-10"
priority: normal
scope: shared
satisfies: none
satisfies-reason: "the backups of the client sites are on and no restore was ever tried; it adds the tested restore the compliance part everyClientSiteHasAnEncryptedHashCheckedBackupWithin24HoursAndATested plans"
outcome: change
links:
  - "architecture/decisions/2026-12-10-client-sites-never-count-against-the-organization.md"
touches:
  - "shared/compliance/controls_own.cue"
value: 3
time-criticality: 2
risk-reduction: 3
size: 3
---

# A restore of a client site was never tried

## Description

The founder, 2026-12-10: «non ho provato ripristino siti clienti». The backups of the client sites are on at the host; no restore was ever exercised, so a restore that fails on the day would be found while a client site is down. The part stays unmet in the client sites' statement of applicability, never in the organization's.

Acceptance:

1. A restore drill brings one backup of a client site back into a scratch place that is not the live site, and checks that the site answers and its database and files match the backup.
2. The drill never writes the live site and never names a client in the public monorepo.
3. The drill leaves a dated record in the client project, referenced from the compliance model by digest.

Verified by: one drill run, its record, and the compliance part linked to it.

## Log

- 2026-12-10T15:00Z opened by copilot (sonnet) from cocreiamo
