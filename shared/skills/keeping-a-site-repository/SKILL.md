---
name: keeping-a-site-repository
description: "Use when creating or changing the repository of a client's static site, or writing the workflow it calls: what the repository holds and does not, the exact caller of the shared site workflow, where concurrency lives, how only the default branch publishes or rolls back, and what it asks of the platform."
metadata:
  family: organization
  paths: "headers.json, .github/workflows/site.yml"
---

# The repository of a site

A site is one repository that builds static pages and publishes them through `services/sites/`, which serves every site. Such repositories are all alike, so what they share is written once, outside them.

## Use this when

- Creating the repository of a site, or changing its workflow, headers, licences or tests.
- Changing `.github/workflows/site.yml` here, which every site calls.
- Writing the workflow of a new site, or changing one.

## Rules

1. **Its name is `<client>-www` and it is public by default**; a client may ask for a private one, whose paid minutes are weighed as in `skills/verifying-hosted-first/SKILL.md`, rule 5. Enforcer: the class `repository` of `naming.toml`, with `--live`; not checked: the suffix, which that class does not state.
2. **It holds only what is the site's own**: the pages and their build (`package.json` with the scripts `build` and `test`, its lock file, `.node-version`); `headers.json`, the headers the site adds to the common ones, which is where its Content-Security-Policy is declared; its tests; `mise.toml`, whose task `check` runs the shared checks; licence information (rule 3); the shared standards as the submodule `shared/`, pinned to a commit; an `AGENTS.md` that routes to them; one workflow, the caller of rule 6.
3. **Licence information follows REUSE**: the code that builds and tests the site is under the organization's default (`skills/licensing-repositories/SKILL.md`, rule 1); the texts, the images and the marks are not licensed for reuse, `LicenseRef-AllRightsReserved`, with that text in `LICENSES/`; `REUSE.toml` says which file is which. Enforcer: `reuse lint`; not checked: that a text or an image is not left under the default.
4. **It holds no requirements model of its own.** What every site must meet (security headers on every response, a declared Content-Security-Policy, nothing loaded from a third-party host, a privacy page that matches what the pages collect) is written once, in the model of `services/sites/`, and each site inherits its verification through the reusable workflow; a model in each site would be as many copies to keep aligned. Its own tests cover what is its own. Source: [decision](../../../architecture/decisions/2026-11-30-a-site-repository-holds-no-model-of-its-own.md). Enforcer: the step of the reusable workflow that runs the check of `services/sites/` on the built site; not checked: the privacy page, which each site tests itself.
5. **It asks the platform and creates nothing**: its bucket, the token that writes that bucket alone and its name on the network are requested with a work record for `infrastructure/` (`agents/platform.md`), which also writes in the Environment `publish` the variable and the three secrets the called workflow reads.
6. **Its workflow is the caller of rules 8 to 12 below, and nothing else**: they hold the caller, why it declares no `concurrency`, and how only the default branch publishes or rolls back.
7. **No repository of its own is needed for its status page**: the site sends its `status.toml` to the one monitor, `services/status/`, which serves the page at `status.<the site's name>` (`skills/keeping-a-site-repository/SKILL.md`, rule 11; decision [`status-portal-and-no-backstage`](../../../architecture/decisions/2026-12-03-status-portal-and-no-backstage.md), which replaces Upptime).

Rules 8 onwards (the workflow of a site): the repository has one workflow, which calls two shared ones. What is written here is the caller and what the called workflow guarantees.

8. **The workflow of a site is this caller and nothing else**: `check` runs the repository's `mise run check` (the shared checks of names and comments, the licences, the scan for secrets), `site` builds, tests and publishes, pinned to a commit of this repository:

   ```yaml
   name: CI
   on:
     pull_request:
     push:
       branches: [main]
     workflow_dispatch:
       inputs:
         rollback: { type: boolean, default: false }
         version: { type: string, default: "" }
   permissions:
     contents: read
   jobs:
     check:
       if: ${{ !inputs.rollback }}
       uses: cocreiamo/cocreiamo/.github/workflows/check.yml@<commit> # main
       with:
         mise-version: <the version the platform pins>
         submodule-paths: shared
     site:
       uses: cocreiamo/cocreiamo/.github/workflows/site.yml@<commit> # main
       with:
         rollback: ${{ inputs.rollback || false }}
         version: ${{ inputs.version || '' }}
       secrets: inherit
   ```

   The jobs that touch the live site read the bucket's name and its token from the Environment `publish`. Its variable reaches a called job by itself; its secrets only when the caller inherits secrets (observed on 2026-11-30: without it the publication found none), and a site repository holds no secret of its own to inherit. The inputs `environment`, `folder`, `headers` and `timeout-minutes` have defaults. The checks report as `check / check` and `site / site`.

9. **The caller declares no `concurrency`**: the groups are in the called workflow. A publication or a rollback that started is never cancelled and two of one site never run together; a pull request's superseded run is cancelled (`skills/verifying-hosted-first/SKILL.md`, rule 2). GitHub's documentation warns against the same group in the caller and the called workflow (https://docs.github.com/en/actions/reference/workflows-and-actions/reusable-workflows, read 2026-11-30). Not checked: a caller that adds a group.
10. **Only the default branch publishes or rolls back**: the token is in an Environment that only that branch enters, so a workflow a branch edits finds no token (`skills/verifying-hosted-first/SKILL.md`, rule 10). A pull request builds, tests, is checked and runs its Lighthouse budgets once; a push to the default branch only builds and publishes (what the pull request judged), so a release is a build of seconds and a publication. The tools are downloaded once and cached: the packages under the hash of the lock files, Lighthouse under the hash of the file that pins its version. The workflow is generated from `siteWorkflow` in `.github/pipeline/checks.cue`; its steps are the actions of `services/sites/`. A rollback is a run a person starts with `rollback` on (observed on 2026-11-30: back to the version before, then forward to one named, each seen on the live site). Enforcer: the Environment, written by the platform.

11. **A site with a status page says so.** The caller adds `status: true` to `with:` and gives the job `site` `permissions: { contents: read, id-token: write }`. After each publication the site's `status.toml` (`name`, `paths`, `expect`), or nothing for the defaults (the home page answers 200), is sent to the one monitor with a token of the run, which names the repository; no secret is involved. The monitor and its page at `status.<site>` are `services/status/` (ADR-0017 of `infrastructure/`).
12. **What is published comes out with an attestation.** A called job holds no more than its caller grants, so the caller gives the job `site` `permissions: { contents: read, id-token: write, attestations: write }` (also without a status page), and adds `attest: true` to `with:` to have the publishing job sign the build provenance (SLSA, `actions/attest-build-provenance`) of the site's archive and its bill of materials (SPDX from the lock file, `anchore/sbom-action`, attested with `actions/attest`); with `attest` off (the default) nothing is signed. Every caller in the monorepo turns it on (`releasedArtefactsCarryProvenanceAndBillOfMaterials`); Unverified: that GitHub gives artifact attestations to a private repository only on Enterprise Cloud, which would keep a private site from turning it on. Verify with `gh attestation verify`.
13. **The shared workflow and `services/sites/` are the first paved road**: what every site must meet (security headers, the declared Content-Security-Policy, accessibility to WCAG 2.2 AA) is met by default through them, and a readiness item they settle is labelled _paved road_ (`skills/writing-fitness-functions/SKILL.md`, rule 24). Enforcer: the reviewer's reading; not checked.

## Questions to answer before proposing

- Is this the site's own, or does `services/sites/` or the platform already hold it?
- Does `headers.json` declare the Content-Security-Policy, and does any page load from another host?
- Does the privacy page match what the pages collect?
- Is the caller pinned to a commit, with no step of its own?
- Is the caller exactly the one of rule 1, pinned to a commit, with no step of its own?
- Does anything touch the live site outside the Environment?
- Was a rollback tried after the change?

## Where the result goes

The repository of the site; what every site shares in `.github/workflows/site.yml` here and in the model of `services/sites/`; the bucket, the token and the names in `infrastructure/`.

The caller in the repository of the site; the called workflow in `.github/workflows/site.yml` here; the Environment and its token in `infrastructure/`.
