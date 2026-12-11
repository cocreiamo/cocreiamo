---
id: "2026-12-03-a-provider-outside-the-allowed-list-stays-beyond-its-end"
title: "A provider outside the allowed list stays beyond its end"
type: risk
state: open
owner: founder
created: "2026-12-03"
links:
  - "strategy/dispensations.md"
  - "decisions/2026-12-03-hostinger-is-admitted-for-now-the-first-dispensation.md"
  - "strategy/allowed-providers.md"
---

# A provider outside the allowed list stays beyond its end

## Risk

Hostinger is admitted by a dispensation until the shared hosting of the client sites expires ([record](../decisions/2026-12-03-hostinger-is-admitted-for-now-the-first-dispensation.md)). If the end passes without the application being removed, a provider outside the list keeps access to repositories of the organization.

## Impact and likelihood

Impact medium, likelihood medium: the dispensation has an end date and nothing checks it automatically. Approved by the founder, 2026-12-03 evening («si»).

## Treatment plan

The register of [dispensations](../strategy/dispensations.md) gives each departure an end and the work that brings it to an end; the date is in `deadlines.yaml` of infrastructure and the removal in its `configured-by-hand.yaml`. The risk is reviewed with the register.

## Review

Whether the treatment worked is reviewed in the cycle of the register ([`README.md`](README.md)): to confirm by the founder.
