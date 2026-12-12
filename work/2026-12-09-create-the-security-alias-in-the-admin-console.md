---
id: "2026-12-09-create-the-security-alias-in-the-admin-console"
scope: .
title: "Create the security@ alias in the Google Workspace admin console"
type: work-item
state: done
closed: "2026-12-12"
owner: platform
assignee:
author: "copilot / foundations (sonnet)"
priority: high
created: "2026-12-09"
satisfies: none
satisfies-reason: "follows a decision of the founder of 2026-12-09; the requirements it adds are named when it is done"
outcome: change
links:
  [
    "architecture/decisions/2026-12-09-a-security-address-and-written-notification-procedures.md",
  ]
touches:
  - "infrastructure/configured-by-hand.yaml"
value: 5
time-criticality: 3
risk-reduction: 5
size: 2
---

# Create the security@ alias in the Google Workspace admin console

## Description

Decision [a security address](../architecture/decisions/2026-12-09-a-security-address-and-written-notification-procedures.md): the copilot creates the alias security@ on the founder's mailbox in the admin console, in the browser (Chrome), with the founder's signed-in session. Google Workspace is configured by hand, so the entry of `infrastructure/configured-by-hand.yaml` is updated when it is done. SECURITY.md already names the address.

Acceptance:

1. The alias exists and a test message sent from outside reaches the founder's mailbox.
2. The entry of `configured-by-hand.yaml` says it was created, with the date.
3. Nothing else of the directory is changed.

## Log

- 2026-12-09T16:00Z opened by copilot / foundations (sonnet)
- 2026-12-12T03:00Z platform / session (opus) from cocreiamo: closed (done), the founder confirms the alias exists (2026-12-12: «alias ti ho detto che c'è»).
