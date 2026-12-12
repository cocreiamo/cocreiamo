---
id: "2026-11-30-require-the-verdict-of-the-judge-on-the-products-main"
scope: infrastructure
title: "Require the verdict of the judge on the product's main branch, and allow auto-merge"
type: change-request
state: dropped
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-30"
closed: "2026-12-12"
origin: GitHub issue cocreiamo/infrastructure#101
labels: []
value: 5
time-criticality: 2
risk-reduction: 5
size: 2
---

# Require the verdict of the judge on the product's main branch, and allow auto-merge

## Issue body (2026-11-30, founder)

Requested by the product's agent on 2026-11-30, with the founder's approval relayed by that session; recorded by the platform's agent (Claude). To do after the build cache (issue 99).

**What is wanted**

1. `judge/verdict` as a required status check in the ruleset `main` of the product, beside the ones there.
2. Auto-merge allowed on the repository, so that a pull request with auto-merge on enters the merge queue by itself when the judge approved and the required checks pass.

**What the platform must verify before requiring it**

- The check seen reporting under that exact name on a pull request of the product (the contract of the platform asks for it).
- Who can write it. Today it is a commit status written with a person's token by the sessions that judge. A commit status can be written by any identity that may write statuses on the repository, a workflow of a branch included if it asks for that permission: a required check that the judged branch can write for itself protects nothing. A ruleset can bind a required check to the App that reports it; the product says separate identities are put off by the founder's decision, so this is to be brought to the founder with one recommendation.
- Allowing auto-merge is a setting of the repository, set by hand and declared in `configured-by-hand.yaml`.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178, which replaces apps, roles and the coordinator (founder 2026-12-12: «si agent port rende inutili»)
