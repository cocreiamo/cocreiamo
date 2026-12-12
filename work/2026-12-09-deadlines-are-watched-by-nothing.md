---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-03-monorepo-rebind-the-pipeline-and-the-deploys.md"]
touches: ["infrastructure/deadlines.yaml", ".github/workflows/due.yml"]
value: 13
time-criticality: 13
risk-reduction: 13
size: 3
---

# The dates of deadlines.yaml are watched by nothing: the daily scan is disabled

## Description

Severity: blocker. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Found by reading `.github/workflows/due.yml` and the runs of the repository on 2026-12-09. The workflow that turns the dates written in files into work records had only `workflow_dispatch` as trigger. The schedule is back since (`cron: 41 5 * * *` in `.github/workflows/due.yml`, read on 2026-12-12), which meets point 1 of the acceptance for the trigger. Until then nothing reminded anyone of `infrastructure/deadlines.yaml`: a domain registration of a client expires on 2026-12-26 (17 days from this audit), more renewals follow in January and February 2027, and the shared hosting of two sites ends on 2027-04-14. Requirement R36 (deadlines watched) is also on the list of verifications without a test (`infrastructure/tests/pending.toml`), so no check can fail either.

Acceptance (the schedule of point 1 is met; what is left is the proof, the failure report and the test):

1. A run of `due.yml` opens one pull request holding a work record for every date within its window, including the 2026-12-26 renewal, read from a real run.
2. A failed run of the scan is reported as the scheduling-checks rule says (see the record on scheduled runs that report nothing).
3. `test_R36_deadlines_watched` exists, leaves the list of pending tests, and fails when a date of `deadlines.yaml` that falls due would produce no record (a test over a fixture with a date in the past).

Verified by: a run of the workflow whose pull request is read; the test; the entry leaving `tests/pending.toml`.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. The daily schedule is back in due.yml; the record stays for the proof, the failure report and test_R36_deadlines_watched, still in infrastructure/tests/pending.toml.
