---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: copilot / subagent (sonnet) from cocreiamo
created: "2026-12-04"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "the daily read of the audit log of the edge platform (requirement edgeAuditLogIsReadDailyThroughTheApi) needs a permission the platform does not hold yet; the requirement is met by the workflow and the task, which fail until this is done"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-patch-times-coverage-floors-and-central-audit-logs.md",
  ]
touches: ["infrastructure/secrets/token-permissions"]
value: 3
time-criticality: 3
risk-reduction: 5
size: 2
---

# Give the read-only edge token the audit log permission

## Description

The workflow `.github/workflows/audit-log.yml` reads the audit log of the edge platform account with the token that only reads (the one the plan identity decrypts from `secrets/plan.enc.yaml`). That token holds no permission to read audit logs, so the call is refused until it does. Two things are needed from the platform:

1. Done in this change: the list `infrastructure/secrets/token-permissions` holds a `plan` line for `Account Settings Read`, the permission the platform's documentation lists for reading the account audit log. The group "Access: Audit Logs Read" is for the logs of the access product and does not serve the endpoint. The founder approved the extra permission («si ok il pemresso in piu»). The platform already holds it on the read-only token; the pipeline's apply checks it.
2. Done in this change: the store that keeps the log beyond the 7 days of an encrypted workflow artifact is the storage bucket `audit_archive` in Europe, 400 days (the founder's «ok» of 2026-12-04). It takes effect when the platform applies the bootstrap, which is the platform's to run.

## Log

- 2026-12-04T12:00Z opened by copilot / subagent (sonnet): the task `audit:fetch-edge-log`, the reader `edge_log.py` and the workflow are written and tested with a stand-in for the platform; no real call has been made, so that the reader works against the real answer is unverified.
- 2026-12-04T14:00Z progress by copilot / subagent (sonnet): the task copies the encrypted log to the archive bucket; the bucket, its retention and the write-only binding for the dedicated identity are in `infrastructure/bootstrap/audit-log.tf` with tftest runs. Remains: the permission (item 1) and the apply of the bootstrap by the platform.
- 2026-12-04T18:00Z progress by copilot / subagent (sonnet): item 1 is done in code (`Account Settings Read` on the read-only token, recorded in `architecture/decisions/2026-12-04-the-read-only-edge-token-reads-the-audit-log.md`). Remains: the bootstrap apply by the founder, and the first real call of the reader.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, duplicate of `audit-log-has-never-succeeded`, which stays open), founder's approval of 2026-12-12 («si per tutto come consigli»).
