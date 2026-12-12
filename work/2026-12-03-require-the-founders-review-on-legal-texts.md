---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / close-out (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [legalTextIsMergedOnlyAfterTheFounderReadsIt]
outcome: change
links: []
touches: []
value: 8
time-criticality: 3
risk-reduction: 13
size: 2
---

# Require the founder's review on legal texts

## Description

The founder reads a licence, a privacy notice, a trademark text or a security policy before it is merged by the rule of `skills/recording-decisions`, rule 8, which is read by the judge and enforced by nothing. List the paths of such texts (the licence files, `SECURITY.md`, the privacy and trademark texts) in the file of code owners with the founder as owner, and ask the platform for the ruleset that requires the owner's review on them, in the same work as the item that does it for the governance paths (`require-code-owner-review-on-the-governance-paths`); the platform setting needs the founder's approval.

Acceptance: a pull request that changes a legal text cannot merge without the founder's review, and the paths are listed in one file.

Requirement: `requirements/legal-text-is-merged-only-after-the-founder-reads-it.sysml`, written on 2026-12-03 from the decision it names; verified by the review of each pull request until this check exists.

## Log

- 2026-12-03T00:00Z opened by platform / close-out (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
