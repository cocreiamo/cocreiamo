---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: []
touches:
  - "infrastructure/AGENTS.md"
  - "infrastructure/docs/runbooks/upkeep.md"
  - "infrastructure/docs/handover.md"
  - "infrastructure/docs/baseline.md"
value: 2
time-criticality: 1
risk-reduction: 2
size: 2
---

# Documents of the infrastructure folder contradict the code

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Read on 2026-12-09: (1) `docs/runbooks/upkeep.md` says "Nothing described here is built yet", while the drift check, its heartbeat and the updates workflow exist; (2) `docs/handover.md` is a handover "of the infrastructure repository" dated 2026-12-03, still names an issue number, "the product repository" and pull requests of repositories that no longer exist, and says it is replaced at the next handover; (3) `AGENTS.md` begins "This folder will hold the infrastructure"; (4) `docs/baseline.md` says the history of the repository is the backup of the secrets without saying that their keys are in one project (see the record on a lost project).

Acceptance: each statement corrected or removed in one pull request that changes only these files; the handover replaced by a short current one or deleted with the reason; a check (a small test in `tests/repository/`) that fails on the phrases "not built yet" and "will hold" in `infrastructure/docs/` and `infrastructure/AGENTS.md`.

Verified by: the pull request's checks and the new test.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
