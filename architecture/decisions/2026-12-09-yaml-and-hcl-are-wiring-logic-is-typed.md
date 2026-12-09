---
id: "2026-12-09-yaml-and-hcl-are-wiring-logic-is-typed"
date: "2026-12-09"
decided: "Stop and migrate everything the organization has, at once and not gradually, to one rule: YAML and HCL are only wiring and never logic; every fact has one typed source from which the rest is generated; where generation cannot reach, a contract test checks the boundary. The languages are CUE for configuration and wiring and TypeScript in strict mode as the only language of logic; Python and shell go away completely. The runtime is Node, already pinned. The foundation lands first, as one macro pull request; three agents then migrate shared/, infrastructure with architecture and releases, and CI with services, www and the private monorepo, in parallel."
words: "«allora fermiamo tutto. migriamo tutto ciò che abbiamo ad ora in questa forma … niente migrazione graduali» «vedi di fixare skills» «arrivati a checkpoint: rivalutiamo tutto piano»"
supersedes: none
alternatives:
  - "Keep Python for the checks and add TypeScript only for the Workers: not chosen, the founder asked for no gradual migration, and two languages of logic leave the boundary between them untyped."
  - "Bun as the runtime and test runner: not chosen, see Runtime below; it would add a second runtime beside the Node that Bazel, the Workers' test pool and every pinned tool already use."
  - "Generate the workflows with a TypeScript templating library and no CUE: not chosen, the values that must agree (a secret's name, an input, an Environment) are constraints, and CUE states a constraint once and refuses what violates it, where a template only prints."
  - "Keep one repository's CUE in each repository and share nothing: not chosen for the public monorepo, which holds the one module; the private monorepo keeps a copy of the workflow vocabulary until the module is published to a registry (a work item of the CI lane)."
  - "A gradual migration check by check: not chosen, the founder's words above."
applied_in:
  - "cue.mod/module.cue, generated*.cue, shared/facts/, shared/ci/"
  - "shared/core/ (the typed core), tsconfig.json, .oxlintrc.json"
  - "mise.toml: tasks typed:install, typed:check, generate, generate:check, third_party:check"
  - "shared/skills/closing-boundaries-by-design/SKILL.md and the skills listed under Skills"
  - "MIGRATION.md"
recorded_by: copilot
---

The words are the founder's, said in Italian on 2026-12-09, in three messages; the first is as relayed to the copilot, with its elision. The rule below is the copilot's formulation, which the founder approved verbatim the same day.

## The rule

1. **YAML and HCL are only wiring, never logic.** Every CI workflow does one thing: it calls a command, the same one locally and in CI. Logic lives in typed code, verified by the compiler and the tests.
2. **Every fact has one typed source, and everything else is generated from it:** resource names, secrets, clients, the links between a requirement and its test. A wrong name becomes a compile error, not a failed release.
3. **Where generation cannot reach** (Hostinger's or GitHub's interfaces), a contract test checks the boundary.

The ladder that follows from it, cheapest and strongest first: construction (the wrong thing cannot be generated), then type (it does not compile), then contract test (it is checked where the two sides meet). `skills/closing-boundaries-by-design/SKILL.md` states it.

## Languages and tools

- **CUE** (pinned in `mise.toml`) holds configuration and wiring. It validates the existing YAML, JSON and TOML against the existing JSON Schemas of `shared/schemas`, which it imports at the moment of the check (one schema, no second copy), and it generates the workflows, the configuration of the Workers and the inputs of the infrastructure from one source. The module is at the root (`cue.mod`), the facts are in `shared/facts`, the vocabulary of workflows in `shared/ci`, and every generated file is an entry of `generated` in a file `generated_<lane>.cue` of the root.
- **TypeScript in strict mode** is the only language of logic: `strict`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes` and erasable syntax only, so Node runs the files as they are. The types of the JSON Schemas, the facts and the names of the requirements are generated into `shared/core/src/generated`.
- **Python and shell go away completely.** Until the lanes replace each check, the existing ones keep running so that `main` stays green; the lanes delete them with the requirement they migrate.
- **Test runner:** Vitest, which the Workers already use. **Lint:** Oxlint, one pinned binary, with `tsc` doing the type work. **Format:** Prettier, which already formats the whole repository, and `cue fmt` for CUE.

## Runtime: Node, not Bun

Node 26 is pinned in `mise.toml` and in `MODULE.bazel` (the toolchain of `rules_nodejs` and `aspect_rules_js`), and it is what Wrangler, the Workers' test pool and the Pact verifier run on. It runs TypeScript files natively, so no transpiler is added. The Bazel of this repository has a Node toolchain and no Bun one, and Bun would run the same tests on a runtime that differs from the one of the Workers' tests, and would make a second runtime to pin, lock and audit. Node serves every need at the cost of nothing.

## Layout

One workspace package for the shared core, `shared/core`, and one package `tools` in each folder that has typed commands (`infrastructure/tools`, `architecture/tools`, `releases/tools`, `services/<worker>/tools`), named after the folder's job: the folders already say what they are, so the code of a check lives beside what it checks and not in a `tools/` of the root that the three lanes would all edit. The core is what the packages import (loaders, the generator, the helpers of a check and its companion, the typed facts); nothing imports from another folder's `tools`. CUE is a single module because a constraint must be able to name a fact of another folder.

## Superseded in part

This record supersedes, in part, every earlier record that prescribes Python, `uv`, `pytest` or shell for the tooling of the organization, and the skills that cite them. It does not edit them (they stay as they were decided); where they conflict, this one governs, and the lanes retire the code those records applied. The records found by reading `architecture/decisions/` and `shared/skills/` for Python, `uv`, `pytest` and shell:

- `2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell`: its Python wrappers as Bazel targets and its maintained-tool-over-home-grown-shell direction (kept: a maintained tool over code of ours); the targets become TypeScript.
- `2026-12-03-hooks-guard-the-agents-commands`: the refusal of a bare `python` stays while Python exists; the hooks themselves are shell and move to typed commands.
- `2026-12-03-workflow-security-checks` and `2026-12-04-adopt-the-security-workflows-of-the-gap-report`: their guard checks (`workflow_guards.py`) move to TypeScript, and the workflows they guard are generated from CUE.
- `2026-11-28-running-tests-standard`: its tool-agnostic rules stand; the entry point of a moment is a typed command.
- `2026-12-04-ci-and-checks-run-in-parallel-and-generated-files-are-not-committed`: `critical_path.py` and `work_tool.py` move to TypeScript; its rule that the work index is generated where it is read stands, and the generated workflows, being read by GitHub, are committed and checked.
- `2026-11-29-the-flow-of-a-lot-is-written-once`, `2026-11-29-no-ceiling-on-lots-in-flight`, `2026-11-29-the-pull-rule-limit-is-six`: `lots_tool.py`.
- `2026-12-03-dates-written-in-files-become-backlog-work`: `due_scan.py` and `work_tool.py`.
- `2026-12-04-the-inventory-of-production-is-printed-where-it-is-read`: `generators.py`.
- `2026-12-04-the-parallelism-audit-fixes-are-approved`: `pytest-xdist` and `test_hooks.py`.
- `2026-12-04-patch-times-coverage-floors-and-central-audit-logs`: the shell scripts the tests of `releases` drive.
- `2026-11-29-rules-are-written-by-the-agents-and-reviewed-by-the-founder` and `2026-12-09-read-the-documentation-before-writing-glue`: they name `test_standards.py` as the check of a rule; the check moves to TypeScript.
- Not superseded: `2026-12-06-new-buckets-only-on-r2` adopts a maintained backup tool that happens to be written in Python; adopting a tool in another language is not writing our own.

The skills that prescribed Python, `uv`, `pytest`, shell or hand-written YAML were rewritten the same day (see Skills).

## Skills

`closing-boundaries-by-design` is new. These were changed to prescribe the rule and the languages: `using-github-actions` (rule 15), `using-mise` (rules 6 and 7), `writing-fitness-functions` (rule 12), `designing-guards`, `running-tests`, `naming` (rule 4), `naming-tasks`, `writing-comments` (its paths), `using-testcontainers-podman` and `using-sysml-pilot` (a note), and `AGENTS.md` of the root.

## Consequences

- A caller of a reusable workflow cannot be generated without the inputs and the secrets the callee declares: the case of the called workflow that got empty secrets (`skills/using-github-actions`, rule 11) is an error of the generator.
- The first case is the client-site workflows of the private monorepo, generated from CUE in that repository, with the same layout.
- The foundation is a checkpoint: after the three lanes land, the whole is re-evaluated, slowly, as the founder said («rivalutiamo tutto piano»).
