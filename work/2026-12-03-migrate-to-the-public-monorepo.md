---
id: "2026-12-03-migrate-to-the-public-monorepo"
scope: architecture
title: "Migrate the public repositories into one public monorepo, without anima"
type: work-item
state: done
closed: "2026-12-04"
owner: founder
author: copilot / architecture-monorepos (opus)
priority: normal
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md"
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
  - "work/2026-12-03-create-the-private-monorepo.md"
---

# Migrate the public repositories into one public monorepo, without anima

## Description

Blocked by phases 3 and 4 of [the epic](2026-12-03-epic-migration-to-the-operating-model.md): it does not start before both are closed. Nothing here is designed yet; the design is the first step, proposed to the founder with one recommendation.

Name: The public monorepo is named `cocreiamo/cocreiamo` (founder's approval, «si ok», 2026-12-03).

Scope: `.github`, `architecture`, `infrastructure`, `sites`, both websites, `status`, `publish` and `build-cache` become one public repository, with their history kept. Anima is not part of it. The `anima-*` forks of upstream components stay separate. Public never depends on private.

To decide first, in a design note for the founder: layout of the folders, history import, how consumers that include `shared/` change, merge queue and required checks, release and publishing paths that must keep working, and what happens to the old repositories.

Founder's words, [decision 64](../architecture/decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md): «prima avremo il monorepo, senza anima, e poi quando monorepo maturo importeremo anima lavorandoci solo dopo che te lo dico.»

Criteria of "mature": left for the founder to set; none is written here. Until the founder sets them, the import of anima (phase 7 of the epic) cannot be judged ready.

Done when the public repositories run as one monorepo with green shared checks, and the founder has recorded the criteria of "mature".

## Log

- 2026-12-03, copilot / architecture-monorepos (opus) from architecture: created from the founder's decision 64.
- 2026-12-04T12:00Z done by copilot / parent-session (opus): The monorepo exists with history
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: the monorepo holds every folder with its history
