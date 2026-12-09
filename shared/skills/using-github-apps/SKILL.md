---
name: using-github-apps
description: "Use when deciding whether a job needs a GitHub App of its own or can use one that exists, which permissions an App holds, where its key lives, how its token is narrowed per job, or how an App is named."
metadata:
  family: technology
  paths: ".github/workflows/**, **/apps/**"
---

# Using GitHub Apps

When an identity becomes a GitHub App of its own, and what it holds. The rules were decided in the platform repository `infrastructure/`; the token a job presents to other services is `skills/using-github-job-tokens/SKILL.md`.

## Use this when

- A workflow needs to act on GitHub with more than its own token can do.
- Someone proposes a new App, or more permissions for an App that exists.
- A rule must let one identity through and stop the others.

## Rules

1. **An App is a boundary of trust, not a bag of permissions.** Every job asks its token only for what it uses: `permission-<name>` and `repositories` of `actions/create-github-app-token`. A token is narrowed per job, so splitting Apps one per permission adds keys to keep and nothing a narrowed token does not already give.
2. **A new App only when one of these holds.** (a) A rule must name it: a ruleset lets through identities, never permissions (who may move a protected branch, create a tag, be the expected source of a required status); whoever holds that App's key passes the rule, so the App does nothing else. (b) Its key lives somewhere else: an App's whole power is wherever its key is, and a key read from any branch, or by a tool that writes its own workflows, must not be the key of an App that moves what is released. (c) Its acts must read as someone else's: a commit, review or status names the App, and an AI agent's work says so. (d) It is installed on other repositories: an installation is chosen per App, and only a person's sign-in changes it. Otherwise the job uses an App that exists, with a narrowed token.
3. **Least privilege on the App too.** It holds the union of what its jobs ask, and no more: `administration` and `workflows` only when a job needs them. An App that holds either has its key only where nothing but the default branch reaches it, with no exception.
4. **The key lives where only the default branch reaches it:** an Environment entered only from the default branch, handed over by the pipeline. Not a secret of the organization or of a repository, which a workflow of any branch reads.
5. **Name it `<organization>-<what it does>`.** App names are unique across all of GitHub; the prefix makes ours unmistakable and free to take. The rest says the capability, not the tool that uses it today.
6. **Create it by hand, declared.** An App and its key are made in the browser, from a manifest where possible; the key goes straight into the secrets command without being shown, and the App is listed in the register of things configured by hand.
7. **A tool run with an installation token is told that it is one.** An installation token is for the App, not for a user, and `GET /user` does not answer for it; a tool that signs in as a user calls it first and gets 401. Read the documentation of each tool for its app mode before the tool is used in glue: `github-backup` needs `--as-app` with an installation token passed by `-t` (it then lists the repositories the installation reaches, private ones included), refuses `--token-from-gh` and `-t`/`-f` together with `--app-id` (which implies `--as-app`), and does not refresh a token passed with `-t` (1 hour; for a longer run give `--app-id` and `--app-private-key`, which makes it refresh them; `openssl` must be on the `PATH`). Observed 2026-12-09: without `--as-app` the call failed with 401. The page of GitHub does not say which endpoints refuse an installation token ("Some REST API endpoints do not accept installation access tokens"; check each endpoint): Unverified: that `GET /user` is among them.
8. **A token is narrowed at creation, never beyond what the tool's own documentation lists.** The `repositories` and `permissions` of the request narrow it (up to 500 repositories; omitted, it holds every permission of the App); it cannot hold a permission the App lacks, and it expires after 1 hour. A token narrowed below what a tool needs fails on a private repository and not on a public one (`skills/using-renovate/SKILL.md`, rule 10).
9. **An App's installation token can sign in to the registry but cannot push a package of the organization** (`skills/using-github-repositories/SKILL.md`, rule 5).

## Questions to answer before proposing

- Which rule must tell this identity apart, if any?
- Where will the key be read, and from which branches?
- Could a narrowed token of an App that exists do the job?
- Does the tool's documentation name an app mode, and the permissions it needs?

## Where the result goes

The App and its installation in the units of `infrastructure/`, asked for with a work record for it; its key as an Environment secret; what is made by hand in its register of things configured by hand.

## Sources

- https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/authenticating-as-a-github-app-installation: what an installation token can do, its expiry, narrowing by repositories and permissions. Read 2026-12-09, version none (hosted service).
- https://docs.github.com/en/rest/apps/apps: the endpoints of Apps, the JWT-only ones and the creation of an installation token. Read 2026-12-09, version none (hosted service).
- https://github.com/josegonzalez/python-github-backup: the authentication options and the section on GitHub Apps. Read 2026-12-09, github-backup version 0.69.1 (latest release of 2026-11-27).
- https://docs.renovatebot.com/modules/platform/github/: the permissions of the App that runs Renovate. Read 2026-12-09, Renovate version 45.6.3 pinned (the page documents 45.24.5).
