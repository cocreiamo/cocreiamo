---
name: licensing-repositories
description: "Use when creating a repository of the organization or choosing its licence: the default and how a repository departs from it."
metadata:
  family: organization
  paths: "LICENSE, LICENSES/**, REUSE.toml"
---

# Licensing repositories

The default licence of the organization's repositories, so that nobody chooses one by habit.

Enforced: `mise run licenses:check-default` (requirement `aRepositoryLicenceThatIsNotTheDefaultDeclaresItsDeparture`) fails a `REUSE.toml` whose aggregate annotation names a licence other than AGPL-3.0-or-later and carries no comment line `# Departs from AGPL-3.0-or-later: <reason>`; `reuse lint` checks that every file is licensed. The default of a new repository is AGPL-3.0-or-later (decision 2026-12-10-the-default-licence-is-agpl-or-later). Not checked: which licence a repository should have, and that the reason is true.

## Use this when

- Creating a repository, or adding a licence file to one.
- A repository wants a licence other than the default.

## Rules

1. **A folder that departs from the default says so in its own `REUSE.toml`**, with the line `# Departs from AGPL-3.0-or-later: <reason>` and the licence text in `LICENSES/`; the reason says who will include or reuse the folder and why the default does not suit them. Example: `releases/` is Apache-2.0 because its tools and actions are included by others in their own projects, so they need a permissive licence. Not: a different licence copied from another project without a reason.
2. **A text with legal or public effect is merged only after the founder has confirmed the summary given in the chat** (`skills/recording-decisions/SKILL.md`, rule 8), so a departure from the default or a new licence text waits for that confirmation.
3. **A file adopted from another project keeps its upstream licence**, as an `override` annotation naming the upstream authors; it is not a departure of the repository, and the repository's own annotation stays the default.

## Questions to answer before proposing

- Does the repository state its own licence, and is it the default?
- Has the founder confirmed, in the chat, the summary of a departure from it?

## Where the result goes

The licence files and the REUSE declaration of the repository.
