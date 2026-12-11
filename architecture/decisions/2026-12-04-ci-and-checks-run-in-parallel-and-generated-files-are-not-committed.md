---
id: "2026-12-04-ci-and-checks-run-in-parallel-and-generated-files-are-not-committed"
date: "2026-12-04"
decided: "The findings of the parallelism audit are fixed: the comparison of what a change affects is made once in CI; the checks of a moment run together; Bazel starts from one environment and its caches are kept; the work index is generated where it is read and is never committed; and the requirements of the audit that concern these enter the model after the fixes. The 5-minute budget and every timeout stay as they are, and the shallow checkout is not done now (it comes with the remote cache)."
words: "fixa tutto; si fixa tutto ... va bene tutto"
supersedes: none
alternatives:
  - "Compute the components from a path map without Bazel: not chosen, it can drift from the dependency graph that says what a change affects."
  - "Keep committing work/INDEX.md and regenerate it in each branch: not chosen, every change to a record rewrote one file and parallel changes conflicted on it."
  - "A shallow checkout for the jobs that need no history: not now, the founder decided it comes with the remote cache."
applied_in:
  - ".github/workflows/ci.yml"
  - ".github/workflows/check.yml"
  - ".github/workflows/weekly.yml"
  - "mise.toml"
  - ".bazelrc"
  - "shared/mise-tasks/components/show"
  - "shared/mise-tasks/ci/critical_path.py"
  - "shared/mise-tasks/work/work_tool.py"
  - "shared/requirements/critical-path-of-the-commit-moment-within-budget.sysml"
  - "shared/requirements/check-tasks-need-no-order.sysml"
  - "shared/requirements/a-generated-file-is-not-edited-by-two-changes.sysml"
  - "shared/requirements/a-bazel-call-starts-from-one-environment.sysml"
recorded_by: copilot
---

## What is decided

The founder answered «fixa tutto» to the findings of the audit in `parallelism-audit` (in the private knowledge base), and «si fixa tutto ... va bene tutto» to five lines: (1) the backlog index is generated at integration and is no longer committed by branches; (2) the comparison of what a pull request touched is computed once in CI, the budget of 5 minutes unchanged; (3) parallel tests use a fixed number of workers from configuration; (4) the six drafted requirements enter the model after the fixes land; (5) a shallow checkout is not done for now.

Four of the six requirements are written with this change, each with its test and its companion: the critical path of the commit moment, checks that need no order, a generated file not edited by two changes, and Bazel started from one environment. The two that concern tests and workers belong to the change of the tests.

undo: a later decision removes the requirements and restores the committed index.
