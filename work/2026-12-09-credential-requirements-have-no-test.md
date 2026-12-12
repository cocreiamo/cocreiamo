---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: []
touches:
  - "infrastructure/tests/repository/**"
  - "infrastructure/requirements/**"
value: 8
time-criticality: 3
risk-reduction: 13
size: 8
---

# Four credential requirements are claimed without a test: R14, R15, R18, read and write separated

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`infrastructure/tests/pending.toml` lists `test_R14_no_key_material_outside_key_service`, `test_R15_no_stored_credential_for_federated_platform`, `test_R18_outside_change_gets_no_credential` and `test_read_and_write_credentials_separated`. They claim the properties that matter most for the pipeline and have no failing case: a long-lived key for a platform that federates, a credential reachable from a pull request of a fork, a write credential readable by the identity that plans.

Acceptance, one test each (the pending entry leaves the list when its test exists):

1. R14: no file other than the encrypted ones holds key material, and no workflow reads a key from a secret.
2. R15: no repository secret or Environment secret holds a credential for a platform the pipeline federates with (the list of federated platforms is read from the code).
3. R18: no workflow that a pull request of a fork can start reads an Environment or a secret.
4. Read and write separated: the plan identity has no permission on a write key and the files of `secrets/apply/` are not decryptable with the read key (read from the key bindings in `bootstrap/keys.tf`).
   Each test has a companion that feeds it a violation and expects the failure.

Verified by: the four tests and their companions; `tests/pending.toml` shorter by four.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
