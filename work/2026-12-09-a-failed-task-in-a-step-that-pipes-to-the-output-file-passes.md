---
id: "2026-12-09-a-failed-task-in-a-step-that-pipes-to-the-output-file-passes"
scope: .
title: "A task that fails inside the step that tees it to the output file passes the job"
type: work-item
state: done
closed: "2026-12-12"
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: high
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: ["work/2026-12-04-ci-critical-path.md"]
touches:
  - ".github/workflows/check.yml"
  - "shared/tests/test_workflow_shell.py"
value: 13
time-criticality: 20
risk-reduction: 13
size: 1
---

# A task that fails inside the step that tees it to the output file passes the job

## Description

Found. The step `task` of `.github/workflows/check.yml` runs `mise run "$TASK" ... | tee -a "$GITHUB_OUTPUT"` when `write-output` is true, and sets no `shell:`. A step with no `shell:` runs `bash -e {0}`, which has no `pipefail`, so the step takes the exit status of `tee`. Observed locally: `bash -e -c 'false | tee /dev/null'` exits 0; with `-o pipefail` it exits 1. `ci.yml` calls it with `write-output: true` for the job `changes` (task `//shared:components:show`), whose outputs (`folders`, `tests`) decide which checks and which Bazel tests run. If the task fails, `changes` is green with empty outputs, and the folder checks and `affected` run nothing while the required check reports success: a check that cannot fail.

Severity: blocker (a check that cannot fail).

Acceptance:

1. The step fails when the task fails, whether or not it writes the output (for example `set -o pipefail` in the step, or `shell: bash` which adds it).
2. A test in `shared/tests/test_workflow_shell.py` runs the step text with a stand-in task that exits 1 and asserts a non-zero status, with its `_detects_violation` companion run against the unfixed text.
3. A static check of `mise run workflows:check` refuses a `run:` that pipes without `pipefail` in the workflows (a general guard; see `skills/designing-guards`), or the same hole is listed as found in every other workflow (`grep -n '| tee\|| ' .github/workflows`).

Verified by: the test of point 2 red on `main` and green after; `mise run workflows:check` on a workflow with a bare pipe.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity blocker
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. check.yml no longer tees (step is `mise run //:ci:run`), default shell is bash with pipefail, and shared/tools/src/lib/workflow-guards.ts plus tests/workflow-guards.test.ts refuse a shell without pipefail.
