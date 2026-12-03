---
id: "2026-12-03-remove-the-unused-state-of-the-moved-tenant-units"
scope: infrastructure
title: "Remove the state objects the moved tenant units left under their old paths (founder's approval)"
type: change-request
state: done
owner: platform
author: platform / macro-wave-2026-12-03 (opus)
created: "2026-12-03"
closed: "2026-12-03"
origin: macro pull request of 2026-12-03 (units moved to tenants/freelance/*)
labels: []
---

# Remove the state objects the moved tenant units left under their old paths (founder's approval)

The two units moved from `tenants/<codename>` to `tenants/freelance/<codename>`. The state of a unit is kept under the path of its directory, so each new path started an empty state, filled by the import blocks of the unit; the old objects stay, unused (comment in each `terragrunt.hcl`, `tenants/README.md`). Nothing has been deleted.

## The objects (read on 2026-12-03 with `gcloud storage ls -l -a`, configuration `cocreiamo`, nothing read from inside them)

Bucket `gs://cocreiamo-infrastructure-state`, objects no unit uses any more:

| Object                                  | Live version                     | Noncurrent versions |
| --------------------------------------- | -------------------------------- | ------------------- |
| `tenants/nimble-harbor/default.tfstate` | 2436 bytes, written 2026-11-28   | 1 (620 bytes)       |
| `tenants/silver-falcon/default.tfstate` | 2420 bytes, written 2026-11-28   | 1 (620 bytes)       |
| `tenants/nimble-harbor/default.tflock`  | none live; 2 noncurrent versions | 2                   |
| `tenants/silver-falcon/default.tflock`  | none live; 2 noncurrent versions | 2                   |

The objects in use are `tenants/freelance/nimble-harbor/default.tfstate` and `tenants/freelance/silver-falcon/default.tfstate` (2468 and 2452 bytes, written by the apply of 2026-12-03). Do not touch them.

## The safe removal step, for the founder's approval

1. Check that the plan of `tenants/freelance/nimble-harbor` and `tenants/freelance/silver-falcon` shows no change (the plan of a run after the macro apply).
2. Delete the live object of each old path only, never every version: `gcloud storage rm gs://cocreiamo-infrastructure-state/tenants/nimble-harbor/default.tfstate` and the same for `silver-falcon`. The bucket is versioned, so the noncurrent version stays and a state written in the last 90 days is restorable (R31, `docs/runbooks/state.md`).
3. Deleting a state object never touches a resource: the projects exist on the platform and are described by the new state. Never run a destroy against the old path.
4. After 90 days the noncurrent versions leave by the bucket's own rule; nothing else is to do.

## Log

- 2026-12-03, platform / macro-wave-2026-12-03 (opus): created with the macro pull request.
- 2026-12-03, platform / session (founder's approval «si ok»): the session ran `gcloud storage rm` on the live version of `tenants/nimble-harbor/default.tfstate` and `tenants/silver-falcon/default.tfstate`; the versions are kept (the bucket is versioned). Closed (done).
