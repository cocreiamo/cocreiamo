---
type: work-item
state: open
owner: platform
assignee:
author: copilot / branch-governance (sonnet) from cocreiamo
created: "2026-12-04"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "the part of the decision 2026-12-04-branch-governance-and-the-doubtful-cases-of-the-night that the code cannot declare; the rules that forbid deletion and force push are in rules.tf"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-branch-governance-and-the-doubtful-cases-of-the-night.md",
  ]
touches: ["infrastructure/configured-by-hand.yaml"]
---

# Restrict who creates release tags and green refs

## Description

The founder asked that the tags `<component path>/v*` and the green refs `green/*` of the public monorepo be created only by the pipeline. The rulesets `release-tags` and `green-refs` of `infrastructure/source-control/rules.tf` forbid deletion and force push for everyone. Restricting creation needs the App that promotes as the only bypass actor, and the platform shows who bypasses a ruleset only to an identity that can write it (GAP-009), so the code would differ at every plan. Do it as the rule `agent-tags` of the product was done: set by the pipeline, then listed in `infrastructure/configured-by-hand.yaml` (the entry exists and says it is not set yet). Read the rule back from the platform and update the entry.

## Log

- 2026-12-04T12:00Z opened by copilot / branch-governance (sonnet) from cocreiamo
