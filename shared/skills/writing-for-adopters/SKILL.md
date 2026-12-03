---
name: writing-for-adopters
description: "Use when writing or releasing documentation meant for someone who adopts a product: the start guide and the README, kept in step with each release."
metadata:
  family: organization
  paths: "README.md, docs/start/**"
---

# Writing for adopters

Release 0.0.1 of a product shipped with a stale README and no start guide, because no skill covered documenting for the person who adopts (learning `2026-11-28-writing-for-adopters`).

## Use this when

- Writing or changing the README or the start guide of a product.
- Preparing a release.

## Rules

1. **Documentation for adopters has a start guide and a README that the adopter's trial runs** (`skills/running-tests/SKILL.md`, rule 12); each release updates both.
2. **The start guide is commands the trial can run, in order, from a clean machine,** with what each prints; a step that cannot be run is not a step.
3. **The README says what it is, what it is not, the supported versions and where the guide is,** and nothing a release has made false.

## Questions to answer before proposing

- Did the adopter's trial run these commands on this release?

## Where the result goes

The README and the start guide of the product repository.
