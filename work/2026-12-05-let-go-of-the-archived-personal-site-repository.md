---
type: work-item
state: done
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

The personal site's old repository was archived on 2026-12-05, after the site published from the private monorepo (the founder's «fai tu»). The code still describes it: its main rule and the founder team's access in `source-control`, and its merge settings in `repositories.json` for the bootstrap. While nothing about them changes, the plans read them and change nothing; any write to an archived repository is refused. Removing them from the code would plan to destroy them, and a `removed` block cannot name a single instance (OpenTofu refuses "Resource instance address with keys"). Let go of them by removing the three instances from the states without touching the platform, through the pipeline's or the bootstrap's own way of changing state, then remove them from the code and the tests (`mellow-river-www-main` in the source-control test lists).

## Log

- 2026-12-05T01:30Z opened by copilot / parent-session (opus): archived both old repositories (`mellow-river-www`, `rogita`) after checking their trees equal their copies in the private monorepo except the pointer of `shared`; `rogita` is not described by the code.
- 2026-12-05T04:40Z plan by copilot / parent-session (opus), to be approved by the founder: two pull requests, each applied by the pipeline with the founder's approval of its plan. (1) Split the instances into resources of their own: the rule's entry moves from `local.rules` to a second map `local.archived_rules`, `github_repository_ruleset.this` and `github_team_repository.founder` gain twins `github_repository_ruleset.archived` and `github_team_repository.archived` over that map with the same body (one `dynamic` body shared through a local, not copied by hand), and two `moved` blocks carry the instances across; the plan must show two moves and no change. (2) Delete the twins and the map, and add `removed { from = github_repository_ruleset.archived; lifecycle { destroy = false } }` and the same for the team access; the plan must show two instances forgotten and nothing destroyed. The merge settings of the bootstrap follow the same two steps in `bootstrap/merge-settings.tf`, applied by the founder's own `mise run bootstrap -- apply`. Then the test lists lose `mellow-river-www-main` and this item closes.
- 2026-12-05T08:20Z progress by copilot / parent-session (opus): step 1 merged (#54) and applied with the founder's yes (run 47496373365, plan: source-control 2 to move, every other unit no change). Step 2 opened: removed blocks with destroy = false for both twins. The bootstrap merge settings of the archived repository stay in repositories.json until the founder's next bootstrap run takes the same two steps.
- 2026-12-05T15:10Z progress by copilot / parent-session (opus): step 2 merged (#56) and applied. Bootstrap step 1 written: `github_repository.archived` over the archived entries of repositories.json and a `moved` block; the founder's next `mise run bootstrap -- apply` must show one move and no change. Then bootstrap step 2 (the entry leaves repositories.json, the twin becomes a `removed` block with destroy = false) needs a second bootstrap apply by the founder. A session never runs the bootstrap.
- 2026-12-05T19:35Z progress by copilot / parent-session (opus): the first bootstrap plan showed the merge settings were never applied (no repository in the bootstrap state), so the move of #60 had nothing to move and would have created the repository. The entry simply leaves repositories.json and the twin goes, with no removed block. The same plan would have cleared the description of the monorepos, which the file does not declare: the attributes the file does not declare are now ignored. The founder authorized the session to run the bootstrap («bootstrap ti autorizzo di già», 2026-12-05) and asked to delete the archived repository rather than keep it («ELIMINA [mellow-river]-www e rogita»).
- 2026-12-05T22:40Z closed by copilot / parent-session (opus): the repository was deleted at the founder's word after a local copy; the session ran the bootstrap (plan 2 to import, 8 to add, 5 to change, 0 to destroy; applied, a second plan shows no changes). Nothing in the code describes it any more: its node and edges leave architecture.toml, its archival leaves configured-by-hand.yaml.

In the founder's quoted words, the name of the personal site is replaced by its codename in square brackets (decision of 2026-12-09: the personal site is a tenant like the others).
