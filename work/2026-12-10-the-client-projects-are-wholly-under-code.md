---
id: "2026-12-10-the-client-projects-are-wholly-under-code"
scope: infrastructure
title: "Everything in the client projects is held by the cell, or turned off"
type: work-item
state: open
owner: platform
author: "platform / reverse-drift"
priority: high
created: "2026-12-10"
satisfies: everyResourceThatExistsIsHeldOrDeclared
outcome: change
links: []
touches:
  - "infrastructure/modules/cell/tagging.tf"
  - "infrastructure/cells/clients"
---

# Everything in the client projects is held by the cell, or turned off

## Description

The inventory read on 2026-12-10 of the two client projects lists, besides what the cell holds: the two Cloud Run services and their revisions, a Cloud Run domain mapping, its record in the client's zone, about 36 enabled interfaces, a notification channel of a budget, the default compute service account, and the log buckets and sinks `_Default` and `_Required`. The services, the mapping and the interface of Cloud Run are adopted by the change that adds `modules/cell/tagging.tf`; revisions, buckets, sinks, the default service account and the interfaces Google turns on in every project are declared as the platform's own in `infrastructure/names/reality.cue`.

What remains, each a step the founder approves through a plan:

1. Write `server_side_tagging` (container configuration, host name, start-up boost) into the encrypted inputs of the two client cells, read from the running services; until then the cell plans nothing for them. Writing an encrypted input decrypts the file, which an agent does not do.
2. Adopt the record `metrics.` of each client zone through the `records` input with its identifier, if the reverse check finds it held by no state.
3. Adopt the notification channel of the budget, or delete it if the budget that used it is gone.
4. Turn off the interfaces the projects do not need: every enabled interface that is neither Google's default nor needed by a resource of the cell (`run.googleapis.com`). Seen on 2026-12-10: appoptimize, artifactregistry, backupdr, billingbudgets, cloudbilling, cloudresourcemanager, containerregistry, iam, iamcredentials, pubsub, recommender, secretmanager, servicenetworking, sts. The cell's own calls are counted against the project of the infrastructure (`user_project_override`), so they do not need them in the client project. Before turning off artifactregistry and containerregistry, check with Cloud Run's documentation that a service whose image is in another project's registry keeps starting new instances. Turning an interface off is a plan that imports it and then destroys it, which the pipeline does not approve by itself (ADR-0021).
5. Give the tagging servers a service account of their own with no role, in place of the default compute one, which holds Editor on the project.

## Log

- 2026-12-10: written from the inventory of the two client projects.
