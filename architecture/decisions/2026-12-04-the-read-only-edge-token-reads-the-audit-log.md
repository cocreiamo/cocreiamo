---
id: "2026-12-04-the-read-only-edge-token-reads-the-audit-log"
date: "2026-12-04"
decided: "The token of the pipeline that only reads at the edge platform also holds the permission to read the account audit log, so that the daily read of that log works."
words: "«si ok il pemresso in piu»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "A separate token for the audit log: not chosen, the read-only token is already the one the daily read uses, and a second credential to hand over has no gain."
  - "The permission group of the access product (Access: Audit Logs Read): not chosen, it reads the logs of that product, and the platform's documentation lists Account Settings Read for the account audit log."
applied_in:
  - "infrastructure/secrets/token-permissions"
recorded_by: copilot
---

## Context

The daily read of the edge platform's audit log ([`work/2026-12-04-give-the-read-only-edge-token-the-audit-log-permission.md`](../../work/2026-12-04-give-the-read-only-edge-token-the-audit-log-permission.md)) is refused because the read-only token holds no permission for it. The founder approved the extra permission in the chat.

## Decision

The read-only token holds `Account Settings Read`, the permission the platform's documentation requires for reading the account audit log. It is a read permission of the account's settings, wider than the log alone; the platform has no narrower one for this endpoint.

## Consequences

It is given by the job that applies, from `secrets/token-permissions` (decision 2026-12-05-the-pipeline-manages-its-own-edge-tokens); the read-only token already held it on 2026-12-05.
