---
id: "2026-12-10-the-tagging-servers-run-an-image-pinned-by-digest"
scope: infrastructure
title: "The tagging servers of the client cells run an image named by its digest"
type: work-item
state: open
owner: platform
author: "platform / reverse-drift"
priority: normal
created: "2026-12-10"
satisfies: none
satisfies-reason: "pinning by digest is rule 6 of releasing-a-component and the decision on pinned dependencies; no requirement of infrastructure names images of Cloud Run yet"
outcome: change
links: []
touches:
  - "infrastructure/modules/cell/tagging.tf"
value: 3
time-criticality: 2
risk-reduction: 3
size: 3
---

# The tagging servers of the client cells run an image named by its digest

## Description

The two Cloud Run services of each client cell are adopted with the image as the setup deployed it, by the tag `stable`, so that the plan of the adoption is imports only. Every revision runs `sha256:0f47d39232469cd54cb30c30a8e3b5c17d9bae0e19686ad387624ccabb2a10a7` (read on 2026-12-10). Writing that digest in `modules/cell/tagging.tf` changes the image reference, so Cloud Run makes a new revision of each service with the same image: one in-place update per service, no downtime expected (traffic goes to the latest revision). After it, a new image comes only through a change of the code, proposed by the tool that proposes updates.

A new revision acts as the account the service runs as, so the identity that applies needs `iam.serviceAccounts.actAs` on that one account, granted on the account and never on the organization (trivy GCP-0009); the import alone makes no revision and needs none. The service account of its own (`work/2026-12-10-the-client-projects-are-wholly-under-code.md`, item 2) is where that grant goes.

## Log

- 2026-12-10: written with the adoption.
