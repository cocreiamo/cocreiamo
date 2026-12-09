---
name: keeping-a-site-repository
description: "Use when creating or changing the repository of a client's static site: what it holds and what it does not, the workflow it calls, and what it asks of the platform."
metadata:
  family: organization
  paths: "headers.json, .github/workflows/site.yml"
---

# The repository of a site

A site is one repository that builds static pages and publishes them through `services/sites/`, which serves every site. Such repositories are all alike, so what they share is written once, outside them.

## Use this when

- Creating the repository of a site, or changing its workflow, headers, licences or tests.
- Changing `.github/workflows/site.yml` here, which every site calls.

## Rules

1. **Its name is `<client>-www` and it is public by default**; a client may ask for a private one, whose paid minutes are weighed as in `skills/verifying-hosted-first/SKILL.md`, rule 5. Enforcer: the class `repository` of `naming.toml`, with `--live`; not checked: the suffix, which that class does not state.
2. **It holds only what is the site's own**: the pages and their build (`package.json` with the scripts `build` and `test`, its lock file, `.node-version`); `headers.json`, the headers the site adds to the common ones, which is where its Content-Security-Policy is declared; its tests; `mise.toml`, whose task `check` runs the shared checks; licence information (rule 3); the shared standards as the submodule `shared/`, pinned to a commit; an `AGENTS.md` that routes to them; one workflow, the caller of rule 6.
3. **Licence information follows REUSE**: the code that builds and tests the site is under the organization's default (`skills/licensing-repositories/SKILL.md`, rule 1); the texts, the images and the marks are not licensed for reuse, `LicenseRef-AllRightsReserved`, with that text in `LICENSES/`; `REUSE.toml` says which file is which. Enforcer: `reuse lint`; not checked: that a text or an image is not left under the default.
4. **It holds no requirements model of its own.** What every site must meet (security headers on every response, a declared Content-Security-Policy, nothing loaded from a third-party host, a privacy page that matches what the pages collect) is written once, in the model of `services/sites/`, and each site inherits its verification through the reusable workflow; a model in each site would be as many copies to keep aligned. Its own tests cover what is its own. Source: [decision](../../../architecture/decisions/2026-11-30-a-site-repository-holds-no-model-of-its-own.md). Enforcer: the step of the reusable workflow that runs the check of `services/sites/` on the built site; not checked: the privacy page, which each site tests itself.
5. **It asks the platform and creates nothing**: its bucket, the token that writes that bucket alone and its name on the network are requested with a work record for `infrastructure/` (`agents/platform.md`), which also writes in the Environment `publish` the variable and the three secrets the called workflow reads.
6. **Its workflow is the caller of `skills/calling-the-site-workflow/SKILL.md`, and nothing else**: that skill holds the caller, why it declares no `concurrency`, and how only the default branch publishes or rolls back.
7. **No repository of its own is needed for its status page**: the site sends its `status.toml` to the one monitor, `services/status/`, which serves the page at `status.<the site's name>` (`skills/calling-the-site-workflow/SKILL.md`, rule 4; decision [`status-portal-and-no-backstage`](../../../architecture/decisions/2026-12-03-status-portal-and-no-backstage.md), which replaces Upptime).
8. **The shared workflow and `services/sites/` are the first paved road**: what every site must meet (security headers, the declared Content-Security-Policy, accessibility to WCAG 2.2 AA) is met by default through them, and a readiness item they settle is labelled _paved road_ (`skills/writing-fitness-functions/SKILL.md`, rule 20). Enforcer: the reviewer's reading; not checked.

## Questions to answer before proposing

- Is this the site's own, or does `services/sites/` or the platform already hold it?
- Does `headers.json` declare the Content-Security-Policy, and does any page load from another host?
- Does the privacy page match what the pages collect?
- Is the caller pinned to a commit, with no step of its own?

## Where the result goes

The repository of the site; what every site shares in `.github/workflows/site.yml` here and in the model of `services/sites/`; the bucket, the token and the names in `infrastructure/`.
