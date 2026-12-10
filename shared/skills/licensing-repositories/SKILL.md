---
name: licensing-repositories
description: "Use when creating a repository of the organization or choosing its licence: the default and how a repository departs from it."
metadata:
  family: organization
  paths: "LICENSE, LICENSES/**, REUSE.toml"
---

# Licensing repositories

The default licence of the organization's repositories, so that nobody chooses one by habit.

Not yet enforced: rule 1 is read by the agent until the check exists (work record `work/2026-12-10-a-check-fails-a-licence-that-is-not-the-default.md`).

## Use this when

- Creating a repository, or adding a licence file to one.
- A repository wants a licence other than the default.

## Rules

1. **The default licence of a new repository is AGPL-3.0-only**, unless that repository says otherwise in its own licence files (`LICENSE`, `LICENSES/`, `REUSE.toml`). Example: a new repository carries the AGPL-3.0-only text and the REUSE declaration. Not: a licence copied from another project without a decision. Source: the copilot, 2026-11-29, to be reviewed by the founder. Enforcer: `reuse lint`; not checked: which licence a repository should have.
2. **A text with legal or public effect is merged only after the founder has confirmed the summary given in the chat** (`skills/recording-decisions/SKILL.md`, rule 8), so a departure from the default or a new licence text waits for that confirmation.

## Questions to answer before proposing

- Does the repository state its own licence, and is it the default?
- Has the founder confirmed, in the chat, the summary of a departure from it?

## Where the result goes

The licence files and the REUSE declaration of the repository.
