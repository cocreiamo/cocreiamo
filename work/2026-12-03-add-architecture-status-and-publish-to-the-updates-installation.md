---
id: "2026-12-03-add-architecture-status-and-publish-to-the-updates-installation"
scope: infrastructure
title: "Updates: add architecture, status and publish to the installation of the updates App"
type: change-request
state: dropped
owner: platform
author: platform / macro-wave-2026-12-03 (opus)
created: "2026-12-03"
closed: null
origin: macro pull request of 2026-12-03 (item: Renovate coverage)
labels: []
---

# Updates: add architecture, status and publish to the installation of the updates App

The workflow `.github/workflows/updates.yml` now names `architecture`, `publish` and `status` among the repositories its token reaches. The token can only reach what the installation of `cocreiamo-updates` reaches, and which repositories an installation reaches is changed by a person (`docs/learnings/2026-11-29-app-installation-reach-needs-a-person.md`, GAP-010).

To do, after the merge:

1. Add `architecture`, `publish` and `status` to the installation of `cocreiamo-updates` (the founder's step; the session acting in the founder's stead may do it and say so in the record).
2. `publish` has no `.github/renovate.json`, and the tool skips a repository with no configuration of its own (ADR-0016, point 3): add one there, the same as the other repositories', through a pull request of that repository.
3. Close when a run of the workflow lists the three and opens or finds no error for them.

## Log

- 2026-12-03, platform / macro-wave-2026-12-03 (opus): created with the macro pull request.
- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): Those repositories no longer exist; the remaining installation step is in bring-the-monorepo-into-service
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: those repositories are folders of the monorepo now
