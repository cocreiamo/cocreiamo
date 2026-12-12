---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [governancePathsChangeOnlyWithTheFoundersApproval]
outcome: change
links: []
touches: []
value: 5
time-criticality: 3
risk-reduction: 13
size: 2
---

# Require code-owner review on the governance paths

## Description

`.github/CODEOWNERS` names the founder team for the governance paths, but the ruleset of `main` does not require a code owner's review (`require_code_owner_review = false`, an accepted risk recorded in the platform's ADR 0006). Two parts: a check in this repository that the file of owners names `agents/`, `roles/`, `principles/`, `hooks/` and `mise-tasks/generate/`; and the ruleset change, which is a setting of the platform and needs the founder's approval (the self-modification gate, operating-model-07 in `cocreiamo/architecture`).

Acceptance: the check exists with its companion; the ruleset requires the code owner's review for those paths, applied with the founder's approval.

Requirement: `requirements/governance-paths-change-only-with-the-founders-approval.sysml`, followed today, written by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
