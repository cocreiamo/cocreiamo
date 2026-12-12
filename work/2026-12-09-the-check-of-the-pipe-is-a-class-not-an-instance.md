---
id: "2026-12-09-the-check-of-the-pipe-is-a-class-not-an-instance"
scope: .
title: "A check that every run step that pipes stops on the first failing command"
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
links:
  [
    "work/2026-12-03-operating-model-01-guard-tests-and-static-workflow-analysis-as.md",
  ]
touches:
  - "shared/mise-tasks/workflows/check"
  - "shared/tests/test_workflow_guards.py"
value: 8
time-criticality: 5
risk-reduction: 13
size: 3
---

# A check that every run step that pipes stops on the first failing command

## Description

Class behind `2026-12-09-a-failed-task-in-a-step-that-pipes-to-the-output-file-passes` (root cause, not the instance: core rule, "an instance fix never closes a recurring class"). The guards of `workflows:check` read permissions, injection and pinning; none reads the shell semantics of a `run:`. A step with no `shell:` runs `bash -e {0}`: no `pipefail`, no `-u`. Every `run:` with a pipe, a command substitution in an assignment or a `curl | jq` that feeds a later step is a candidate (for example the OIDC token request of `site.yml`).

Severity: major.

Acceptance: a guard, declared by its good case (`skills/designing-guards`): a workflow sets `defaults.run.shell: bash` (which adds `-eo pipefail`) at the top, or every multi-command `run:` begins with `set -euo pipefail`; the guard fails a workflow that does neither, with `_detects_violation` on a workflow with a bare pipe; the existing workflows are brought to the good case in the same change.

Verified by: `mise run workflows:check` red on a fixture, green on the tree.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. shared/tools/src/lib/workflow-guards.ts guard "shell" requires defaults.run.shell bash with pipefail; every .github/workflows/*.yml sets shell: bash; tested in shared/tools/tests/workflow-guards.test.ts
