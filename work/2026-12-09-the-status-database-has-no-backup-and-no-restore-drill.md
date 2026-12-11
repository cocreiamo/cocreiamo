---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: services/status
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: []
touches:
  - "services/status/**"
  - "infrastructure/status/**"
  - "infrastructure/docs/baseline.md"
value: 5
time-criticality: 3
risk-reduction: 13
size: 5
---

# The history of the status pages lives in one database with no copy and no drill

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`infrastructure/docs/baseline.md` admits that no requirement states a backup of the database of the status pages and that what the platform keeps is unverified. The uptime shown on the pages (ninety days of daily percentages, the incidents) is computed from that database alone, and the migrations are applied by the deploy workflow with no copy taken first and no written way back (`wrangler d1 migrations apply status --remote`).

Acceptance:

1. A requirement says what is kept and for how long (for example: a daily export of the changes of state, kept thirty days, in a bucket of the backup unit), and what the platform's own point-in-time restore gives, read from the vendor's documentation and written in the skill.
2. The export runs on a schedule with a heartbeat and reports its failure (see the records on scheduled runs).
3. A drill restores the export into a scratch database and the page's computation over it equals the live page (once by hand, then monthly if cheap), recorded in the Log.
4. The deploy takes a bookmark or export before a migration and the runbook says how to return to it.

Verified by: the requirement's test; two green exports; the recorded drill.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-09T13:30Z backup recorded as D1 Time Travel (7 days on the free plan), runbook architecture/runbooks/restoring-the-status-database.md, monthly drill in infrastructure/deadlines.yaml, requirement theStatusHistoryIsRestorable; open until the first drill is recorded here and the founder decides whether 7 days suffices
- 2026-12-09T15:00Z the founder decided that 7 days suffice: «si 7 giorni»; open only until the first drill is recorded here
