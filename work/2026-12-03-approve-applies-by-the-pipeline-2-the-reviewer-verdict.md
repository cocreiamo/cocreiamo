---
id: "2026-12-03-approve-applies-by-the-pipeline-2-the-reviewer-verdict"
scope: infrastructure
title: "Automatic approval of applies, 2 of 3: the reviewer verdict required before an apply"
type: change-request
state: done
owner: platform
author: platform / macro-platform-alignment (sonnet)
created: "2026-12-03"
closed: "2026-12-03"
origin: founder decision 60 of 2026-12-03, relayed by the coordinator
labels: []
---

# Automatic approval of applies, 2 of 3: the reviewer verdict required before an apply

The apply waits for a positive verdict `judge/verdict`, written by the reviewer App on the head of the merged change, before it may be approved by the pipeline. No verdict, or a negative one, sends the apply to the founder. Open points: the reviewer App is installed on the product's repository alone, and the status has not been seen on a real pull request here (see `docs/handover.md` and the record `2026-11-30-require-the-verdict-of-the-judge-on-the-products-main`).

Until the three items are merged, the founder approves every apply.

## Log

- 2026-12-03, platform / macro-platform-alignment (sonnet): created; not built in the macro pull request.
- 2026-12-03, platform / phase-3-work-records (opus): built, not applied: the verdict is read by `mise run pipeline:gate` from the status `judge/verdict` of the reviewer App on the head of the merged pull request (ADR-0021, proposed). It does nothing until the founder applies the bootstrap and turns on `[approval] enabled` in `doors.toml`; the steps are in the record `2026-12-03-activate-the-approval-of-applies-by-the-pipeline`.
