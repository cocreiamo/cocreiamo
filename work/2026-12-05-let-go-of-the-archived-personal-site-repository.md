---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-05"
priority: low
scope: infrastructure
satisfies: none
satisfies-reason: "a clean-up after an archival: the code still describes a repository that is now read-only"
outcome: change
links:
  [
    "architecture/decisions/2026-12-05-the-pipeline-manages-its-own-edge-tokens.md",
  ]
touches:
  [
    "infrastructure/source-control/rules.tf",
    "infrastructure/source-control/tests/**",
    "infrastructure/repositories.json",
    "infrastructure/bootstrap/merge-settings.tf",
  ]
---

# Let go of the archived personal-site repository

## Description

The personal site's old repository was archived on 2026-12-05, after the site published from the private monorepo (the founder's «fai tu»). The code still describes it: its main rule and the founder team's access in `source-control`, and its merge settings in `repositories.json` for the bootstrap. While nothing about them changes, the plans read them and change nothing; any write to an archived repository is refused. Removing them from the code would plan to destroy them, and a `removed` block cannot name a single instance (OpenTofu refuses "Resource instance address with keys"). Let go of them by removing the three instances from the states without touching the platform, through the pipeline's or the bootstrap's own way of changing state, then remove them from the code and the tests (`iambilotta-www-main` in the source-control test lists).

## Log

- 2026-12-05T01:30Z opened by copilot / parent-session (opus): archived both old repositories (`iambilotta-www`, `rogita`) after checking their trees equal their copies in the private monorepo except the pointer of `shared`; `rogita` is not described by the code.
