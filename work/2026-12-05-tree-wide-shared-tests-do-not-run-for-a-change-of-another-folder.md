---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-05"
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
