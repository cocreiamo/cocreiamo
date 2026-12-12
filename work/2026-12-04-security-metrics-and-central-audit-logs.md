---
type: work-item
state: dropped
closed: "2026-12-12"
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
touches: ["architecture/metrics/**"]
value: 3
time-criticality: 1
risk-reduction: 5
size: 8
---

# Security metrics and central audit logs

## Description

Weekly series of open vulnerabilities by severity, time to patch and libyear in the metrics series; the organization's audit log and the cloud audit log exported to one log store. Closes six DSOMM activities; builds on `metrics-series-holds-one-line-per-week-per-measure`.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
- 2026-12-04T11:00Z progress by copilot / subagent (opus): the series takes the security measures when the caller gives a file: `metrics_report.py --series FILE --security FILE.json` writes `open_vulnerabilities_critical|high|medium|low`, `median_days_to_patch` and `libyear` beside the others, a value not given empty and never zero, a value that is not a non-negative number refused (requirement `metricsSeriesHoldsOneLinePerWeekPerMeasure`).
- 2026-12-04T11:00Z remains, and why: (1) nothing yet makes the JSON file: the alerts of the platform need a token and the libyear a registry, so a step of `.github/workflows/metrics-series.yml` (disabled, and not mine to change) must write it from the alerts API and the lock files before the series call; (2) central audit logs, as code: the audit log of the cloud organization can go to a log bucket by a sink in `infrastructure/organization`, which costs storage and needs the founder to choose the bucket's place and retention, so it is not written; (3) the audit log of the hosting organization can be streamed only on a plan we do not hold, so it stays a decision for the founder: pay for it, or read the log by the API on a schedule and keep it in the repository's store.
- 2026-12-04T13:00Z progress by copilot / subagent (sonnet): the founder chose reading the edge account log by the API and keeping the cloud log 400 days in Europe (decision `2026-12-04-patch-times-coverage-floors-and-central-audit-logs`). Done: the sink and its log bucket in `infrastructure/bootstrap/audit-log.tf` with its tftest, and the daily workflow `audit-log.yml` with its task. Remains: the permission and the private store, in the work item `2026-12-04-give-the-read-only-edge-token-the-audit-log-permission`; the step that writes the security measures file for the series (the workflow is not enabled by this change); the audit log of the hosting organization, which no decision covers. The patch times are decided: critical 2 days, high 7, medium 30, low at the next update.
- 2026-12-04T14:00Z progress by copilot / subagent (sonnet): the private store is decided and written (the archive bucket, 400 days, Europe). The audit log of the hosting organization cannot be read by its API on the team plan: the work item `2026-12-04-read-the-github-organization-audit-log-by-the-api` asks the founder to choose the plan or to read it by hand. Still open here: the step that writes the security measures file for the series.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, duplicate of `collect-logs-and-metrics-of-the-workers`, which stays open), founder's approval of 2026-12-12 («si per tutto come consigli»).
