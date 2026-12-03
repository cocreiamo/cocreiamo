---
number: 16
title: Renovate runs in a workflow of ours, not as its vendor's application
status: accepted
date: 2026-11-30
decision-makers:
  - founder
links:
  - target: 10
    kind: amends
---

# Renovate runs in a workflow of ours, not as its vendor's application

## Context and Problem Statement

[ADR-0010](0010-updates-and-drift.md) chose Renovate as the application its
vendor hosts, because it worked from the first day with nothing to run, and
rejected running it ourselves because that needed an App and its key before
the bootstrap existed.

Three things changed. The bootstrap exists, and with it an App of the
organization whose key the pipeline hands to an Environment (R41). The
organization went from two repositories to nine in a day, and the vendor's
application proposed updates on two only: each new repository has to be
turned on by hand in the vendor's console, behind a sign-in of the founder.
Read on 2026-11-30: the application is installed on every repository and has
opened pull requests on two. And the principles ask that no third party be
given access to the organization when the same result is reached inside the
platforms already used.

Who runs the tool that proposes updates, so that a new repository is covered
by a line of code and not by a visit to a console?

## Decision Drivers

- No extra party
  ([principles](../../skills/infrastructure-principles/SKILL.md), rule 7).
- Little upkeep: adding a repository is a change of a file, reviewed like
  any other.
- No credential where a branch can read it.
- The runs cost nothing: the repository that runs them is public.

## Considered Options

- Renovate in a scheduled workflow of this repository, with the
  organization's App
- Renovate as the application hosted by its vendor (ADR-0010)
- The dependency updates native to the hosting platform

## Decision Outcome

Chosen option: "Renovate in a scheduled workflow of this repository",
because it removes a third party and a console, and its one cost, a key, is
already handled by the pipeline.

1. A workflow of this repository runs Renovate once a day and when a person
   starts it. The version of the tool and of its action are pinned, and
   proposed like every other.
2. It acts as the organization's App that already opens the agents' pull
   requests: its token lasts one run. The App's key is a secret of the
   Environment `updates`, which only the default branch enters, handed over
   by the pipeline.
3. The repositories it covers are a list in the workflow: the token of a
   run reaches those and no other, with the permissions to read and to
   propose and nothing more, and the tool works on what its token reaches.
   A repository is added with a word; one with no configuration of its own
   is skipped, never configured by the tool.
4. Its commits are made through the hosting platform's interface, so the
   platform signs them.
5. Everything else ADR-0010 decided still holds: updates are proposed and
   never applied, and nothing is merged without a person.
6. The two repositories the vendor's application covered moved to this
   workflow on 2026-11-30, when that application was removed from the
   organization at the founder's word, so that two tools never proposed
   the same update.

### Consequences

- Good: no third party reads or writes the repositories.
- Good: a new repository is covered by a pull request here.
- Bad: one more workflow of ours, and a daily run that can fail and must be
  seen: a failed scheduled run notifies its last committer only.
- Bad: the App that proposes updates can write every repository it is
  installed on, though a run's token is narrowed to the listed ones. Its
  key is where only this repository's default branch reads it; whoever can
  merge here can use it.

### Confirmation

- The first run opens pull requests on the repositories listed, as the
  App. The dependency dashboard is off (2026-12-03: the repository keeps no
  issues), and the token of a run asks for no right on issues.
- The Environment and its variable are in the unit `source-control`; the
  handover of the key is a line of `secrets/handovers`, checked by the test
  of requirement R41.

## Pros and Cons of the Options

### Renovate in a scheduled workflow of this repository

- Good: inside the platforms already used; covered repositories are code.
- Bad: a workflow and a key that are ours to keep.

### Renovate as the application hosted by its vendor

- Good: nothing to run.
- Bad: a third party with write access to every repository, and a console
  to visit for each new repository.

### The dependency updates native to the hosting platform

- Good: no application and no key.
- Bad: it does not read the tool versions pinned in `mise.toml` nor
  Terragrunt (from memory in ADR-0010; not verified since).

## More Information

This record supersedes point 3 of ADR-0010 and nothing else of it.
