---
id: "2026-11-28-the-identity-that-plans-cannot-read-how-a-repository-merges"
scope: infrastructure
title: "The identity that plans cannot read how a repository merges pull requests"
type: problem-report
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-28"
closed: "2026-11-28"
origin: GitHub issue cocreiamo/infrastructure#34
labels: []
---

# The identity that plans cannot read how a repository merges pull requests

## Issue body (2026-11-28, founder)

Found on 2026-11-28 while adopting the repositories (branch `feat/source-control-repositories`, not to be merged as it is).

## What happens

The platform gives the settings that say how a repository merges a pull request (which methods are allowed, the titles of the commits, the deletion of the branch after a merge) only to an identity that can write to the repository. The GitHub App that plans only reads, and receives them as off. So the plan of 30 adopted repositories shows 30 updates that do not exist, and it would show them at every plan and every drift check.

Ignoring those settings in the code is not safe: the provider sends them again at every other change of a repository, with the wrong values it read.

## Options

1. Find which single permission lets the App that plans read those settings without being able to change a repository, and add it to the App (a change made in the browser, accepted by the owner). To verify first: it may not exist.
2. Describe the repositories without the provider's repository resource: only their rules and what else has its own resource, and declare the settings of a repository in `configured-by-hand.yaml`. Creating a repository stays an act by hand.
3. Plan this one unit with the App that changes. Rejected in advance: a pull request would reach a credential that can change something (ADR-0005).

## Until decided

The settings of the organization are adopted (#33). Repositories, their rules, #18 and #29 wait for this.

## Comments

### 2026-11-28, founder

Read on 2026-11-28 in the platform's documentation of the request that reads a repository: the merge settings are shown only to a caller that can also write the contents of the repository. So option 1 does not exist: the permission that reveals them is the one that lets a pull request push code to every repository.

Recommendation: option 2. The rules of the branches, which are what protects a repository, have their own resource and are read by the App that plans; the settings of a repository and its creation are declared in `configured-by-hand.yaml`. To confirm before building: that the resource of the rules shows no such difference.

### 2026-11-28, founder

Decided on 2026-11-28, under the founder's instruction to proceed: option 2. The rules of the protected branches are described by the code (#35); the creation of a repository and its settings stay configured by hand and are declared in `configured-by-hand.yaml` (GAP-007). The draft branch `feat/source-control-repositories` is not to be merged and is left for the owner to delete.

Closed on 2026-11-28 (done).
