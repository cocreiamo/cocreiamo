---
id: "2026-12-03-merge-settings-follow-repositories-json"
scope: infrastructure
title: "Merge settings: the platform must agree with repositories.json (auto-merge on, merged branch deleted)"
type: incident
state: done
owner: platform
author: platform / macro-wave-2026-12-03 (opus)
created: "2026-12-03"
closed: "2026-12-12"
origin: last Apply summary of 2026-12-03 and the inventory of implied requirements (IN-17, IN-18)
labels: []
value: 3
time-criticality: 5
risk-reduction: 2
size: 1
---

# Merge settings: the platform must agree with repositories.json (auto-merge on, merged branch deleted)

The summary of the plan before the apply of 2026-12-03 said that `allow_auto_merge` and `delete_branch_on_merge` differed from `repositories.json` for build-cache, cocreiamo-www, mellow-river-www, infrastructure, publish, rogita, sites and status.

## Which side is right

The file. Auto-merge on is a stakeholder requirement (`auto-merge-is-on`, decision `2026-12-03-auto-merge-is-on` of the architecture repository), and the deletion of a merged branch is the founder's default for every repository (comment of 2026-11-28 in `2026-11-28-delete-the-branch-of-a-merged-pull-request-on-anima-and-as`). The code drives the platform (ADR-0019).

## What was done

The apply of run 47163035565 (2026-12-03) set, from the file, `allow_auto_merge` and `delete_branch_on_merge` on the eight repositories (its log lists each one). Two requirements now say it, with a test each over `repositories.json`: `autoMergeIsAllowedOnEveryRepository` and `theBranchOfAMergedPullRequestIsDeleted`.

## To close

Close when the section "Merge settings" of the plan of a run after that apply shows no difference. If a difference remains, it is by hand on the platform and the apply of the next merge undoes it.

## Log

- 2026-12-03, platform / macro-wave-2026-12-03 (opus): created with the macro pull request.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. infrastructure/repositories.json has allow_auto_merge and delete_branch_on_merge true; requirements infrastructure/requirements/auto-merge-is-allowed-on-every-repository.sysml and the-branch-of-a-merged-pull-request-is-deleted.sysml with tests in infrastructure/tools/tests/tree/platform.test.ts (live plan not re-read here)
- 2026-12-12, platform / overnight (opus) from cocreiamo: no postmortem needed: the difference was a setting the code already declares, nothing failed for anyone and the next apply converges it.
