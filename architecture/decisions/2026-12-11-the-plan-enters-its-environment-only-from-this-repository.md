---
id: "2026-12-11-the-plan-enters-its-environment-only-from-this-repository"
date: "2026-12-11"
decided: "A job that a pull request can start holds no secret and no Environment, unless its condition is one a fork cannot satisfy: the head repository of the pull request is this repository, or the event is the merge queue. The plan of the infrastructure, a required check of every pull request, declares exactly that condition and enters the Environment `plan` (the identity that only reads); a pull request from a fork and a push skip it. The rule stays whole for forks."
words: '«ok per "Decisione A … la regola resta per i fork. Il piano invece è ammesso solo per le PR che nascono da un ramo di questo repository e nella coda di merge" fai come proponi»'
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Keep the rule as it was and leave the plan out of the required checks: not chosen, a red plan would then not block a merge, and the plan is the review of an infrastructure change."
  - "An exception by the name of the job or of the workflow: not chosen, it admits whatever that job is later made to do, from a fork too; the condition admits only what a fork cannot start."
  - "Any condition that mentions the head repository: not chosen, a condition written the other way, or joined to another with `||`, would let a fork in; the check admits the one condition written in the facts, and nothing looser."
applied_in:
  - "shared/facts/secrets.cue: `notFromAFork`, the one text of the condition"
  - ".github/pipeline/platform.cue: the plan job declares it; .github/pipeline/checks.cue: `required` allows the plan to be skipped"
  - "shared/tools/src/lib/practice.ts: the check of aWorkflowThatChecksAPullRequestHoldsNoSecret admits it"
  - "shared/requirements/a-workflow-that-checks-a-pull-request-holds-no-secret.sysml"
recorded_by: copilot
---

The words were said in Italian on 2026-12-11, in answer to the copilot's account of the red check of the pull request that makes the plan of the infrastructure a required check: the requirement `aWorkflowThatChecksAPullRequestHoldsNoSecret` (decision `2026-12-03-workflow-security-checks`) refused the plan job, because it enters the Environment `plan`. The founder approved the copilot's proposal, "Decision A", as stated above. This reopens that requirement; it does not supersede the decision of 2026-12-03, whose rule still holds for every other job.

## Decision

1. **A job that a pull request can start may enter an Environment only under the condition a fork cannot satisfy**: `github.event.pull_request.head.repo.full_name == github.repository || github.event_name == 'merge_group'`. The text is written once, in `shared/facts`; the workflow is generated with it and the check compares with it.
2. **The check admits that condition exactly.** A job with an Environment or a secret and no condition, or with any other condition (one a fork can satisfy, or that one joined to another), still fails.
3. **The plan declares it.** For a pull request from a fork and for a push the plan job is skipped, and the gate `required` allows that skip; in a pull request from a branch of this repository and in the merge queue it runs, and a red plan blocks the merge.

## Consequences

A pull request from a fork gets no plan; the merge queue plans it before the merge. The identity of the plan only reads, and the federation accepts it only for the Environment `plan` of this repository.

## Undo

A later decision supersedes this one; `notFromAFork` and the condition of the plan job are removed, the plan leaves the required checks or the Environment, and the check returns to refusing every Environment.
