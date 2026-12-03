---
number: 18
title: Each GitHub App is described by a manifest in this repository, and a check fails when the App differs from it
status: accepted
date: 2026-12-01
decision-makers:
  - founder
---

# Each GitHub App is described by a manifest in this repository, and a check fails when the App differs from it

## Context and Problem Statement

The organization's GitHub Apps carry the trust of its automation: what each
may write, and where. They are configured by hand (`configured-by-hand.yaml`),
because the source-control platform has no interface to change an App's
name, description, permissions or events, and the provider this repository
uses cannot manage them (issue 509 of the provider, open since 2020 and
blocked on the platform). A permission added by hand, or one never
accepted on an installation, is seen only by whoever looks.

How are the Apps kept as code when they cannot be changed by code?

## Decision Drivers

- Everything that grants trust is reviewable in this repository.
- No credential with an owner's whole power is stored anywhere.
- Adopt before building; what is built is small.
- An App's key stays in the Environment it was handed to (skill
  [infrastructure-github-apps](../../skills/infrastructure-github-apps/SKILL.md)).

## Considered Options

- A manifest per App in this repository, and a check that compares it with
  the App
- An unofficial provider that manages installations
- A browser driven through the platform's settings pages
- Keeping the Apps only in `configured-by-hand.yaml`

## Decision Outcome

Chosen: a manifest per App, and a check.

- Each App has a file in `apps/`, in the platform's own manifest format:
  name, description, whether it is public, its permissions and its events.
  It is the source of what the App is.
- A new App is created from its file through the platform's manifest flow,
  which a person confirms with one click (`docs/runbooks/`).
- A change of an App is made first in its file, by pull request, then by
  hand on the platform, then accepted on its installations.
- The plan and the drift check read every App and its installations with
  the identity the plan already has, and fail when an App, or what an
  installation was granted, differs from its file, in either direction. No
  App's key is used to read it.
- Which repositories an installation reaches stays configured by hand: only
  a person's token may change it.

Searched on 2026-12-01: no tool, official or not, changes an existing App
on the platform's public service; the one unofficial provider found works
only for enterprise accounts.

Requirement R48.

### Consequences

- Good: every permission of every App is in a reviewed file, and a change
  made by hand without its file, or not accepted, fails a check.
- Good: no new credential.
- Bad: a change still takes a person's hands on the platform, after the
  pull request.
- Bad: the check and the files are ours to keep, a small amount.

### Confirmation

The check of R48 in the plan and in the drift check.

## Pros and Cons of the Options

### A manifest per App and a check

- Good: in the platform's own format; nothing new to trust.
- Bad: detects, does not correct.

### An unofficial provider that manages installations

- Good: accepts new permissions and sets repositories without a person.
- Bad: works only for enterprise accounts; cannot create an App or change
  its permissions.

### A browser driven through the settings pages

- Good: could change everything.
- Bad: needs an owner's session stored where the pipeline runs, a
  credential with the account's whole power; breaks when a page changes;
  may break the platform's terms.

### Only `configured-by-hand.yaml`

- Good: nothing to build.
- Bad: what an App may do is not in a file, and nobody is told when it
  changes.

## More Information

Issue 509 of the provider integrations/terraform-provider-github.
