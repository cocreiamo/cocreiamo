---
id: "2026-12-10-people-only-read-on-google-cloud"
scope: infrastructure
title: "People only read on every Google Cloud project; only the pipeline writes"
type: work-item
state: open
owner: platform
author: "platform / reverse-drift"
priority: high
created: "2026-12-10"
satisfies: none
satisfies-reason: "a proposal for the founder; the requirement is written when it is decided"
outcome: change
links: []
touches:
  - "infrastructure/organization"
  - "infrastructure/bootstrap/organization-access.tf"
value: 3
time-criticality: 2
risk-reduction: 3
size: 3
---

# People only read on every Google Cloud project; only the pipeline writes

## Description

The two Cloud Run services were made in the console with the founder's sign-in, which can write everything. Proposal, not applied:

1. People get read roles only (Viewer of the organization, Security Reviewer, Browser); every role that writes a resource, at any level, is held only by the identity that applies. The founder keeps the one role that changes access policies of the organization, because the bootstrap, which grants the pipeline its own roles, is applied with the founder's sign-in (ADR-0009).
2. The organization policy that restricts who may hold roles in projects keeps people out of write roles from then on.
3. No break-glass of the owners for now (the founder's decision of 2026-12-10, «niente breakglass proprietari per ora»): the founder accepts that a broken pipeline is repaired through the bootstrap, which the founder applies with their own sign-in.

What the founder approves: (a) removing their own write roles on the organization and on each project; (b) the bootstrap being the only path left for a person to change Google Cloud; (c) the reverse check (everyResourceThatExistsIsHeldOrDeclared) as the net for anything made by hand.

## Log

- 2026-12-10: proposed with the reverse check.
