---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: services
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-04-wire-cost-and-status-alerts-to-the-backlog.md"]
touches:
  - "infrastructure/monitoring/**"
  - "services/*/wrangler.jsonc"
  - "shared/skills/using-cloudflare-workers/**"
value: 8
time-criticality: 5
risk-reduction: 8
size: 3
---

# Nothing watches how close the Workers and the buckets are to the limits of the plan

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

The skill `using-cloudflare-workers` says the free plan allows 100,000 requests a day for all Workers of the account, five cron triggers, ten milliseconds of CPU and fifty subrequests. The sites Worker answers every visit to the company site and to the sites of clients, the status Worker runs every five minutes for every watched site, and the build cache answers each job. When the daily limit is reached the platform refuses requests and every site is down at once; the status Worker would then report it from the same account. No unit, record or workflow reads the usage, and the plan the account is on is not written in the code (to be read: if it is a paid plan the limits differ and the record is adjusted).

Acceptance:

1. The founder's decision in chat, with one recommendation from this record: watch the usage and keep the free plan until a threshold, or move to the paid plan now.
2. If watching: a scheduled read-only call of the platform's analytics (with a token that only reads) records the requests of the day, the storage of each bucket and the operations of the queue and database, and opens a work record at seventy per cent of any limit.
3. The limits and the figures read are written in the skill with their date and source.
4. A test with a fixture over seventy per cent produces the record; a fixture under it does not.

Verified by: the test; one scheduled run with a heartbeat.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
