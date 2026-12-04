---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "a step of the platform; the requirement it serves is named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["infrastructure/bootstrap/**"]
---

# Remove the old repository from the federation

## Description

After the first apply run from the monorepo succeeds, drop the id of the old infrastructure repository (1474580731) from the attribute condition of the identity federation, leaving only the monorepo's (1482754803), and delete the old repository. Blocked on the pipeline rebind (pull request 5 and the bootstrap by hand).

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
- 2026-12-05 parent-session (opus) via subagent: the old repository is deleted; its id is removed from `github_repository_ids` in `infrastructure/bootstrap/variables.tf` with a test (`federation_trusts_only_the_monorepo`). It takes effect at the founder's next apply of the bootstrap.
