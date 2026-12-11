---
id: "2026-12-09-the-core-budget-alert-is-never-seen-and-its-companion-asserts-nothing"
scope: .
title: "shared/AGENTS.md is 188 bytes over its 6000-byte budget, the alert is a pytest warning, and its companion cannot fail"
type: work-item
state: open
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: []
touches:
  - "shared/AGENTS.md"
  - "shared/tests/test_standards.py"
  - "shared/requirements/core-within-budget.sysml"
value: 3
time-criticality: 3
risk-reduction: 3
size: 2
---

# shared/AGENTS.md is 188 bytes over its 6000-byte budget, the alert is a pytest warning, and its companion cannot fail

## Description

Found. `shared/AGENTS.md` is 6188 bytes (`maxAgentsBytes` = 6000, requirement R15). `core.md` is 1527 of 1536: 9 bytes of room. The requirement says the alert is a warning and never a failure (the founder's words), but the alert is `warnings.warn` inside pytest, which nobody reads on a green run. The companion `test_R15_core_within_budget_detects_violation` ends with `with pytest.warns(UserWarning): warnings.warn(...)`: it warns and then asserts that it warned, so it passes whatever the code does; only its first two lines test `core_size_alerts`.

Severity: major (a signal that nobody sees, and a companion that cannot fail).

Acceptance:

1. `shared/AGENTS.md` is brought under 6000 bytes: the paragraph that lists every technology skill by name (about 1200 bytes) goes to `skills/README` or the generated skill index, leaving a pointer.
2. The alert reaches a reader: `mise run check` prints it as a line of its summary, and the weekly workflow adds it to the monthly review record (still never a failure).
3. The companion runs the real test function against an oversized temporary file (the paths are parameters) and asserts that the warning is raised, so it fails when the check stops warning.

Verified by: `mise run test -- tests/test_standards.py -k R15 -W error::UserWarning` red before, green after for point 1; the companion red against a stub that never warns.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
