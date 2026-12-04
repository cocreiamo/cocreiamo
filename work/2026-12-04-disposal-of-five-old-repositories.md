---
id: "2026-12-04-disposal-of-five-old-repositories"
scope: architecture
title: "Disposal of the five old repositories deleted on 2026-12-04"
type: work-item
state: done
owner: founder
author: author / close-the-12207-profile (sonnet)
priority: low
created: "2026-12-04"
closed: "2026-12-04"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-operation-maintenance-and-disposal-records.md"
  - "strategy/life-cycle-records.md"
  - "decisions/2026-12-04-the-ten-imported-repositories-are-deleted-after-the-pipeline-moves.md"
  - "decisions/2026-12-04-the-old-repositories-leave-the-code-before-they-are-deleted.md"
---

# Disposal of the five old repositories deleted on 2026-12-04

## Description

The first disposal record of the profile of ISO/IEC/IEEE 12207:2026, clause 6.4.14, in the form of [`strategy/life-cycle-records.md`](../architecture/strategy/life-cycle-records.md). The repositories are `sites`, `build-cache`, `status`, `publish` and `cocreiamo-www` of the organization.

- **What was removed, and where it was.** The five repositories on GitHub, deleted on 2026-12-04. Their entries in `repositories.json`, their rulesets in `source-control` and the entry in the list of repositories that the token of Renovate reaches were removed from the code before the deletion, so that no apply writes on a repository that no longer exists.
- **What data was deleted, what was kept, and why.** Kept: the content of each repository, imported into the public monorepo before the deletion: `sites`, `build-cache` and `status` as folders of `services/`, `publish` as `releases/`, `cocreiamo-www` as `www/`. Deleted: the repository itself, with its own history (the monorepo starts clean, with no imported history), its issues, pull requests and settings. The reason is the founder's choice to delete and not to archive, because the content lives in the monorepo and a kept copy would be a second home of every fact.
- **Who accepted it.** The decisions [`the-ten-imported-repositories-are-deleted-after-the-pipeline-moves`](../architecture/decisions/2026-12-04-the-ten-imported-repositories-are-deleted-after-the-pipeline-moves.md) («Ok») and [`the-old-repositories-leave-the-code-before-they-are-deleted`](../architecture/decisions/2026-12-04-the-old-repositories-leave-the-code-before-they-are-deleted.md) («si cancellale definitivamente»).
- **What was checked afterwards that nothing of it still runs or is still exposed.** On 2026-12-04 a read of each of the five names on GitHub (`gh repo view`) returned that the repository does not exist. Not verified here: that no workflow, secret or environment of the monorepo still refers to them; the rebinding of the pipeline is tracked in [`migrate-to-the-public-monorepo`](2026-12-03-migrate-to-the-public-monorepo.md), and a reference left behind shows as a failed run.

Done when the checklist is filled in.

## Log

- 2026-12-04, author / close-the-12207-profile (sonnet): done. Checklist filled in from the two decisions and from a read of the five names on GitHub; the deletion itself was done by the founder's session and is not repeated here.
