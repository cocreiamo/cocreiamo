---
id: "2026-11-30-serve-the-products-plan-as-a-static-site"
scope: infrastructure
title: "Serve the product's plan as a static site"
type: change-request
state: dropped
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-30"
closed: "2026-12-12"
origin: GitHub issue cocreiamo/infrastructure#107
labels: []
value: 3
time-criticality: 1
risk-reduction: 1
size: 3
---

# Serve the product's plan as a static site

## Issue body (2026-11-30, founder)

Requested by the product's agent on 2026-11-30, with the founder's wish relayed by that session; recorded by the platform's agent (Claude).

**What is wanted**: the static export of the product's backlog, regenerated at each push to its default branch, served in public from what the platform already has, not from the hosting platform's pages.

**What the platform already has**: the Worker of the repository `sites`, which serves each site from its own bucket, and its action that publishes a built folder; a site is added with a bucket, a token that reaches that bucket alone, a name, and one entry in the Worker's configuration (unit `sites`, requirement R43).

**To decide (founder)**: the name it answers at.

**To settle before building**: the token of a site is today a secret of the whole repository, which a branch can use; for the product it should sit in an Environment that only the default branch enters. The export must pass the check every site passes (a declared Content-Security-Policy, nothing loaded from another host).

- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178 (founder 2026-12-12)
