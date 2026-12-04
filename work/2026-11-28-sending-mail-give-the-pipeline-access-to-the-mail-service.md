---
id: "2026-11-28-sending-mail-give-the-pipeline-access-to-the-mail-service"
scope: infrastructure
title: "Sending mail: give the pipeline access to the mail service, then adopt it"
type: work-item
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-28"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#47
labels: []
satisfies: none
satisfies-reason: "The adoption of one service; it builds no requirement of its own."
---

# Sending mail: give the pipeline access to the mail service, then adopt it

## Issue body (2026-11-28, founder)

Found on 2026-11-28 while going through what is left to adopt.

## The service that sends mail for the company

Its account lets the pipeline in by federation, through two roles that trust the previous repository by its identifier. This repository has another identifier, so the pipeline cannot sign in, and no stored credential exists (rightly, R15).

To do by the owner, in the console of that account: change the trust of the two roles to this repository and to its two Environments (`plan` for the role that reads, `apply` on the main branch for the role that changes). Then the identity, the configuration of the sender, the topic of the bounces, the budget and the roles themselves can be adopted like the rest.

## The service that sends mail for one tenant

One sending domain. Its provider is the vendor's own but at version 0.1. To decide: adopt it with that provider, or declare the domain in `configured-by-hand.yaml`. Recommendation: declare it by hand until the provider has a stable version; it is one resource that does not change.

The credentials that only read for both are already among the secrets of the plan.

## Comments

### 2026-11-28, founder

Done on 2026-11-28 and 29. The trust of the two roles was pointed at this repository; the pipeline signs in by federation (#56); the company's own sending is adopted (#58) and the tenant's sending domain too (#54). The user of the previous cluster was removed. The two roles and their federation stay configured by hand, declared in `configured-by-hand.yaml`.

Closed on 2026-11-28 (done).
