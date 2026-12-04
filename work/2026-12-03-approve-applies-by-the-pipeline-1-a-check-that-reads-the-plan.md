---
id: "2026-12-03-approve-applies-by-the-pipeline-1-a-check-that-reads-the-plan"
scope: infrastructure
title: "Automatic approval of applies, 1 of 3: a check that reads the plan, counts destroys and recognises doors"
type: change-request
state: done
owner: platform
author: platform / macro-platform-alignment (sonnet)
created: "2026-12-03"
closed: "2026-12-03"
origin: founder decision 60 of 2026-12-03, relayed by the coordinator
labels: []
---

# Automatic approval of applies, 1 of 3: a check that reads the plan

Founder decision 60: the pipeline approves an apply by itself when the plan has no destroy and no one-way door and the reviewer's verdict is positive; destroys and doors go to the founder.

This item: a check that reads the saved plan of every unit, counts the destroys (a replace counts as one), and recognises the resources that are doors: GitHub Apps and their installations, organization settings and permissions, secrets and their handovers. It fails closed: a plan it cannot read, a resource type it does not know, or a count it cannot make is a door. Its list of doors is code with a test.

Until the three items (this one, the reviewer verdict required before an apply, versioned and recoverable state) are merged, the founder approves every apply.

## Log

- 2026-12-03, platform / macro-platform-alignment (sonnet): created; not built in the macro pull request.
- 2026-12-03, platform / phase-3-work-records (opus): built, not applied: the check is `mise run pipeline:classify` with `doors.toml` (ADR-0021, proposed). It does nothing until the founder applies the bootstrap and turns on `[approval] enabled` in `doors.toml`; the steps are in the record `2026-12-03-activate-the-approval-of-applies-by-the-pipeline`.
