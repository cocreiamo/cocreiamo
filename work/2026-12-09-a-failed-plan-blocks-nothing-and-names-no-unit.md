---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links:
  - "work/2026-12-03-check-that-required-workflows-run-in-the-merge-queue.md"
touches:
  - ".github/workflows/plan.yml"
  - ".github/workflows/ci.yml"
  - "infrastructure/mise-tasks/pipeline/**"
---

# The plan of a pull request fails without naming its unit, and the failure does not block the merge

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Evidence: of the last five runs of the workflow Plan on pull requests, four failed on 2026-12-09 (the two latest on a pull request that changes only an ADR of the infrastructure folder). The log of the job ends with "task failed" and nothing says which unit or why (the runbook: "the log of the job says which unit failed and nothing else"; the detail needs a local `mise run plan:show` with the maintainer's sign-in). The job `required` of `ci.yml`, the only check the ruleset asks for, does not depend on Plan, so a pull request with a red plan merges. ADR 0008 and requirement `every-change-planned` rest on the plan being read before the merge.

Acceptance:

1. The first failure of a plan names the unit and a class (sign-in, state, provider, code) in the job summary, without a value.
2. A decision recorded in this Log: either Plan is part of what the ruleset requires for a change that touches the infrastructure, or a red plan opens a visible comment and the reason it cannot block is written in the pipeline runbook.
3. A docs-only change that touches `infrastructure/docs/**` does not run a plan that can fail (the `paths` of the Apply workflow already exclude them; the Plan workflow does not).
4. A test over `plan.yml` and the aggregate job asserting the decision of item 2.

Verified by: a branch with a deliberately broken unit showing the named unit; the test.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-09 platform (opus) from cocreiamo: decision of item 2: Plan is part of what `required` needs, with no change to the ruleset (it already requires `required`). `plan.yml` is called by `ci.yml` (job `plan`), runs in the pull request and in the merge queue, and succeeds saying why when there is nothing to plan (fork, push, a change no plan reads, which includes `infrastructure/docs/**`). Items 1, 3 and 4 done: the plan task prints one error line per failed unit, per difference of the Apps and per stage; tests in `infrastructure/tests/repository/test_pipeline_tasks.py` and `shared/tests/test_workflow_shell.py`. Cause found: the failures of 4 of the last 5 pull requests were all one Apps difference, an App installed whose file was only on an open pull request.
