---
type: work-item
state: done
closed: "2026-12-04"
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: low
scope: architecture
satisfies: none
satisfies-reason: "from the gap report against OpenSSF Scorecard, Best Practices, SLSA and OWASP DSOMM of 2026-12-04; the requirements it serves are named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: []
---

# Decide on a second reviewer whose approval counts

## Description

Scorecard Code-Review and the Best Practices two-person review need an approval by a second person; bot reviews do not count. A decision of the founder: accept the gap with a solo maintainer, or name a reviewer. Related: `only-the-reviewer-writes-the-verdict-and-the-findings-review`.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
- 2026-12-04T12:00Z done by copilot / branch-governance (sonnet) from cocreiamo: decided by the founder ("ok tutto", 2026-12-04): the gap is accepted while the organization has one maintainer. Scorecard Code-Review and the Best Practices two-person review count only the approval of a second human, and a bot's review does not count; the gap is recorded here and in architecture/decisions/2026-12-04-branch-governance-and-the-doubtful-cases-of-the-night.md. Undo: name a reviewer later, which reopens this record.
