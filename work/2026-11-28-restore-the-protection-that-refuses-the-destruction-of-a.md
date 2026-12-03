---
id: "2026-11-28-restore-the-protection-that-refuses-the-destruction-of-a"
scope: infrastructure
title: "Restore the protection that refuses the destruction of a zone"
type: work-item
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-28"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#59
labels: []
satisfies: none
satisfies-reason: "A protection of one zone declared in code; no requirement names it yet."
---

# Restore the protection that refuses the destruction of a zone

## Issue body (2026-11-28, founder)

The protection is lifted for one change, to remove a zone whose domain is left to expire: the tool refuses to destroy a protected instance and cannot exempt one instance of a set (tried on 2026-11-29). To restore in `dns/zones.tf` as soon as that change is applied.

Closed on 2026-11-28 (done).
