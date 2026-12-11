---
type: work-item
state: done
closed: "2026-12-04"
owner: founder
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "a step by hand of the move of the pipeline; the decision it serves is linked"
outcome: change
links:
  [
    "2026-12-04-the-copilot-is-preauthorised-to-finish-the-move-to-the-monorepo (in the private knowledge base)",
  ]
touches: ["infrastructure/configured-by-hand.yaml"]
---

# Let the AWS mail roles trust the monorepo

## Description

The plan of the pipeline from the monorepo stops at the second cloud platform: `Could not assume role with OIDC: Not authorized to perform sts:AssumeRoleWithWebIdentity` (the Plan run of pull request 5, 2026-12-04). The two roles of the mail account, `infrastructure-plan` and `infrastructure`, were configured by hand and their trust policies still accept only the old repository. No AWS credential is on the copilot's machine, so this is the founder's step.

In the AWS console, IAM, Roles, for each role, edit the trust policy: in the condition on `token.actions.githubusercontent.com:sub`, add the monorepo beside the old repository during the move, then drop the old one when the old repository is deleted:

- `infrastructure-plan`: `repo:cocreiamo/cocreiamo:environment:plan`
- `infrastructure`: `repo:cocreiamo/cocreiamo:environment:apply` and `repo:cocreiamo/cocreiamo:environment:apply-auto`

Keep the audience condition `sts.amazonaws.com` as it is. Then record the change in `infrastructure/configured-by-hand.yaml`. Done when the Plan workflow of the monorepo passes the step that assumes the role.

## Log

- 2026-12-04T05:30Z opened by copilot / parent-session (opus)
- 2026-12-04T09:20Z copilot / parent-session (opus): done in the console on the founder's «aws loggato fai quel che devi»: infrastructure-plan accepts repo:cocreiamo@220197847/cocreiamo@1482754803:environment:plan, infrastructure accepts the same repository for apply and apply-auto (the repository emits immutable subjects, by id); the old subjects stay until the old repository is deleted. Read back from the console. The rerun apply of main passed the step that assumes the role and stopped later, on the plan calling a removed script, fixed in this change.
