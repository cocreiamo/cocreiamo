---
number: 19
title: The merge settings of the repositories are read through GraphQL and set by the apply, from one file
status: accepted
date: 2026-12-02
decision-makers:
  - founder
---

# The merge settings of the repositories are read through GraphQL and set by the apply, from one file

## Context and Problem Statement

How a repository merges pull requests (the methods allowed, auto-merge, the
deletion of a merged branch, the titles and messages of merge commits) is
configured by hand, because the provider reads it through REST, where the
platform shows it only to a caller that can write the repository (GAP-007).
The identity that plans only reads, and runs the code of branches nobody has
reviewed yet; giving it write access to every repository to read a few
settings would let that code write anywhere.

Verified on 2026-12-02 with the identity that plans: REST returns every
merge setting of the product's repository as null; GraphQL returns each with
its true value, the same as an owner reads.

How are the merge settings kept as code without giving the plan the right
to write?

## Decision Drivers

- The plan only reads (ADR-0006).
- What is configured is declared in this folder of the monorepo and applied by the
  pipeline, not by hand.
- Adopt before building; what is built is small.

## Considered Options

- One file of merge settings, read through GraphQL by the plan and set
  through REST by the apply
- The provider's repository resource, with the identity that plans given
  write access
- The provider's repository resource, ignoring the merge settings
- By hand, recorded in `configured-by-hand.yaml`

## Decision Outcome

Chosen: one file, `repositories.json`, read through GraphQL and set by the
apply.

- It holds, for each repository of the platform it names, the settings
  under the names the platform's REST interface takes. A repository of a
  tenant is not named in it, since the file is public.
- Every plan and drift check reads those settings through GraphQL with the
  identity that plans and lists in the public summary each one that differs;
  a difference is a change, like a unit's, and does not fail the plan.
- The apply, with the identity that applies, entered only from the default
  branch and after approval, sets through REST the settings of each
  repository that differs, from the same commit.

Requirement R49.

### Consequences

- Good: the merge settings are declared, reviewed and applied by the
  pipeline; the plan stays read-only.
- Good: a change made by hand shows as drift and is undone by the next
  apply, unless written in the file.
- Bad: the read, the comparison and the write are ours to keep, a small
  amount, until the provider reads them through GraphQL.
- The other settings of a repository stay configured by hand: the
  provider's resource sends the merge settings at every change.

### Confirmation

The test `test_merge_settings_as_code`, and the section "Merge settings" of
every plan's summary.

## Pros and Cons of the Options

### One file, read through GraphQL, set by the apply

- Good: no new permission; applied by the pipeline.
- Bad: written by us.

### The provider's resource, with a plan that can write

- Good: nothing to build.
- Bad: the code of an unreviewed branch could write to every repository.

### The provider's resource, ignoring the merge settings

- Good: nothing to build.
- Bad: at the next change of a repository the provider sends the merge
  settings it read as off, and turns them off.

### By hand

- Good: nothing to build.
- Bad: not declared, and a change is seen by nobody.

## More Information

GAP-007; the platform documents the REST behaviour in "Get a repository".
