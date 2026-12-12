---
id: "2026-12-09-check-that-github-attestations-reach-slsa-level-3"
scope: .
title: "Check that GitHub artifact attestations reach SLSA level 3 for our releases"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: "copilot / foundations (sonnet)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "follows a decision of the founder of 2026-12-09; the requirements it adds are named when it is done"
outcome: change
links: ["architecture/decisions/2026-12-09-releases-aim-at-slsa-level-3.md"]
touches:
  - "releases/**"
---

# Check that GitHub artifact attestations reach SLSA level 3 for our releases

## Description

Decision [releases aim at SLSA level 3](../architecture/decisions/2026-12-09-releases-aim-at-slsa-level-3.md): before the claim, read GitHub's documentation on artifact attestations and the SLSA specification, and find out whether attestations made by a reusable workflow reach level 3 for the releases of this repository.

Acceptance:

1. The pages read are listed with their day, in the record or the skill that holds the claim.
2. The result says yes (and the workflow change that makes it so is a work record), or names the gap.
3. The claim of level 3 is written only after the result.

## Log

- 2026-12-09T16:00Z opened by copilot / foundations (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
