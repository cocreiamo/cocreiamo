---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-11-27-decide-the-expiry-of-the-cloudflare-token.md"]
touches:
  - "infrastructure/tests/repository/**"
  - "infrastructure/deadlines.yaml"
  - "infrastructure/secrets/**"
value: 3
time-criticality: 3
risk-reduction: 5
size: 5
---

# Credential rotation (R37) and clear failure of an expired credential (R33) are claimed without a test

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`test_R37_credentials_rotate` and `test_R33_expired_credential_fails_clearly` are pending. `deadlines.yaml` holds a yearly rotation date for several credentials, but nothing proves that every stored credential has one or says why it has none (the folder `secrets/apply/` holds twenty files), and the message a pipeline shows when a token has expired has never been seen.

Acceptance:

1. R37: every file of `secrets/apply/` and `secrets/plan.enc.yaml` names a line of `deadlines.yaml` or a reason it never rotates (a small mapping file, tested).
2. R33: a run with an expired token (a fake provider answering 401) ends before planning with a message that names the credential and the runbook, not a provider's stack.
3. Companion tests for each (an unlisted credential; an expiry that prints a stack).

Verified by: the two tests and companions; the entries leave `tests/pending.toml`.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
