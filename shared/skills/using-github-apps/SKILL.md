---
name: using-github-apps
description: "Use when deciding whether a job needs a GitHub App of its own or can use one that exists, which permissions an App holds, where its key lives, how its token is narrowed per job, or how an App is named."
metadata:
  family: technology
  paths: ".github/workflows/**, **/apps/**"
---

# Using GitHub Apps

When an identity becomes a GitHub App of its own, and what it holds. The rules were decided in the platform repository `cocreiamo/infrastructure`; the token a job presents to other services is `skills/using-github-job-tokens/SKILL.md`.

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
7. **An App's installation token can sign in to the registry but cannot push a package of the organization** (`skills/using-github-repositories/SKILL.md`, rule 5).

## Questions to answer before proposing

- Which rule must tell this identity apart, if any?
- Where will the key be read, and from which branches?
- Could a narrowed token of an App that exists do the job?

## Where the result goes

The App and its installation in the units of `cocreiamo/infrastructure`, asked for with an issue there; its key as an Environment secret; what is made by hand in its register of things configured by hand.
