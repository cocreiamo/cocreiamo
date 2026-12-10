# Migration to the typed form: for the three lanes

Decision: `architecture/decisions/2026-12-09-yaml-and-hcl-are-wiring-logic-is-typed.md`. The rule, in three lines:

1. YAML and HCL are only wiring, never logic. A workflow calls one command, the same one locally and in CI.
2. Every fact has one typed source (CUE, or a typed module) and everything else is generated from it.
3. Where generation cannot reach (Hostinger, GitHub), a contract test checks the boundary.

The ladder for closing a boundary: construction (generated) before type (does not compile) before contract test (`shared/skills/closing-boundaries-by-design/SKILL.md`). There is no gradual migration: a lane replaces every Python script, shell script, hand-written workflow and hand-kept name of its folders, and deletes what it replaces in the same pull request. Until then the old checks keep running, so `main` stays green.

## The lanes

| Lane | Folders                                                            | First things to do                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| ---- | ------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1    | `shared/`                                                          | Port the checks of `shared/mise-tasks` and `shared/tests` to `shared/tools` (TypeScript on `shared/core`). Teach the readers of the link between a verification and its test (`tests/pending.toml`, the trace, `test_test_coverage`) to read `*.test.ts` as well as `test_*.py`. Replace the guard checks of workflows (`workflow_guards.py`) by checks of the CUE vocabulary where it can refuse and by TypeScript where it cannot. Replace `uv`/`pytest`/`ruff` last. |
| 2    | `infrastructure/`, `architecture/`, `releases/`                    | Move the names written by hand in OpenTofu, `wrangler.jsonc`, the sops inputs and the tests into `shared/facts` or a CUE package of the folder; generate `terragrunt` inputs and the Workers' configuration from them. The third-party facts, the codenames and the site lists of both monorepos are in `shared/facts`. Port `mise-tasks` of the folders.                                                                                                               |
| 3    | `.github/workflows/`, `services/`, `www/`, and `cocreiamo-private` | Generate every workflow from `shared/ci` (see the worked case in the private monorepo, which is generated the same way). Port Copybara's variable names, the mise tasks that parse other tools' output, and the D1 schema versus the SQL strings of the Workers.                                                                                                                                                                                                        |

## Where things go

| What                                                                                                   | Where                                                                                                                                                           |
| ------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A fact (a repository, a site, a bucket, a secret per Environment, a client by codename)                | CUE, `shared/facts/*.cue` (or a package of your folder; the module is the root, `cue.mod`)                                                                      |
| The vocabulary of workflows (`#Workflow`, `#Job`, `#CallJob`, `#Reusable`, `#Task`, `#Use`, `#Switch`) | `shared/ci/workflow.cue`                                                                                                                                        |
| A file written from CUE                                                                                | an entry of `generated` in **your lane's file**: `generated_shared.cue`, `generated_infrastructure.cue` or `generated_ci.cue` at the root; nobody else edits it |
| Shared TypeScript (loaders, the generator, `fitness`, `requireEnv`, the typed facts)                   | `shared/core/src`                                                                                                                                               |
| The typed commands of a folder                                                                         | `<folder>/tools/` (a package named `tools`, `src/` and `tests/`), for example `infrastructure/tools`, `services/sites/tools`                                    |
| A mise task                                                                                            | one call: `node <folder>/tools/src/bin/<command>.ts <args>`                                                                                                     |
| A workflow step                                                                                        | one `mise run <task>` (`#Task`) or a pinned action (`#Use`)                                                                                                     |
| The types of the JSON Schemas                                                                          | `shared/core/src/generated/schema-types.ts` (generated; import `SchemaTypes`)                                                                                   |
| The names of the requirements                                                                          | `shared/core/src/generated/requirements.ts` (generated; `RequirementName`)                                                                                      |

Never edit a generated file: it carries the notice. `mise run generate` writes, `mise run generate:check` fails on any difference, and `mise run root:check` (so CI) runs the second.

## Adding a package

1. `<folder>/tools/package.json`: `"name": "<folder>-tools"`, `"private": true`, `"type": "module"`, scripts `test` (`vitest run`), dependencies on nothing but what you use; `core` is imported by path (`../../shared/core/src/index.ts`) until a workspace alias is needed.
2. `<folder>/tools/tsconfig.json`: `{ "extends": "../../tsconfig.json", "include": ["src", "tests"] }`. The root `tsconfig.json` is strict with `noUncheckedIndexedAccess`; never relax it in a package. The root one already includes `*/tools` and `services/*/tools`, so `mise run typed:check` type-checks yours.
3. Register the workspace in `package.json` (`workspaces`), `pnpm-workspace.yaml` and `MODULE.bazel` (`npm.npm_translate_lock` `data`), then `mise run update` (it refreshes `package-lock.json`, `pnpm-lock.yaml` and the Bazel lock). Add the package to the `typed:check` task's `npm test` line (`--workspace <path>`).
4. `<folder>/tools/BUILD.bazel`: copy `shared/core/BUILD.bazel`; the sandboxed test is the one that needs only its own files. A test that reads the whole tree or runs `cue`, `prettier` or another tool of the machine goes in `tests/tree/` and runs under `typed:check`, outside the sandbox.
5. Lint is `oxlint --deny-warnings .` at the root (one `.oxlintrc.json`), format is Prettier, CUE is `cue fmt`; `mise run format` writes all three.

## Translating a Python check and its companion

A check is a pure function of its inputs, a requirement of the model, and a companion `_detects_violation` that feeds it a wrong input. In TypeScript the three are declared together, so they cannot drift.

Before (shell in `mise.toml`, no companion, `third_party:check`):

```sh
for dir in third_party/*/; do [ -f "${dir}METADATA.toml" ] || { echo "..." >&2; status=1; }; done
```

After (`shared/core/src/checks/third-party.ts` and `tests/third-party.test.ts`, the task is `node shared/core/src/bin/third-party-check.ts .`):

```ts
export function missingMetadata(
  entries: readonly string[],
  has: (folder: string) => boolean,
): Violation[] {
  /* a pure function */
}
```

The file system is a parameter (`has`), so the companion feeds the check a tree without the file and expects exactly its violation. The binary (`src/bin/*.ts`) only reads the arguments, calls the pure function, prints the violations and sets the exit code through `main()`.

For a check that is a requirement of a model:

```ts
import { fitness } from "../src/testing.ts";

fitness("workflowShellHoldsNoExpression", {
  check: (workflow: ParsedWorkflow) => findExpressionsInRun(workflow),
  conforming: goodWorkflow,
  violating: {
    input: workflowWithAnExpression,
    violations: [{ job: "build", step: 2 }],
  },
});
```

`fitness` writes `test_workflow_shell_holds_no_expression` and `test_workflow_shell_holds_no_expression_detects_violation`, the names the `verification def` of the model states, from the one requirement name. `RequirementName` is generated from every `.sysml` model, so a name that is not a requirement does not compile; a requirement renamed in the model breaks the test at the next `mise run generate`, not in a review. When a lane replaces the Python test of a requirement, it deletes the Python file or function in the same change and keeps the `.sysml` file.

## Translating a reader of YAML, TOML or a record

- A file with a JSON Schema in `shared/schemas`: `loadYaml(file, "deadlines")`, `loadJson`, `loadToml`; the return type is the schema's generated type, and a fault is a `FileError` with the file and the field. Add a schema to `shared/schemas/map.toml` and run `mise run generate`; CUE (`typed:check`, `shared/core/src/bin/vet.ts`) validates the same files against it too.
- A Markdown record: `loadRecord(file, (data, field) => ({ id: requiredString(data, "id", field), ... }))`. Write the shape once as a function that returns the typed value.
- Facts: `import { facts, secretsOf } from "shared/core/src/facts.ts"`; `SiteId`, `RepositoryName`, `EnvironmentName`, `ClientCodename` are types. A command reads its secrets with `requireEnv(secretsOf("sitePublish"))`, and the workflow that runs it passes the same list (generated).

## Facts in both monorepos

The public module cannot import the private one, and the private one has not the public registry yet. The private monorepo has its own `cue.mod`, a copy of the vocabulary of `shared/ci` (`workflows/ci/workflow.cue`) and the facts that are its own (the clients by folder). Real names never enter the public module: it holds codenames only. The first work of lane 3 is to publish `shared/ci` to a CUE registry (or to vendor it by a generated copy checked in both repositories), so that the copy is not edited by hand; until then the copy is identical and a comment at its head says so.

## What must stay true while you work

- `mise run check` is green on every pull request; delete the Python or shell a typed command replaces, with its test, in the same change; do not leave both.
- A reusable workflow that reads secrets declares them in its `#Reusable`; its callers cannot be generated without passing them.
- Never apply infrastructure, never write a secret, never write a real name of a tenant or a person in this repository.
