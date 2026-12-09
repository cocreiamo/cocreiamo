---
type: work-item
state: done
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
closed: "2026-12-09"
created: "2026-12-04"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "from the gap report against OpenSSF Scorecard, Best Practices, SLSA and OWASP DSOMM of 2026-12-04; the requirements it serves are named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["infrastructure/source-control/**"]
---

# Protect the main branch of the public monorepo

## Description

The main ruleset of cocreiamo is written in `infrastructure/source-control/rules.tf` but disabled while the repository is in `history_pending_repositories`; read on 2026-12-04, the repository has no ruleset and no branch protection on main. Remove it from that list and give its rule the required check `required`, the merge queue, no force push or deletion and signed commits; apply. Closes Scorecard Branch-Protection and the DSOMM activity of a pull request before merging; serves `required-checks-run-in-the-merge-queue-and-are-never-skipped` and `pushed-branch-is-never-rewritten`.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
- 2026-12-04T12:00Z copilot / branch-governance (sonnet) from cocreiamo: the code is changed (decision architecture/decisions/2026-12-04-branch-governance-and-the-doubtful-cases-of-the-night.md): `cocreiamo` leaves `history_pending_repositories`, its main rule requires the check `required`, the merge queue, squash only, signed commits, no force push or deletion; rulesets `green-refs` and `release-tags` added. Left: the pipeline applies after the merge, then read the rule back from the platform and close this record.
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (info): Already met (read through the API on 2026-12-09): the ruleset `main` is active and requires the check `required`, the merge queue, squash only, signed commits, no deletion and no force push; the rulesets `green-refs` and `release-tags` are active; the repository is out of `history_pending_repositories`. Proposal: close this record as done.
- 2026-12-09T12:00Z platform / stabilise-work-records (sonnet) from cocreiamo: verified read-only through the API: the ruleset `main` (id 28751009) is active with the rules deletion, required_signatures, pull_request (squash only, threads resolved), non_fast_forward, merge_queue (SQUASH, ALLGREEN) and required_status_checks with the check `required`; `green-refs` (28762906) and `release-tags` (28762904) are active; `rules.tf` no longer lists the repository in `history_pending_repositories`. Acceptance met; closed (done). Activation: the platform answers the read-back of the rules above on 2026-12-09.
