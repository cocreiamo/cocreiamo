---
type: work-item
state: done
owner: platform
author: platform / implementer-work-hosts (sonnet) from .github
closed: "2026-12-09"
created: "2026-12-03"
priority: normal
satisfies: [pushedBranchIsNeverRewritten]
links: []
touches: []
---

# Protect the work branches

## Description

Claiming a work record is pushing its branch `work/<record file stem>`, which stays as visible proof of the claim (`skills/working-modes/SKILL.md`). A deleted or force-pushed `work/*` branch rewrites that proof. The setting is the platform's and needs the founder's approval before it is applied (`AGENTS.md`): a ruleset on every repository that has a `work/`, protecting the branches `work/*` from deletion and from force push.

Acceptance (rewritten 2026-12-09, founder: «si ok»): the ruleset exists as code in the platform repository; a force push to a `work/*` branch is refused; deletion after merge is allowed.

## Log

- 2026-12-03T00:00Z opened by platform / implementer-work-hosts (sonnet)
- 2026-12-03T00:00Z linked to the requirement `pushedBranchIsNeverRewritten` (`requirements/pushed-branch-is-never-rewritten.sysml`), whose acceptance this item gives; the claim command already never forces (`work-claim-is-atomic-and-never-forces`)
- 2026-12-09T12:00Z platform / stabilise-work-records (sonnet) from cocreiamo: verified through the API: the ruleset `work-branches` (id 28750998, active) covers `refs/heads/work/**` on the public monorepo and holds only the rule non_fast_forward, as `infrastructure/source-control/rules.tf` writes it (for `cocreiamo` and `cocreiamo-private`). Force push is refused; deletion is allowed on purpose in the code (the claim is deleted after its merge), which differs from this record's text and acceptance ("deletes or forces"). Not closed. Left: the founder decides either to accept deletion as allowed (then this record's acceptance is rewritten to force push only and it is closed) or to add the deletion rule, which would block the deletion of a merged claim. The private monorepo was not read here.
- 2026-12-09T13:00Z platform / stabilise-work-records (sonnet) from cocreiamo: the founder answered «si ok» (chat, 2026-12-09) to: `work/*` branches may be deleted after merge, force push stays refused. Acceptance rewritten to that; the ruleset `work-branches` (id 28750998, active, non_fast_forward) meets it. Closed (done).
