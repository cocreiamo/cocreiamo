---
number: 13
title: A released image is published by a repository that does nothing else
status: accepted
accepted: 2026-12-03
date: 2026-11-29
decision-makers:
  - founder
---

# A released image is published by a repository that does nothing else

## Context and Problem Statement

A product builds its container images in its own repository and publishes
them to the organization's registry. On this platform a workflow file is
read from the ref that runs it: any branch of a repository can carry its own
workflow and ask for the permission to write packages. So whoever can push a
branch to the product's repository can publish an image under the released
name, without the tests, the review or the default branch being involved.
The rules of the protected branches do not reach this: they govern what
enters a branch, not what a workflow of any branch may write elsewhere.

How is a released image published so that only what was tested on the
default branch can carry the released name, and a released tag never
changes?

## Decision Drivers

- No credential that outlives a run is stored anywhere a branch can read
  ([principles](../../skills/infrastructure-principles/SKILL.md)).
- What decides who may publish is a setting of the platform, not a
  convention a workflow is trusted to follow.
- Adopt what the platform offers before writing anything; what we write
  stays short enough to be read in one sitting.
- A released tag is immutable: a consumer that pinned it never receives
  something else.
- The product keeps building and testing in its own repository, with no
  second pipeline to maintain.

## Considered Options

- A repository that only copies, started by an event the product may send
  from its default branch
- The token of an App, held in an Environment restricted to the default
  branch
- A personal token, held in the same Environment
- Leave the product's workflows able to write the released package, and
  check afterwards

## Decision Outcome

Chosen option: "A repository that only copies", because it is the only one
in which the right to write the released package belongs to something no
branch of the product can change, and it stores no credential at all.

The product pushes what it builds to a name of candidates in the registry, which
its workflows may write. The released package grants the role of writer for
workflows to one repository, `publish`, and the role of reader to the
product. `publish` holds one workflow, which starts only on a dispatch event
and copies an image, named by digest, from a name of candidates to a released tag.
The event is sent with the token of the organization's promotion App, whose
key is a secret of the Environment `promote` of the product, and that
Environment accepts the default branch alone. `publish` has one branch:
a rule of the organization refuses the creation of any other, so its
workflow file exists in one version, changed through a pull request from a
fork and the checks of the default branch.

The workflow refuses what it must not do rather than trusting its caller:

- the source is a digest under the organization's registry, never a tag;
- the pair of name of candidates and released package is listed in a file of
  `publish`, so one product cannot publish under the name of another;
- a tag that does not exist is written, and read back; a tag that already
  holds the same digest is left alone; a tag that holds anything else, or
  that cannot be read, is refused.

### Consequences

- Good: a branch of the product can no longer write the released package;
  the most it can do is write to its name of candidates, which nobody consumes.
- Good: nothing stored: the copy uses the token of its own run.
- Good: a released tag cannot be moved by the path that publishes.
- Bad: one more repository, with one workflow and one script that are ours
  to maintain.
- Bad: the role of each repository on each released package is set on the
  package's page, by hand; it is declared in `configured-by-hand.yaml`
  until the platform's provider describes it.
- Bad: the packages that mirror an upstream image stay writable by the
  product's workflows. A branch could replace one; what consumes them pins
  a digest, so this is a limit of availability and not of integrity.
- Neutral: whoever administers the organization can still write any
  package. The design removes the path through a branch, not the
  administrator.

### Confirmation

- The rule that `publish` has one branch, and that the Environment
  `promote` accepts the default branch alone, are tests of the unit that
  declares them.
- The copy is rehearsed on throwaway packages before the product depends on
  it: a tag absent, equal and different, the first version of a package
  that does not exist yet, and the digest equal before and after.
- After the change, a workflow of a branch of the product that tries to
  write the released package is seen refused.

## Pros and Cons of the Options

### A repository that only copies

- Good: the right to publish is a role on the package, held by a repository
  with one branch.
- Good: no stored credential.
- Bad: a repository, a workflow and a script to maintain.

### The token of an App, held in an Environment restricted to the default branch

- Good: no second repository; the platform's own mechanism for a secret
  only one branch may read.
- Bad: it does not work. The registry accepts the sign-in of an App's
  installation token and refuses its push to a package of the organization,
  whatever the package grants
  ([learning](../../../architecture/learnings/2026-11-29-an-app-token-cannot-write-an-organization-package.md)).

### A personal token, held in the same Environment

- Good: it works, and it is what the platform's documents name.
- Bad: a credential of a person, long-lived, with the reach of that person
  over every package, stored where a mistake in one setting exposes it.

### Leave the product's workflows able to write, and check afterwards

- Good: nothing to build.
- Bad: a check after the fact reports a released image that was already
  replaced; a consumer may have pulled it by then.

## More Information

Seen on 2026-11-30: a release of the product was published through
`publish`, with the same digest in the name of candidates and under the
released tag. After it the product was left the role of reader on the
released package, and the secret of the organization that held the key of
the promotion App was deleted; the key reaches the Environment `promote`
from the pipeline.

The trial that ruled out the App's token and showed which setting governs a
workflow's token is the learning linked above. The rules of the branch that
integrates a product's work, and the Environment `promote`, are in the unit
`source-control`.
