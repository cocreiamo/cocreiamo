---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-04-wire-cost-and-status-alerts-to-the-backlog.md"]
touches:
  - "infrastructure/tests/repository/**"
  - "infrastructure/requirements/**"
value: 3
time-criticality: 2
risk-reduction: 3
size: 5
---

# Spending (R9), updates (R30) and watched domains (R38) are claimed without a test

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`test_R9_spending_reported`, `test_R30_updates_proposed` and `test_R38_watched_domains_match_owned_domains` are on `infrastructure/tests/pending.toml`. R9 is also the subject of the open record on cost and status alerts, which has no mechanism yet; R30 is claimed while the Updates workflow failed on every scheduled run since 2026-12-04 (a fix is in open pull request 93); R38 says the domains watched by the platform's mail and DNS checks match the domains the code owns.

Acceptance:

1. R30: a test over the Updates workflow and its list of repositories, and a test over the shared preset that every ecosystem the repository uses has a manager.
2. R38: a test that the domains in `deadlines.yaml` and the zones in the DNS units are the same set (by codename and number, never by name).
3. R9: written together with the record on cost alerts; until a mechanism exists the entry stays pending with the reason in this record.
4. Companion tests with a mismatch.

Verified by: the tests; the entries leave `tests/pending.toml` (R9 only when its mechanism exists).

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the infrastructure and pipeline decisions behind it changed or its subject is gone), founder's approval of 2026-12-12 («si per tutto come consigli»).
