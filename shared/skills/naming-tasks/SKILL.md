---
name: naming-tasks
description: "Use when adding, renaming or moving a task of mise (or of any task runner): which tasks to create, which verbs to use, and where the task lives."
metadata:
  family: organization
  paths: "mise.toml, **/mise.toml, **/mise-tasks/**"
---

# Naming tasks

A task is the interface a person and the CI share. The same need has the same name in every folder, so nobody has to read a folder to know how to check it.

## Use this when

- Adding a task, or finding one that is run once and forgotten.
- Choosing the name of a task, or moving a task between a folder and the root.

## Rules

1. **A task answers a recurring need of a person or of the CI**: to check, test, format, install, clean, build or release. A command run once is a command in a document or a runbook, not a task.
2. **The verb comes first and comes from the standard verbs when one exists**: `check`, `test`, `lint`, `format`, `build`, `install`, `clean`, `ci`, `generate`, `setup`, `bootstrap`, `update`, `run`, `deploy`, `release`. The rest are named `<area>:<verb>[-<object>]` (`naming:check`, `work:index`, `secrets:check`); the full list of accepted verbs is the check's.
3. **A task that more than one folder needs lives once at the root** and takes the folders as its input; a folder keeps only what is its own (its tests, its model, its build).
4. **A git hook task carries the name of the hook** (`pre-commit`, `commit-msg`, `pre-push`, `post-merge`), because git fixes it.
5. **A task that a tool can skip declares its `sources` and `outputs`**, so that an unchanged input does not run it again.
6. **A task is one call to a typed command**, `node <folder>/tools/src/bin/<command>.ts` or a Bazel target, never a shell loop or a pipeline that parses another tool's output (`skills/closing-boundaries-by-design/SKILL.md`, rule 4).
7. **A task's name states its role, in English, never the tool or the value it runs with** (`skills/naming/SKILL.md`, rules 1 and 23): the tool and the value change, the need does not. Bad: `prettier`, `deploy-italy`, `controlla`. Good: `format`, `deploy` with the target as an argument, `check`.

Sources: the GNU Coding Standards, "Standard Targets for Users" (`all`, `check`, `install`, `clean`, `dist`); GitHub's "Scripts to Rule Them All" (`bootstrap`, `setup`, `update`, `test`, `cibuild`, `server`, `console`); the script names npm users expect (`test`, `build`, `lint`, `format`, `start`); the verbs of Bazel and Buck2 (`build`, `test`, `run`, the cache a property rather than a task). Source of the rules: the founder's decision of 2026-12-04 ([decision](../../../architecture/decisions/2026-12-04-tasks-are-named-with-standard-verbs.md)). Enforcer: rule 2, `taskNamesUseAStandardVerb`; rule 7, the review (decision `2026-12-10-meaning-is-reviewed-shape-is-checked`); rule 3, the judge's reading; the form of a name, the class `command` of `standards/naming.toml`.

## Questions to answer before proposing

- Who runs this task, and how often?
- Is there a standard verb for it?
- Does another folder need the same task?

## Where the result goes

The task to a file of its own, `mise-tasks/<area>/<verb>.toml` of the root or of the folder (`skills/using-mise/SKILL.md`, rule 1); the verb list to the check (its test).
