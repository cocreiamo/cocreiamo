---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: []
touches:
  - "infrastructure/tests/repository/**"
  - "infrastructure/requirements/**"
value: 3
time-criticality: 2
risk-reduction: 5
size: 3
---

# Requirements R10, R22, R23, R24 and R27 (state in clear, adoption, plan detail) are claimed without a test

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

On `infrastructure/tests/pending.toml`: `test_R10_state_never_stored_in_clear`, `test_R22_adoption_leaves_no_difference`, `test_R23_adoption_declared_in_code`, `test_R24_adoption_destroys_nothing`, `test_R27_plan_detail_readable_by_maintainer`. The plan visibility and the "adoption destroys nothing" properties are what lets an agent propose an adoption safely.

Acceptance, one test each with a companion that must fail:

1. R10: every backend block uses the encrypted state configuration of `root.hcl`; no unit overrides it.
2. R22 and R24: every `import` block belongs to a unit whose test file runs a plan with no change and no destroy (read from the test files).
3. R23: no resource is created outside the code (adoption is declared with an import block, never by a script).
4. R27: `mise run plan:show` is the only reader of the encrypted artifact and works with the maintainer's own sign-in (a stand-in test of the command).

Verified by: the tests; the entries leave `tests/pending.toml`.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the infrastructure and pipeline decisions behind it changed or its subject is gone), founder's approval of 2026-12-12 («si per tutto come consigli»).
