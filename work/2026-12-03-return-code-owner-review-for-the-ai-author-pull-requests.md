---
id: "2026-12-03-return-code-owner-review-for-the-ai-author-pull-requests"
scope: infrastructure
title: "Bring back the review of the code owners when the AI author App opens the pull requests"
type: change-request
state: dropped
owner: platform
author: platform / macro-wave-2026-12-03 (opus)
created: "2026-12-03"
closed: "2026-12-12"
origin: founder decision of 2026-12-03 (code-owner review off in architecture and .github)
labels: []
value: 3
time-criticality: 1
risk-reduction: 8
size: 1
---

# Bring back the review of the code owners when the AI author App opens the pull requests

The review of the code owners is not required on `architecture` and `.github` since the macro pull request: `code_owner_review_repositories` in `source-control/rules.tf` is empty, and the run `no_main_rule_requires_the_review_of_the_code_owners_yet` of `source-control/tests/source-control.tftest.hcl` asserts that no main rule requires it. The reason: CODEOWNERS names the team `founder` on every path, so a pull request the founder's own account opens waits for an approval nobody else can give (ADR-0006, one maintainer).

## When it comes back

When the pull requests of those two repositories are opened by the identity of the `cocreiamo-ai-author` App, so that the founder is a reviewer and not the author. Then:

1. Put `["architecture", ".github"]` back in `code_owner_review_repositories`.
2. Replace the run above with the assertion it replaced (the main rule of `architecture-main` and `dotgithub-main` requires the review of the code owners).
3. Apply with the founder's approval, as for any change of a rule.

## The identity of the verdict

The verdict of the independent reader is written by one identity only, the `cocreiamo-ai-reviewer` App: nobody else, the author App and the founder's account included, writes the check that carries the verdict. The author opens, the reviewer judges, and the founder owns the paths and approves as a code owner. That the check is written by the reviewer identity alone is part of what must hold before the review of the code owners returns, and is the same work as `2026-11-30-require-the-verdict-of-the-judge-on-the-products-main` (the verdict as a required check) and `2026-12-01-confine-the-apps-of-the-products-ai-agents-to-the-branches`. The reviewer App is installed on the product's repository alone today; the installation on `architecture` and `.github` is made by a person (`docs/learnings/2026-11-29-app-installation-reach-needs-a-person.md`).

## Log

- 2026-12-03, platform / macro-wave-2026-12-03 (opus): created with the macro pull request.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
