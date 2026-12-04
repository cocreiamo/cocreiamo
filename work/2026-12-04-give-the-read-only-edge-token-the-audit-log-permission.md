---
type: work-item
state: open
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
touches: ["infrastructure/bootstrap/cloudflare-tokens.tf"]
---

# Give the read-only edge token the audit log permission

## Description

The workflow `.github/workflows/audit-log.yml` reads the audit log of the edge platform account with the token that only reads (the one the plan identity decrypts from `secrets/plan.enc.yaml`). That token holds no permission to read audit logs, so the call is refused until it does. Two things are needed from the platform:

1. A name in the `plan` list of `local.pipeline_permissions` in `infrastructure/bootstrap/cloudflare-tokens.tf` (the resource `cloudflare_account_token.pipeline["plan"]`), the platform's permission group that reads account audit logs. The name was not verified against the account's list (`GET /accounts/{id}/tokens/permission_groups?name=...`); it is probably "Access: Audit Logs Read". The unit looks each name up through `cloudflare_account_api_token_permission_groups_list`, so the name must match a group of the account exactly. The founder applies the bootstrap unit locally.
2. Done in this change: the store that keeps the log beyond the 7 days of an encrypted workflow artifact is the storage bucket `audit_archive` in Europe, 400 days (the founder's «ok» of 2026-12-04). It takes effect when the platform applies the bootstrap, which is the platform's to run.

## Log

- 2026-12-04T12:00Z opened by copilot / subagent (sonnet): the task `audit:fetch-edge-log`, the reader `edge_log.py` and the workflow are written and tested with a stand-in for the platform; no real call has been made, so that the reader works against the real answer is unverified.
- 2026-12-04T14:00Z progress by copilot / subagent (sonnet): the task copies the encrypted log to the archive bucket; the bucket, its retention and the write-only binding for the dedicated identity are in `infrastructure/bootstrap/audit-log.tf` with tftest runs. Remains: the permission (item 1) and the apply of the bootstrap by the platform.
