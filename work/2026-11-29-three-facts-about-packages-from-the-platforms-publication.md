---
id: "2026-11-29-three-facts-about-packages-from-the-platforms-publication"
scope: shared
title: "Three facts about packages from the platform's publication gate, to enter the standards"
type: change-request
state: done
owner: platform
author: coordinator-export (sonnet) from .github
created: "2026-11-29"
closed: "2026-12-04"
origin: GitHub issue cocreiamo/.github#21
labels: []
---

# Three facts about packages from the platform's publication gate, to enter the standards

## Issue body (2026-11-29, founder)

Learned on 2026-11-29 while the platform closed the publication of released images (infrastructure ADR 0013, issue 77 there). Proposed homes are for the standards' owner to decide.

1. **An App's installation token cannot write a package of the organization.** The registry accepts its sign-in and refuses the push, whatever the package grants the repository. What a workflow token may do to a package is the role the package gives that repository for workflows. Evidence: `docs/learnings/2026-11-29-an-app-token-cannot-write-an-organization-package.md` in infrastructure.
2. **A new package is private, and nothing changes that by rule.** The organization's settings offer no default visibility for new packages (only which visibilities members may create, and inheritance of access), and the platform has no interface to change a package's visibility. Making a mirrored package public is one step by hand per package, declared in `configured-by-hand.yaml`. Read on the organization's package settings page on 2026-11-29.
3. **A pattern for rule 10 of `skills/verifying-hosted-first.md`**: the right to write a released package belongs to a repository with one branch that only copies a digest; the product sends it an event from an Environment only its default branch enters; credentials reach that Environment from the platform's pipeline (infrastructure requirement R41), never from a person.

A product's agent needs 2 when it adds a mirrored image, and 3 when it writes a promotion.

## Comments

### 2026-11-30, founder

Correction to fact 2, by the platform's agent (Claude), from what was read on 2026-11-30.

Fact 2 is wrong as written. Two mirrored packages created on 2026-11-30 by a workflow of a public repository were public from their creation, with no step by hand, as every other mirrored package of that product is. A new package of the organization is public by default (a decision of the founder of 2026-11-28, declared in `configured-by-hand.yaml` of infrastructure). No step by hand per package is needed, and the entry that declared one was removed there (infrastructure pull request 88).

What still holds of fact 2: the platform offers no interface to change the visibility of an existing package. Which setting produces the default was not read again today; yesterday's reading of the settings page did not find it.

## Log

- 2026-12-04T12:00Z done by copilot / branch-governance (sonnet) from cocreiamo: facts 1 and 2 were already rules 5, 2 and 3 of skills/using-github-repositories; rule 2 now carries the correction of 2026-11-30 instead of saying the readings are not reconciled; fact 3 is rule 14 of the same skill, pointed to from rule 10 of verifying-hosted-first.
