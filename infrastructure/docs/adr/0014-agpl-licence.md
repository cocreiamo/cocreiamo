---
number: 14
title: AGPL-3.0-only, the licence of the organization, replaces Apache-2.0
status: accepted
date: 2026-11-30
decision-makers:
  - founder
links:
  - target: 1
    kind: supersedes
---

# AGPL-3.0-only, the licence of the organization, replaces Apache-2.0

## Context and Problem Statement

[ADR-0001](0001-licence.md) published this repository under Apache-2.0,
because that is the usual licence of infrastructure code, and left it
different from the product's. Since then the organization has stated a
default licence for its repositories, AGPL-3.0-only, in its shared
repository, and the repositories created after it use the default. This one
is the exception, with no reason of its own left: a reader, and an agent
that works across the repositories, must remember which licence applies
where.

Under which licence is this repository published from now on?

## Decision Drivers

- The repositories of the organization should work the same way.
- A licence text is taken from its source, never written or copied by hand.
- What was adopted from others keeps the licence its authors gave it.
- Every file must be traceable to a licence and a copyright holder.

## Considered Options

- AGPL-3.0-only, the default of the organization
- Keep Apache-2.0

## Decision Outcome

Chosen option: "AGPL-3.0-only, the default of the organization", because
one licence across the repositories is simpler to state, to check and to
explain than an exception, and the founder asked for it.

1. From this record on, the repository is licensed under the GNU Affero
   General Public License, version 3 only, with no added exception.
2. The text is the one of the SPDX licence list, downloaded with the REUSE
   tool (`reuse download AGPL-3.0-only`); `LICENSE` is a copy of it.
3. The texts adapted from other projects keep Apache-2.0, as their authors
   licensed them, and the Contributor Covenant keeps its own; their
   annotations in `REUSE.toml` do not change, and the text of Apache-2.0
   stays in `LICENSES/` for them.
4. Everything else ADR-0001 decided still holds: licence information on
   every file by the REUSE specification, the organization's contributor
   agreement, no grant of the trademark.

### Consequences

- Good, because the organization has one licence, and this repository no
  longer overrides the default.
- Good, because the contributor agreement, which ADR-0001 judged not
  strictly needed here, now has the purpose it has elsewhere.
- Bad, because whoever reuses this code for their own infrastructure, and
  offers what it runs to others over a network, must publish their changes;
  Apache-2.0 asked nothing of them.
- Neutral, because what was published before this record stays available
  under Apache-2.0 to whoever received it: a licence already granted is not
  withdrawn.
- Neutral, because the copyright of everything Cocreiamo wrote here belongs
  to one holder, so no contributor has to agree to the change.

### Confirmation

`mise run licenses:check` runs `reuse lint`; the test
`test_every_file_licensed` verifies requirement R3. The annotation for
everything Cocreiamo writes names AGPL-3.0-only.

## Pros and Cons of the Options

### AGPL-3.0-only, the default of the organization

- Good, because it is the default the shared repository states.
- Bad, because it is less usual for infrastructure code than Apache-2.0.

### Keep Apache-2.0

- Good, because nothing changes, and reuse stays unconditional.
- Bad, because the repository stays an exception to remember.

## More Information

This record supersedes the choice of licence of ADR-0001 and nothing else
of it.
