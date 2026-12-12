---
id: "2026-12-09-the-core-budget-alert-is-never-seen-and-its-companion-asserts-nothing"
scope: .
title: "shared/AGENTS.md is over its 6000-byte budget, the alert is a warning nobody reads, and its companion cannot fail"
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

# shared/AGENTS.md is over its 6000-byte budget, the alert is a warning nobody reads, and its companion cannot fail

## Description

Found on 2026-12-09 at 6188 bytes; on 2026-12-12 `shared/AGENTS.md` is 8388 bytes (`maxAgentsBytes` = 6000, `shared/requirements/core-within-budget.sysml`). `core.md` is 1527 of 1536: 9 bytes of room. The requirement says the alert is a warning and never a failure (the founder's words), but the alert is a warning inside the test run, which nobody reads on a green run. The companion in `shared/tools/tests/tree/standards.test.ts` asserts only its own spy: it warns and then asserts that it warned, so it passes whatever the code does.

Severity: major (a signal that nobody sees, and a companion that cannot fail).

Acceptance:

1. `shared/AGENTS.md` is brought under 6000 bytes (8388 today): the paragraph that lists every technology skill by name (about 1200 bytes) goes to `skills/README` or the generated skill index, leaving a pointer.
2. The alert reaches a reader: the check prints it as a line of its summary, and the weekly workflow adds it to the monthly review record (still never a failure).
3. The companion runs the real function (`shared/tools/src/lib/standards.ts`) against an oversized temporary file (the paths are parameters) and asserts that the warning is raised, so it fails when the check stops warning.

Verified by: the Vitest of `standards.test.ts` red before, green after for point 1; the companion red against a stub that never warns.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. pytest and test_standards.py no longer exist; the file and its size are read again.
