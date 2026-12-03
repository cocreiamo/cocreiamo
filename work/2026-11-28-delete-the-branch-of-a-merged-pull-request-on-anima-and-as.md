---
id: "2026-11-28-delete-the-branch-of-a-merged-pull-request-on-anima-and-as"
scope: infrastructure
title: "Delete the branch of a merged pull request, on anima and as a default"
type: change-request
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-28"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#18
labels: []
---

# Delete the branch of a merged pull request, on anima and as a default

## Issue body (2026-11-28, founder)

Asked by the founder through the session that works on `cocreiamo/anima`: turn on the automatic deletion of the head branch of a merged pull request on that repository, as code, when the repositories are adopted under `source-control/`. There, pull requests are squashed into `main` by the merge queue and their branches stay on the remote.

Branches that must survive: `main`, `main-green` and `release-please--branches--main`. The setting removes only the head branch of a merged pull request, so the first two are not concerned, and the third is created again by its tool.

To decide with the founder: whether it is the default for every repository of the organization.

## Comments

### 2026-11-28, founder

Decided by the founder on 2026-11-28: it is the default for every repository of the organization.

### 2026-11-28, founder

Turned on by hand on 2026-11-28 on every repository that is not archived, with the founder's sign-in. It stays a setting configured by hand: the settings of a repository are not described as code (GAP-007, #34), and `configured-by-hand.yaml` declares them. A new repository needs it turned on when it is created.

Closed on 2026-11-28 (done).
