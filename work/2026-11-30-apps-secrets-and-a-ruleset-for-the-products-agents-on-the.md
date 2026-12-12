---
id: "2026-11-30-apps-secrets-and-a-ruleset-for-the-products-agents-on-the"
scope: infrastructure
title: "Apps, secrets and a ruleset for the product's agents on the hosting platform"
type: change-request
state: dropped
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-30"
closed: "2026-12-12"
origin: GitHub issue cocreiamo/infrastructure#109
labels: []
value: 5
time-criticality: 2
risk-reduction: 5
size: 8
---

# Apps, secrets and a ruleset for the product's agents on the hosting platform

## Issue body (2026-11-30, founder)

Requested by the product's agent on 2026-11-30, with the founder's approval relayed by that session (source there: the product's pull request 107, decision `2026-11-30-the-factory-works-on-github-events`); recorded by the platform's agent (Claude). Nothing is created by this record.

**What is wanted**

1. Three Apps, installed on the product's repository alone, each named for its capability:
   - a writer: contents write (commits through the interface on branches `agent/*`), pull requests write, issues write, metadata read;
   - a reviewer: statuses write (the verdict is the status `judge/verdict`), pull requests write, contents read, metadata read;
   - a coordinator: issues write, pull requests write, contents write (to turn on auto-merge: to be confirmed by the platform), actions write (to start the writer's workflow), metadata read.
     None holds workflows or administration. Commits go through the interface, so the hosting platform signs them.
2. For each App a variable `<CAPABILITY>_APP_ID` and a secret `<CAPABILITY>_APP_PRIVATE_KEY`, limited to the product's repository.
3. A variable of the repository, `FACTORY_ENABLED`, off, changed by the founder alone.
4. No credential of a model for now.
5. A ruleset that confines the three Apps to the branches `agent/**`: no push to the default branch or any other, no tag created or deleted, no release; the founder bypasses.
6. Later, after the pilot, as an extension of issue 101: `judge/verdict` required on the default branch with the reviewer App as its expected source, and auto-merge allowed.

**What is the founder's own act**: creating an App and generating its key are done in the browser, by the owner; the platform declares them in `configured-by-hand.yaml`.

**What the platform must settle before building**

- Where each key lives. The rule here is that a key reaches a workflow from the pipeline, into an Environment that only the default branch enters (R41), not as a secret of the organization or of the whole repository, which a workflow of any branch reads. Three keys readable from any branch of the product would let a branch act as the reviewer and write its own verdict: the very thing issue 101 must prevent.
- Whether a ruleset can confine an App to a pattern of branches and refuse it tags and releases, and how that is tested.
- Whether turning on auto-merge needs contents write.
- The names of the Apps against the rule of names.

## Comments

### 2026-11-30, founder

Agreed with the requester on 2026-11-30: every workflow of the agents runs from the default branch (dispatch, issue, comment, schedule; the reviewer on `pull_request_target`), so no workflow needs a key from a branch. The three keys will therefore live in three Environments of the product's repository that only the default branch enters, handed over by the pipeline, and not as secrets of the organization or of the repository. To be confirmed by the first trial: that a job started by `pull_request_target` enters an Environment limited to the default branch. The commit of the Worker of the sites to pin today, for issue 107: 82017b768ecc133e8c5f3feb6464843578e4db86.

### 2026-12-01, founder

The three Apps exist, installed on the product's repository alone, and are named as AI agents: `cocreiamo-ai-writer`, `cocreiamo-ai-reviewer`, `cocreiamo-ai-coordinator`. Since #118: Environments `writer`, `reviewer`, `coordinator` of the product, entered only from main, each holding `<CAPABILITY>_APP_PRIVATE_KEY` (handed over by the pipeline) and `<CAPABILITY>_APP_CLIENT_ID` (the client identifier, which `actions/create-github-app-token` takes in place of the App ID); `FACTORY_ENABLED` created `false` and left to the founder. Still to do here: the ruleset confining the Apps to `agent/**`, after a trial.

- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178, which replaces apps, roles and the coordinator (founder 2026-12-12: «si agent port rende inutili»)
