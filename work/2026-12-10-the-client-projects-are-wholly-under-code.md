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
value: 3
time-criticality: 2
risk-reduction: 3
size: 3
---

# Everything in the client projects is held by the cell, or turned off

## Description

The inventory read on 2026-12-10 of the two client projects lists, besides what the cell holds: the two Cloud Run services and their revisions, a Cloud Run domain mapping, its record in the client's zone, about 36 enabled interfaces, a notification channel of a budget, the default compute service account, and the log buckets and sinks `_Default` and `_Required`. The services, the mapping and the interface of Cloud Run are adopted by the change that adds `modules/cell/tagging.tf`; revisions, buckets, sinks, the default service account and the interfaces Google turns on in every project are declared as the platform's own in `infrastructure/names/reality.cue`.

The cell derives everything from what its inputs already hold (the project and the one zone of a client), so the founder writes nothing: the tagging server and the preview server, the interface of Cloud Run, the domain mapping `metrics.` under the client's zone, its record on Cloudflare (found by name and type) and the notification channel of the budget (found by its name) are imported by the plan of each client cell, which changes nothing. The container configuration and the start-up boost are left to the setup that made them (`ignore_changes`, see `docs/server-side-tagging.md`).

What remains, each a plan the founder approves:

1. Turn off the interfaces the projects do not need. The reverse check lists every enabled interface that is neither Google's default nor held by the cell (`run.googleapis.com`); seen on 2026-12-10: appoptimize, artifactregistry, backupdr, billingbudgets, cloudbilling, cloudresourcemanager, containerregistry, iam, iamcredentials, pubsub, recommender, secretmanager, servicenetworking, sts. The cell's own calls are counted against the project of the infrastructure (`user_project_override`), so it does not need them in the client project. Turning one off is a separate change that adopts it with `disable_on_destroy` and then removes it, a destroy the pipeline does not approve by itself (ADR-0021). artifactregistry and containerregistry stay until Cloud Run's documentation is read on whether a service whose image is in the vendor's public registry needs them.
2. Give the tagging servers a service account of their own with no role, in place of the default compute one, which holds Editor on the project.

## Log

- 2026-12-10: written from the inventory of the two client projects.
