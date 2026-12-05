---
type: work-item
state: done
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-05"
closed: "2026-12-05"
priority: normal
scope: shared
satisfies: none
satisfies-reason: "a problem report: a check that reads another folder's file did not run on the change of that file"
outcome: change
links: []
touches: ["shared/BUILD.bazel", ".github/workflows/ci.yml"]
---

# Tree-wide shared tests do not run for a change of another folder

## Description

Pull request #49 raised the coverage floor of `infrastructure/` in its `pyproject.toml`. Its checks were green, and the promotion after the merge failed on `//shared:test_coverage_floor`, which compares that floor with the model of `shared/`. The test is in `sandboxed_off` of `shared/BUILD.bazel` ("reads the configuration of every Worker in the tree"), so it declares no data, Bazel does not find it affected by a change of `infrastructure/`, and the fast checks of the pull request never ran it. The same holds for every test of `sandboxed_off` and `mise_only`. Make such a test run for the changes of the files it reads (declared data of the files it reads, or the root check running the tree-wide tests on every change), measured against the budget of the fast checks; no test is skipped and no budget is raised.

## Log

- 2026-12-05T03:10Z opened by copilot / parent-session (opus): evidence, the Promote and Coverage runs on main for commit 68e818e (#49), both failing on `infrastructure: the configuration floor 84 is not the model's 81`; fixed forward by the pull request that sets the model's floor to 84.
- 2026-12-05T04:10Z progress by copilot / parent-session (opus): the test of #49's failure now declares what it reads. Every component exports its configuration files (`mise.toml`, `pyproject.toml`, `coverage.toml`, `vitest.config.js`, `package.json`), `pytest_suite` takes `test_data` per test file, and `//shared:test_coverage_floor` declares the floor files and tasks of the five folders whose floors it compares; `bazelisk query 'rdeps(//shared:all, //infrastructure:pyproject.toml)'` now names it. Open: the other tests of `sandboxed_off` and `mise_only` that read the whole tree, which cannot declare the whole tree as data; for them the root check running them on every change is still to be weighed against the budget.
- 2026-12-05T09:10Z progress by copilot / parent-session (opus), at the founder's «si a tutto»: the tests of `sandboxed_off` that read the whole tree are tagged `tree-wide` (`tree_wide` of `pytest_suite`), and `components:show` adds them to the tests of every change. Open: the tests of `mise_only`, which run only in the test task of `shared/`.
- 2026-12-05T13:50Z done by copilot / parent-session (opus): the tests of `mise_only` run in the `test` task of `shared/`, which `folders` ran only when shared/ was affected. The new `whole-tree` job of ci.yml runs that task on every change that does not already check shared/ (same budget as `folders`: 5 minutes; in the last green run of main `folders (shared)` took 3.5 minutes, beside `affected`, so the wall clock of the checks barely grows). Nothing skipped, no budget raised. Unverified until the pull request's run: the duration of the job alone.
