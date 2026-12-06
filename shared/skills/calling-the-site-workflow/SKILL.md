---
name: calling-the-site-workflow
description: "Use when writing or changing the workflow of a site's repository, or the shared workflow it calls: the exact caller, where concurrency lives, and how only the default branch publishes or rolls back."
metadata:
  family: organization
  paths: ".github/workflows/site.yml, .github/workflows/ci.yml"
---

# Calling the workflow of a site

The repository of a site (`skills/keeping-a-site-repository/SKILL.md`) has one workflow, which calls two shared ones. What is written here is the caller and what the called workflow guarantees.

## Use this when

- Writing the workflow of a new site, or changing one.
- Changing `.github/workflows/site.yml` here, which every site calls.

## Rules

1. **The workflow of a site is this caller and nothing else**: `check` runs the repository's `mise run check` (the shared checks of names and comments, the licences, the scan for secrets), `site` builds, tests and publishes, pinned to a commit of this repository:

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

2. **The caller declares no `concurrency`**: the groups are in the called workflow. A publication or a rollback that started is never cancelled and two of one site never run together; a pull request's superseded run is cancelled (`skills/verifying-hosted-first/SKILL.md`, rule 2). GitHub's documentation warns against the same group in the caller and the called workflow (https://docs.github.com/en/actions/reference/workflows-and-actions/reusable-workflows, read 2026-11-30). Not checked: a caller that adds a group.
3. **Only the default branch publishes or rolls back**: the token is in an Environment that only that branch enters, so a workflow a branch edits finds no token (`skills/verifying-hosted-first/SKILL.md`, rule 10). A pull request builds, tests and is checked; what is published is the folder that was tested. A rollback is a run a person starts with `rollback` on (observed on 2026-11-30: back to the version before, then forward to one named, each seen on the live site). Enforcer: the Environment, written by the platform.

4. **A site with a status page says so.** The caller adds `status: true` to `with:` and gives the job `site` `permissions: { contents: read, id-token: write }`. After each publication the site's `status.toml` (`name`, `paths`, `expect`), or nothing for the defaults (the home page answers 200), is sent to the one monitor with a token of the run, which names the repository; no secret is involved. The monitor and its page at `status.<site>` are `services/status/` (ADR-0017 of `infrastructure/`).
5. **What is published comes out with an attestation.** A called job holds no more than its caller grants, so the caller gives the job `site` `permissions: { contents: read, id-token: write, attestations: write }` (also without a status page), and adds `attest: true` to `with:` to have the publishing job sign the build provenance (SLSA, `actions/attest-build-provenance`) of the site's archive; with `attest` off (the default) nothing is signed. Verify with `gh attestation verify`.

## Questions to answer before proposing

- Is the caller exactly the one of rule 1, pinned to a commit, with no step of its own?
- Does anything touch the live site outside the Environment?
- Was a rollback tried after the change?

## Where the result goes

The caller in the repository of the site; the called workflow in `.github/workflows/site.yml` here; the Environment and its token in `infrastructure/`.
