---
id: "2026-12-09-work-check-does-not-resolve-the-requirements-a-record-satisfies"
scope: .
title: "The work check does not resolve satisfies: items 02, 05 and 22 cite requirements that are not in a repository model"
type: work-item
state: done
closed: "2026-12-12"
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: []
touches:
  - "shared/mise-tasks/work/work_tool.py"
  - "shared/tests/test_work.py"
  - "work/2026-12-03-operating-model-02-autonomous-identity-a-github-app-per-role.md"
value: 2
time-criticality: 1
risk-reduction: 3
size: 2
---

# The work check does not resolve satisfies: items 02, 05 and 22 cite requirements that are not in a repository model

## Description

Found. `work_tool.py` validates that `satisfies` is present (a list or `none` with a reason) and never that each name exists. I resolved every name of the 100+ records against every `.sysml` of the monorepo: all 759 requirement names resolve, including `twoAutonomousIdentities` (item 02, item 22) and `autonomyByRiskClass` (item 05); they live in `architecture/model/stakeholder/` and are on the `unframed` list, with no verification and no refinement by a system requirement. So the premise "they do not exist" is false, but the check that would have said so is missing, and a stakeholder requirement with no refinement is not a requirement that item satisfies. Item 02 also predates the simplification (`2026-12-03-simplification-of-the-agent-system`: two identities, not one App per role).

Severity: minor.

Acceptance: `work:check` fails a `satisfies` name found in no model, with its `_detects_violation` companion; items 02, 05 and 22 are read once against the simplified decisions and either re-scoped or `dropped` with the reason in the Log; they stay `future` while the stabilisation period holds.

Verified by: `mise run work:check` red on a record that cites a misspelt name.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity minor
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. shared/core/src/work.ts workFaults rejects an unknown satisfies name, tested with "satisfies: [gone]" in shared/tools/tests/tree/requirements.test.ts; re-reading items 02/05/22 falls to this triage (22 is OpenClaw)
