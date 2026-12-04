---
id: "2026-12-03-the-agpl-of-the-core-may-reach-ee"
title: "The AGPL of the core may reach the ee/ modules"
type: risk
state: open
owner: founder
created: "2026-12-03"
links:
  - "decisions/2026-12-03-the-ee-boundary-is-enforced-by-a-check.md"
  - "work/2026-12-03-anima-checks-that-the-core-never-imports-ee-after-the-freeze.md"
---

# The AGPL of the core may reach the ee/ modules

## Risk

The modules of ee/ are meant to be adapters outside the ports, so that the AGPL of the core does not reach them. Ports and adapters make that separation possible but do not guarantee it ([record](../decisions/2026-12-03-the-ee-boundary-is-enforced-by-a-check.md)): without a check the boundary can be crossed by one import. The risk is to recipients of the code and to the clarity of the commercial offer. This is not legal advice; the commercial contract is checked case by case.

## Impact and likelihood

Impact high, likelihood low: the boundary rule exists and the check is in the backlog. Approved by the founder, 2026-12-03 evening («si»).

## Treatment plan

A check that the core never imports ee/ and that the core builds and passes its tests with ee/ deleted, a requirement to build ([`anima-checks-that-the-core-never-imports-ee-after-the-freeze`](../../work/2026-12-03-anima-checks-that-the-core-never-imports-ee-after-the-freeze.md)); it waits for the end of the freeze of Anima.

## Review

Whether the treatment worked is reviewed in the cycle of the register ([`README.md`](README.md)): to confirm by the founder.
