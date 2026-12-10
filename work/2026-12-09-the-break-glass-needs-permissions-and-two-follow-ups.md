---
type: work-item
state: open
owner: founder
assignee:
author: platform / break-glass (opus) from cocreiamo
created: "2026-12-09"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "it lists what a person must give or run before the break-glass of the owners works in full; the requirements are in infrastructure/requirements/"
outcome: change
links:
  [
    "work/2026-12-09-every-automatic-block-of-the-infrastructure-needs-a-break-glass.md",
    "work/2026-11-29-gap-009-github-hides-ruleset-bypass-from-a-reader.md",
  ]
touches:
  - "infrastructure/source-control/rules.tf"
  - "infrastructure/bootstrap/break-glass.tf"
  - ".github/workflows/break-glass-audit.yml"
  - "architecture/runbooks/break-glass.md"
---

# The break-glass of the owners needs permissions, a hand apply and two follow-ups

## Description

The pull request that built the break-glass from the platforms' own tools (decisions `2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools` and `2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners`) cannot finish by itself. Each item needs a person, and none is created by the pull request.

1. Apply the bootstrap by hand (`mise run bootstrap -- plan`, read it, then `apply`): it adds the Privileged Access Manager entitlement, the sink that copies the entries of the access manager to the audit bucket, the two grants that read them, and the switching on of the interface `privilegedaccessmanager.googleapis.com`. The sign-in that applies needs `roles/privilegedaccessmanager.admin` and `roles/iam.securityAdmin` on the organization (the documentation of Google asks for both to create an entitlement); the owner holds neither today. Unverified: whether the service agent of the access manager needs a role of its own on the organization before the first grant works; the plan or the first grant says.
2. The rule of the main branches gets the bypass when the pipeline applies the unit `source-control` after the merge. The founder approves that apply after reading its summary (it changes two rulesets, destroys nothing).
3. Follow-up of GAP-009: after that apply, the identity that plans reads the bypass list as empty, so each plan of `source-control` shows a difference until the list is ignored in the plan. The change is one `lifecycle { ignore_changes = [bypass_actors] }` on `github_repository_ruleset.this` in a second pull request, merged right after the apply (not before: while it is there, an update never sets the list). Until then the daily drift check may open one record.
4. For the daily check (`.github/workflows/break-glass-audit.yml`), set the repository variable `BREAK_GLASS_AUDIT` to `true` once these permissions exist. The check reads: the rule suites of the two repositories (documented without a fine-grained permission; the App that plans holds `administration: read`), the audit log of the organization (the documentation says an owner and the scope `read:audit_log` for a token; it names no permission for an App, so whether `organization_administration: read` of the App that plans suffices is unverified and the first run shows it; if it does not, a token or an App with that read is needed and is not created here), and the log bucket (the grant of the bootstrap above). The identity that reads is the one of the daily read of the edge platform's audit log; it needs nothing else.
5. Unverified until the first drill: that the audit log of the organization names the actor of the pipeline as `cocreiamo-infrastructure[bot]` (`audit-check-break-glass.ts` skips changes of rulesets by that actor); the merge queue and the bypass; the `gcloud pam` flags of the runbook.
6. Not covered here: the other automatic blocks of `2026-12-09-every-automatic-block-of-the-infrastructure-needs-a-break-glass` (the gate of the apply, the leak check, the Environments, the protection of the state store). That record stays open.

## Log

- 2026-12-09, platform / break-glass (opus): opened with the pull request that adds the break-glass.
