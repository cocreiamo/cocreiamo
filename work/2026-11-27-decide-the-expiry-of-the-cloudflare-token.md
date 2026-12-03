---
id: "2026-11-27-decide-the-expiry-of-the-cloudflare-token"
scope: infrastructure
title: "Decide the expiry of the Cloudflare token"
type: decision-request
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-27"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#8
labels: []
---

# Decide the expiry of the Cloudflare token

## Issue body (2026-11-27, founder)

ADR 0005: the Cloudflare API token is one of three static credentials. Decide whether it is created without an expiry or with one and a reminder (R33 makes an expired credential fail clearly).

## Comments

### 2026-11-28, founder

Decided on 2026-11-29: the tokens keep no expiry. The founder decided that the write credentials are not replaced; a token that expires and is not replaced is an outage with a date. Recorded in ADR-0005 as an accepted risk.

Closed on 2026-11-28 (done).
