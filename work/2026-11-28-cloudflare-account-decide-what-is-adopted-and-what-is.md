---
id: "2026-11-28-cloudflare-account-decide-what-is-adopted-and-what-is"
scope: infrastructure
title: "Cloudflare account: decide what is adopted and what is abandoned"
type: decision-request
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-28"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#42
labels: []
---

# Cloudflare account: decide what is adopted and what is abandoned

## Issue body (2026-11-28, founder)

Inventory read on 2026-11-28 with the token that only reads. Zones, records, signing, mail routing and redirects are adopted (#38, #39, #40). What follows lives in the account and mostly served machines and tools that no longer exist. Nothing is deleted until the founder says so; nothing here is adopted yet.

| Kind                                | Count | Note                                                                         |
| ----------------------------------- | ----- | ---------------------------------------------------------------------------- |
| Access applications                 | 44    | 37 self-hosted, 5 SaaS, 1 infrastructure, 1 for the device client            |
| Access policies                     | 10    | 7 for service tokens, 2 bypass, 1 allow                                      |
| Sign-in methods                     | 2     | the built-in one and the Google one, to be switched to the new client        |
| Service tokens                      | 8     |                                                                              |
| Tunnels                             | 2     |                                                                              |
| Gateway policies                    | 3     |                                                                              |
| Device profile                      | 1     |                                                                              |
| Certificate authority for SSH       | 1     |                                                                              |
| Storage buckets                     | 6     | one held the state of the previous repository                                |
| Notification policies               | 3     | two are in `configured-by-hand.yaml` because the provider rejects their kind |
| Pages project                       | 1     |                                                                              |
| Destination address of mail routing | 1     |                                                                              |
| Account member                      | 1     |                                                                              |
| Empty rulesets in zones             | 4     | hold no rule                                                                 |

To decide, kind by kind: adopt as code, leave configured by hand and declared, or abandon and delete. Recommendation: adopt only what something alive still uses (the Google sign-in method with the new client, the organization settings of Zero Trust, the applications and policies that protect a host that still answers), and list the rest for deletion.

Not readable with the current token: tokens of the account, lists, key-value namespaces, databases, queues, log jobs.

## Comments

### 2026-11-28, founder

Done on 2026-11-28 and 29, on the founder's instruction to delete what belonged to the previous cluster: 43 Access applications, 9 policies, 8 service tokens, 2 tunnels, 3 gateway policies, the hosted site and 6 storage buckets were deleted; zones, records, signing, mail routing and redirects are described as code. Kept: the two sign-in methods, the organization of Zero Trust, the device client's application and its policy, the notifications. Four empty rulesets are declared in `configured-by-hand.yaml`.

Closed on 2026-11-28 (done).
