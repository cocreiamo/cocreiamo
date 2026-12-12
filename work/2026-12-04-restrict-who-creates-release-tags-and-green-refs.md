---
type: work-item
state: dropped
closed: "2026-12-12"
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
value: 5
time-criticality: 3
risk-reduction: 8
size: 2
---

# Restrict who creates release tags and green refs

## Description

The founder asked that the tags `<component>-v*` and the green refs `green/*` of the public monorepo be created only by the pipeline. The rulesets `release-tags` and `green-refs` of `infrastructure/source-control/rules.tf` forbid deletion and force push for everyone. Restricting creation needs the App that promotes as the only bypass actor, and the platform shows who bypasses a ruleset only to an identity that can write it (GAP-009), so the code would differ at every plan. Do it as the rule `agent-tags` of the product was done: set by the pipeline, then listed in `infrastructure/configured-by-hand.yaml` (the entry exists and says it is not set yet). Read the rule back from the platform and update the entry.

## Log

- 2026-12-04T12:00Z opened by copilot / branch-governance (sonnet) from cocreiamo
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (info): Not met (read through the API on 2026-12-09): the rulesets `green-refs` and `release-tags` hold only the rules deletion and no force push and have no bypass actor, so creation is not restricted to the App that promotes; a ruleset with a creation rule and the App as the only bypass is a person's step. The main ruleset has no bypass actor either, which is part of `every-automatic-block-of-the-infrastructure-needs-a-break-glass`.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, duplicate of `releases-carry-provenance-an-sbom-and-a-signature`, which stays open), founder's approval of 2026-12-12 («si per tutto come consigli»).
