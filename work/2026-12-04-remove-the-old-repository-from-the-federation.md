---
type: work-item
state: done
closed: "2026-12-12"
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
value: 5
time-criticality: 5
risk-reduction: 13
size: 1
---

# Remove the old repository from the federation

## Description

After the first apply run from the monorepo succeeds, drop the id of the old infrastructure repository (1474580731) from the attribute condition of the identity federation, leaving only the monorepo's (1482754803), and delete the old repository. Blocked on the pipeline rebind (pull request 5 and the bootstrap by hand).

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
- 2026-12-05 parent-session (opus) via subagent: the old repository is deleted; its id is removed from `github_repository_ids` in `infrastructure/bootstrap/variables.tf` with a test (`federation_trusts_only_the_monorepo`). It takes effect at the founder's next apply of the bootstrap.
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (info): Code met: the old repository is gone from the organization (read on 2026-12-09) and its identifier is removed from the trust in `bootstrap/variables.tf` with a test. What remains is the founder's apply of the bootstrap and a read-back of the trust condition. Proposal: close this record when the founder confirms that apply (one line in chat); until then it stays open.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (done, the code that removed it from the federation is merged), founder's approval of 2026-12-12 («si per tutto come consigli»).
