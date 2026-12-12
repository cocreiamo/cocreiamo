---
id: "2026-12-10-reverse-drift-covers-every-kind-of-cloudflare-and-github"
scope: infrastructure
title: "The reverse check lists every kind of Cloudflare and GitHub the code describes"
type: work-item
state: open
owner: platform
author: "platform / reverse-drift"
priority: normal
created: "2026-12-10"
satisfies: everyResourceThatExistsIsHeldOrDeclared
outcome: change
links: []
touches:
  - "infrastructure/names/reality.cue"
  - "infrastructure/tools/src/pipeline/reality.ts"
value: 3
time-criticality: 2
risk-reduction: 3
size: 3
---

# The reverse check lists every kind of Cloudflare and GitHub the code describes

## Description

Google Cloud has one inventory of everything (Cloud Asset Inventory). Cloudflare and GitHub have none: each kind is one list call. The first version lists zones, DNS records, R2 buckets, Worker scripts and KV namespaces of Cloudflare, and repositories and Environments of GitHub. Still to list: Cloudflare rulesets, custom domains of Workers, routes, email routing rules and addresses, tokens, Zero Trust; GitHub organization and repository rulesets, teams, secrets and variables of the organization and of the Environments, webhooks. Each kind added needs its name in `reality.named`, its list call, and the read permission of the token that plans (a line of `secrets/token-permissions` for Cloudflare).

## Log

- 2026-12-10: written with the first version.
