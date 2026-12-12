---
type: work-item
state: done
closed: "2026-12-12"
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
value: 13
time-criticality: 13
risk-reduction: 8
size: 3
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
- 2026-12-10T12:00Z by platform (sonnet): redone in the typed shape. The plan task (infrastructure/tools/src/pipeline/plan.ts) prints one error annotation per failed unit, per difference of the Apps and per stage that stopped the run, with no value and no workflow command in the text; the step `scope` is the typed command `pipeline:scope` (scope.ts), which says when there is nothing to plan; plan.yml is a reusable workflow generated from CUE and called by the job `plan` of ci.yml, which `required` waits for, so a red plan blocks a merge in the pull request and in the merge queue. Requirements aPlanRunsOnlyForAChangeAPlanReads and aFailedPlanNamesTheUnitAndTheReasonInTheLog. Not verified: a hosted plan run in the merge queue and on a fork pull request (the first run will show).
- 2026-12-11T18:00Z platform / port-d (sonnet) from cocreiamo: done by pull request 148, verified on main: the plan prints one error annotation for each failed unit, for the Apps and for the stage that stopped it (`infrastructure/tools/src/pipeline/plan.ts`, tests in `plan.test.ts`); `ci.yml` calls `plan.yml` and `required` needs it, so a red plan blocks the merge, in the queue too; the step `scope` lets a change no plan reads pass saying why (requirement aPlanRunsOnlyForAChangeAPlanReads, `scope.test.ts`). Pull request 107 is closed in favour of it.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. plan.ts prints one error annotation per failed unit; ci.yml job plan is needed by required (ci.yml lines 23-51); requirement a-failed-plan-names-the-unit-and-the-reason-in-the-log.sysml; Log of 2026-12-10 says so.
