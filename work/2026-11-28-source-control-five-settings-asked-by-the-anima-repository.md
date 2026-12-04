---
id: "2026-11-28-source-control-five-settings-asked-by-the-anima-repository"
scope: infrastructure
title: "Source control: five settings asked by the anima repository"
type: change-request
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-28"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#29
labels: []
---

# Source control: five settings asked by the anima repository

## Issue body (2026-11-28, founder)

Asked by the founder through the anima repository on 2026-11-28. To be decided and built with the unit `source-control/`, after `organization/`.

1. Immutable releases on `anima`, before its first release.
2. The branch `main-green` of `anima` writable only by its Promote workflow, through a GitHub App of the organization listed as the only bypass actor of the ruleset.
3. Syncing the `anima-*` forks without a personal token: a GitHub App with write access to their contents. To decide: one App for points 2 and 3, or two.
4. The setting that lets workflows open pull requests, needed by the release preparation of `anima`; to check as it is and to describe as code. To decide: whether the release preparation uses the App instead.
5. A mirror fork `anima-yarp` of `dotnet/yarp`, in the same shape as the other `anima-*` forks and covered by the same syncing.

Related: #18.

To give back to the anima repository: which points are taken, the names of the variables and secrets its workflows read, and what it must change on its side.

## Comments

### 2026-11-28, founder

State on 2026-11-29. Done: immutable releases on the product; the mirror fork of its HTTP entry point; deletion of merged branches on every active repository; two Apps named for their capability (`cocreiamo-promote`, `cocreiamo-fork-sync`) with their identifiers and keys handed to the product's workflows, and the bot's too; the setting that lets workflows open pull requests is described as found (on). Left: the rule that lets only the promote App move the branch of commits that passed every check, in the next change here.

Closed on 2026-11-28 (done).
