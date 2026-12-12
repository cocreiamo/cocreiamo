---
type: work-item
state: in-progress
owner: platform
assignee: copilot / parent-session (opus)
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: high
satisfies: none
satisfies-reason: "the requirement that every check runs hermetically is written with the step that closes this item"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-the-whole-monorepo-builds-with-bazel-hermetically.md",
  ]
touches: ["MODULE.bazel", "**/BUILD.bazel", ".github/workflows/ci.yml"]
value: 8
time-criticality: 5
risk-reduction: 5
size: 20
---

# Move every check of the monorepo into Bazel

## Description

The foundation is in place: Bazel and Node fetched by Bazel, the TypeScript (Vitest) suites that need nothing outside the sandbox, and the `bazel` job of `ci.yml`; no Python is left in the repository. The steps that remain, each one pull request:

1. The other tests of `shared/` and those of `infrastructure/` and `architecture/`: replace the calls to `mise run` and to outside tools with Bazel targets they depend on (the affected targets and the npm and OpenTofu tests are already Bazel targets).
2. The formatters and linters in use (oxfmt and oxlint or prettier as the repository has them, taplo, typos, actionlint, zizmor, gitleaks, reuse) as Bazel tools fetched with checksums, run as tests of the formatting.
3. JavaScript: the Workers and the site built and tested by Bazel (the npm workspace lock Bazel reads is done).
4. The SysML pilot and the Java runtime as Bazel repositories; `model:check` as a test.
5. The remote cache on the build-cache service.
6. The folder jobs of `ci.yml` replaced by `bazel test` over the affected targets; the mise tasks left are the ones a person runs by hand.

Done when `ci.yml` runs only Bazel and no check reads a tool outside the sandbox.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus), with the foundation
- 2026-12-04T18:00Z the folder fan-out of `ci.yml` became the affected targets (target-determinator, `mise run affected:test`); `components:show` names the components with an affected target for the folder checks, the site and the promotion. Node suites (`npm_test`) are hermetic Bazel targets (aspect_rules_js over `pnpm-lock.yaml`, imported from `package-lock.json` by `pnpm import`); OpenTofu units (`tofu_*`) are Bazel targets with `requires-network`, until a provider mirror replaces them. Still under mise only: the tests that call tools of the machine (mise, reuse, git, the pilot) in `shared/`, `architecture/` and `infrastructure/`; `ci.yml` still runs the folder checks through mise.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. Python, pytest and ruff no longer exist in the repository.
