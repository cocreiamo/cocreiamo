---
type: work-item
state: open
owner: platform
assignee:
author: copilot / subagent (sonnet) from cocreiamo
created: "2026-12-04"
priority: medium
scope: infrastructure
satisfies: none
satisfies-reason: "the daily read of the audit log of the edge platform (requirement edgeAuditLogIsReadDailyThroughTheApi) needs a permission the platform does not hold yet; the requirement is met by the workflow and the task, which fail until this is done"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-patch-times-coverage-floors-and-central-audit-logs.md",
  ]
touches: ["infrastructure/secrets/token-permissions"]
---

# Give the read-only edge token the audit log permission

## Description

The workflow `.github/workflows/audit-log.yml` reads the audit log of the edge platform account with the token that only reads (the one the plan identity decrypts from `secrets/plan.enc.yaml`). That token holds no permission to read audit logs, so the call is refused until it does. Two things are needed from the platform:

1. A line in `secrets/token-permissions` for the read-only token with the platform's permission group that reads account audit logs. The name was not verified against the account's list (`GET /accounts/{id}/tokens/permission_groups?name=...`); it is probably "Access: Audit Logs Read", and the file's check rejects a name with a colon, so the line needs the form the file accepts or a change to that check, which is the platform's to decide.
2. A private store that keeps the log longer than the 7 days of an encrypted workflow artifact. The entries name people and addresses and the repository is public, so a store that is not the public repository and not a public artifact. The founder chose reading by the API and no paid streaming; the store itself is not chosen.

## Log

- 2026-12-04T12:00Z opened by copilot / subagent (sonnet): the task `audit:fetch-edge-log`, the reader `edge_log.py` and the workflow are written and tested with a stand-in for the platform; no real call has been made, so that the reader works against the real answer is unverified.
