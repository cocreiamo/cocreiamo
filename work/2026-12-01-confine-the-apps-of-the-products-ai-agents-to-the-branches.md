---
id: "2026-12-01-confine-the-apps-of-the-products-ai-agents-to-the-branches"
scope: infrastructure
title: "Confine the Apps of the product's AI agents to the branches agent/**"
type: change-request
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-12-01"
closed: "2026-12-01"
origin: GitHub issue cocreiamo/infrastructure#120
labels: []
---

# Confine the Apps of the product's AI agents to the branches agent/**

## Issue body (2026-12-01, founder)

Split from #109, item 5. Requested by the product's agent; recorded by the platform's agent (Claude).

**What is wanted**: a ruleset on the product's repository under which the Apps `cocreiamo-ai-writer`, `cocreiamo-ai-reviewer` and `cocreiamo-ai-coordinator` can push only to branches `agent/**`: no push to the default branch or any other branch, no tag created or deleted, no release. The founder bypasses.

**To settle by trial before writing it in code**

- How a ruleset targets these Apps alone, since GitHub rulesets are written per ref and name who bypasses, not whom they bind: the likely form is a rule on `~ALL` minus `agent/**` that restricts creation, update and deletion, with bypass for the founder, the pipeline and the promotion App only. Then check that it leaves the founder's and the other identities' own work untouched.
- Whether `agent/**` matches nested names (`agent/a/b`).
- Tags: a tag ruleset (target `tag`, `~ALL`) restricting creation and deletion, with the same bypass list; check that a release cannot be made by an App without creating a tag.
- That the plan identity reading the bypass list does not show a difference at every plan (GAP-009); if it does, the ruleset is set by the pipeline and then configured by hand, like the rule of the promoted branch.

Removes a risk accepted in the product's register until it exists.

## Comments

### 2026-12-01, founder

Reopened on 2026-12-01: the ruleset agent-branches blocked the product's merge queue (every entry removed with branch_protection_failure, from 14:05Z). The deletion rule was removed first without effect, then the ruleset was suspended. The form that confines the AI Apps without refusing the queue is still to be found; agent-tags stays active.

### 2026-12-01, founder

Closed on 2026-12-01 by replacement, approved by the founder: agent-branches stopped the product's merge queue and was deleted. The product confines its agents differently: no forge token in the agents, one host step publishes with an installation token minted per publish (repository anima only; contents, pull_requests, checks; no workflows), a test of the product keeps that step to agent/**, and main merges only with judge/verdict (issue 101) through the queue. agent-tags stays active. Residual risk, accepted: the App can push to a branch other than agent/**; nothing it pushes merges without the verdict and the queue.

Closed on 2026-12-01 (done).
