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
  - "infrastructure/modules/cell/**"
  - "infrastructure/bootstrap/**"
value: 8
time-criticality: 2
risk-reduction: 13
size: 8
---

# Least privilege (R21) and the client cell's lack of platform permission are claimed without a test

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`test_R21_pipeline_least_privilege` and `test_a_client_cell_holds_no_platform_permission` are on `infrastructure/tests/pending.toml`. The first is the claim that the identities of the pipeline hold only the roles they need; the second that a cell (a client's own resources) holds no role on the platform's projects, buckets or tokens.

Acceptance:

1. R21: the roles granted to each identity are read from the code and compared with a short list in the test (each role named with the reason); a role added outside the list fails the test.
2. Cells: for each cell the test reads the module's resources and fails when one grants a role, token permission or key access on anything outside the cell.
3. Each test has a companion with a deliberately wider grant that must fail.

Verified by: the tests; the entries leave `tests/pending.toml`.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
