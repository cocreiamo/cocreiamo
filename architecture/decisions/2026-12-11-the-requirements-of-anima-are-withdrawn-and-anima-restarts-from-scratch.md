---
id: "2026-12-11-the-requirements-of-anima-are-withdrawn-and-anima-restarts-from-scratch"
date: "2026-12-11"
decided: "Every requirement of Anima written until 2026-12-11 is withdrawn and leaves the public monorepo, with the tasks, Bazel targets and checks that served only them; the product restarts from scratch, and its first new requirement brings its checks back."
words: "«tutti i requisiti di anima ad oggi … non ci servono più, tutto anima lo ricomincio quindi tutti i requisiti sono sbagliati ad ora»"
supersedes: "2026-12-09-anima-stays-frozen-and-what-is-learned-becomes-unsatisfied-requirements"
authorises: []
scope: ""
alternatives:
  - "Keep the requirements as proposed and unsatisfied (the decision of 2026-12-09): not chosen, the founder judged them all wrong, and a wrong requirement kept in the model is read as knowledge."
  - "Mark each requirement rejected and keep the files: not chosen, the folder would carry 36 files nobody builds from, with their checks; the snapshot in the private monorepo keeps them for reference."
  - "Keep the model tasks and the empty Bazel targets ready for the restart: not chosen, a check with nothing to check passes and proves nothing; the restart adds them with its first requirement."
applied_in:
  - "anima/requirements/: removed (snapshot in the private monorepo, archive/anima-requirements-2026-12-11/)"
  - "anima/mise-tasks/model/: removed"
  - "anima/BUILD.bazel: the model_check and model_export targets removed"
  - "anima/mise.toml: the SysML pilot, model:check and requirements:* tasks removed; check keeps naming:check"
  - "anima/README.md, anima/AGENTS.md, CODEOWNERS"
  - "work/2026-12-04-how-objects-in-queries-and-commands-show-their-context.md: dropped"
recorded_by: copilot
---

## Context

On 2026-12-09 Anima was frozen and what was learned about it was written as proposed, unsatisfied requirements. On 2026-12-11 the founder decided to restart Anima from scratch and judged every requirement written so far wrong.

## Decision

1. Every file of `anima/requirements/` leaves the public monorepo; the private monorepo keeps a snapshot for reference.
2. What served only those requirements leaves with them: the model tasks, the Bazel targets of the model, the requirement checks of the folder, and the work item that refined them.
3. The skeleton stays: README, AGENTS, licences, `core/`, `ee/`, `config/`. The shared requirement tooling stays, as other folders use it.

## Consequences

`mise run //anima:check` checks only names until the first new requirement is written; that change brings back the model and requirement tasks of the folder.
