---
name: releasing-a-component
description: "Use when releasing, versioning, promoting, mirroring or rolling back a component (a folder) of the monorepo, or when writing the workflows and tasks that do it."
metadata:
  family: organization
  paths: ".github/workflows/**, releases/**, **/BUILD.bazel, release-please-config.json, .release-please-manifest.json"
---

# Releasing a component

A component is a folder of the monorepo that is built and released on its own (`services/status`, `www`, `releases`). It moves at its own pace, and a red component never stops another.

## Use this when

- Releasing a component, or writing the workflow that proposes or publishes a release.
- Promoting a commit, rolling back, or feeding a public mirror.

## Rules

1. **Each component has its own green ref, `green/<folder>`, created and moved only by the promotion.** It advances to a commit of `main` when the tests of the component and of every component it depends on pass, as the Bazel graph declares them; a red run leaves it where it was. It never moves backwards, and it is never deleted or force pushed (the ruleset `green-refs`).
2. **A component is released only from a commit its green ref has reached**, never from `main`.
3. **Versions are independent, one per component**: one package per folder in the release tool's manifest, tags `<component>-vX.Y.Z`, as the release tool writes them (the class `release-tag` of `standards/naming.toml`). A tag is the baseline of a release (ISO 10007): it is created only by the pipeline and is never moved or deleted (the ruleset `release-tags`).
4. **What is released is decided by what was touched**: the commit scopes since the last tag of the component and the targets Bazel finds affected. The scope of a pull request title names the component, because the changelog of each component is generated from it.
5. **The release pull request stays open; only the founder merges it** (`skills/crossing-a-one-way-door/SKILL.md`, door `publish`).
6. **Artefacts are published by digest, with a provenance attestation and a bill of materials**; `releases/` copies images by digest, never by a moving tag.
7. **An interface between components has a contract test run by the provider**; narrowing it fails unless the contraction is declared (expand only) Every interface is declared in the `catalog-info.yaml` of its component (`providesApis`, `consumesApis`, `dependsOn`) with the contract test the provider runs; how to declare and test a boundary is `architecture/runbooks/declaring-and-testing-boundaries.md`, and `mise run interfaces:check` fails an interface without one.
8. **Rollback restores the previous digest**; the code is fixed forward by a revert in a new pull request.
9. **A public mirror of a component starts from its green ref or its release tags**, never from `main`.
10. **The full suite at promotion is cheap only with the remote cache and the affected targets**; both are requirements (`buildsShareARemoteCacheAndRunOnlyAffectedTargets`).
11. **A fix is written first on `main`, then cherry-picked to the `backport/<major>.<minor>` branch of each release that needs it**, with `git cherry-pick -x`; a fix is never written on a release branch first, so that no release holds a fix `main` lacks.
12. **A release or an apply leaves an activation line** in the Log of the work item that closes it: the link of the run, the digest or the version, and the first check that passed on the running system (the status monitor, a health probe, a first request). The run is the record of the pipeline; the line says that the installed system did its job (ISO/IEC/IEEE 12207:2026, clause 6.4.10). A change that is not applied or released needs none. Enforcer: the reviewer's reading of the closing line; not checked.

Source: the founder's decisions of 2026-12-04 (`architecture/decisions/2026-12-04-components-are-released-independently-from-their-own-green.md`; rule 7 also `architecture/decisions/2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test.md`). Enforcer: the requirements of the decision, listed in `shared/tests/pending.toml` until each check is built.

## Questions to answer before proposing

- Which components does this change touch, and does the title's scope say so?
- Has the green ref of each component reached the commit to release?
- Is every artefact referenced by digest?

## Where the result goes

The workflows in `.github/workflows/`; the manifest of versions at the root; the green refs on the platform.
