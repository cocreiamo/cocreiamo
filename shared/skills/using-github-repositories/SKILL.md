---
name: using-github-repositories
description: "Use when creating a GitHub repository, making one public, publishing a package from it or turning on its Pages: what publication exposes, how packages get their visibility and access, and what is filled or allowed only later."
metadata:
  family: technology
  paths: ".github/workflows/**, **/*.tf"
---

# GitHub repositories, packages and Pages

How repositories and what hangs from them behave, each rule with how it is known. Where a rule gives no day, the day was 2026-11-29 or 2026-11-30 and was not recorded. Workflows are `skills/using-github-actions/SKILL.md`.

## Use this when

- Creating a repository, from a template or not, or making one public, or its rulesets.
- Publishing a container package, or turning on Pages.
- Forking an upstream project, or moving a branch from a workflow.

## Rules

1. **Making a repository public publishes every commit reachable from any ref**, the head refs of closed pull requests included, which a rewrite of the default branch does not remove. To publish with a clean history we deleted the repository and created it again with one commit (done on 2026-11-30). Unverified: that the refs of pull requests survive a rewrite was not checked against the vendor's documentation.
2. **A new container package of the organization is public from its creation**, by the organization's default, so what is pushed as a new package is public at once. Observed on 2026-11-29 and 2026-11-30. The first reading, of 2026-11-29 on the settings page, said a new package is private; it was corrected on 2026-11-30 after two mirrored packages were public from their creation (a decision of the founder of 2026-11-28 sets the default). The vendor's page read on 2026-12-09 says the opposite, that a first publish is private to the person, and lists the owner setting Settings > Packages > Package Creation without giving its default; our observation stands, so look at the package after its first push.
3. **No interface changes the visibility of a GitHub package by API.** Observed on 2026-11-29 and 2026-11-30; the vendor's page of 2026-12-09 describes only the package's settings page.
4. **Which repository's workflows may read or write a GitHub package is a role set on the package's page, and can be set only once the package exists**, so the first push comes before the access. Observed on 2026-11-29 and 2026-11-30.
5. **An App's installation token can sign in to the registry but cannot push a package of the organization.** Observed on 2026-11-29 ([learning](../../../architecture/learnings/2026-11-29-an-app-token-cannot-write-an-organization-package.md) of `infrastructure/`).
6. **A repository created from a template is filled asynchronously**: a clone made at once was empty, so wait for the first commit before working on it. Observed; the vendor's pages read on 2026-12-09 do not state it.
7. **An organization cannot fork its own repository into itself.** Observed on 2026-11-29.
8. **Pages are turned on by API with `POST /repos/{owner}/{repo}/pages` and the source branch.** Observed on 2026-11-30.
9. **`PUT /repos/{owner}/{repo}/pages` with `https_enforced=true` works once the certificate of a custom domain is approved.** Observed on 2026-11-30; the vendor's reference of 2026-12-09 states no condition.
10. **Create and update a ruleset through the REST interface from a JSON file**, not a settings page: `gh api --method POST repos/<owner>/<repo>/rulesets --input <ruleset>.json`. Observed on 2026-11-27 on github.com.
11. **Fork with the command line and update with `gh repo sync`.** Not: expecting a fork to be small, because it copies all branches and tags; or workflows to run in it, because they are disabled by default.
12. **A shallow clone of a submodule fetches only the default branch**: fetch the release tag explicitly.
13. **A commit made through the API by a workflow is signed by GitHub**, which satisfies a signed-commits rule; to move a branch, `gh api --method PATCH repos/<owner>/<repo>/git/refs/heads/<branch>`.
14. **The right to write a released package belongs to a repository with one branch that only copies a digest**: the product sends it an event from an Environment that only its default branch enters, and the credentials reach that Environment from the platform's pipeline, never from a person (the pattern of rule 10 of `skills/verifying-hosted-first/SKILL.md`). Observed on 2026-11-29 (infrastructure ADR 0013, requirement R41 there).

## Questions to answer before proposing

- Before a repository becomes public: what does every ref hold, not only the default branch?
- Is the package meant to be public, and who sets its access once it exists?
- Is the step after a creation waiting for what the platform fills later (a template, a certificate)?

## Where the result goes

Repositories and their settings in units of `infrastructure/`, asked for with a work record for it (`agents/platform.md`); what is set by hand, such as the access of a package, in the register of things configured by hand of that repository.

## Sources

- https://docs.github.com/en/packages/learn-github-packages/configuring-a-packages-access-control-and-visibility: default visibility of a first publish, access roles, change of visibility on the settings page. Read 2026-12-09, GitHub version none (hosted service).
- https://docs.github.com/en/rest/pages/pages: create and update of a Pages site, https_enforced. Read 2026-12-09, GitHub version none (hosted service).
- https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/managing-repository-settings/setting-repository-visibility: effects of making a repository public; pull request refs are not covered. Read 2026-12-09, GitHub version none (hosted service).
- https://docs.github.com/en/rest/repos/rules#create-a-repository-ruleset: ruleset creation by REST and the kinds of bypass actor. Read 2026-12-09, GitHub version none (hosted service).
- https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-repository-from-a-template: a template starts with one commit, a fork copies the history. Read 2026-12-09, GitHub version none (hosted service).
