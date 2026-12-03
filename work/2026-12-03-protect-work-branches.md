---
type: work-item
state: open
owner: platform
author: platform / implementer-work-hosts (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [pushedBranchIsNeverRewritten]
links: []
touches: []
---

# Protect the work branches

## Description

Claiming a work record is pushing its branch `work/<record file stem>`, which stays as visible proof of the claim (`skills/working-modes/SKILL.md`). A deleted or force-pushed `work/*` branch rewrites that proof. The setting is the platform's and needs the founder's approval before it is applied (`AGENTS.md`): a ruleset on every repository that has a `work/`, protecting the branches `work/*` from deletion and from force push.

Acceptance: the ruleset exists as code in the platform repository; a push that deletes or forces a `work/*` branch is refused.

## Log

- 2026-12-03T00:00Z opened by platform / implementer-work-hosts (sonnet)
- 2026-12-03T00:00Z linked to the requirement `pushedBranchIsNeverRewritten` (`requirements/pushed-branch-is-never-rewritten.sysml`), whose acceptance this item gives; the claim command already never forces (`work-claim-is-atomic-and-never-forces`)
