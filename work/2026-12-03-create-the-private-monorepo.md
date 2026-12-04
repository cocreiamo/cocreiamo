---
id: "2026-12-03-create-the-private-monorepo"
scope: architecture
title: "Create the private monorepo parallel to the public one"
type: work-item
state: done
closed: "2026-12-04"
owner: founder
author: copilot / architecture-monorepos (opus)
priority: low
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md"
  - "decisions/2026-12-03-github-native-merge-queue-is-the-default.md"
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
  - "work/2026-12-03-migrate-to-the-public-monorepo.md"
---

# Create the private monorepo parallel to the public one

## Description

Blocked by phases 3 and 4 of [the epic](2026-12-03-epic-migration-to-the-operating-model.md), and it follows the design of [the public monorepo](2026-12-03-migrate-to-the-public-monorepo.md) so that both have the same shape.

Name: The private monorepo is named `cocreiamo/cocreiamo-private` (founder's approval, «si ok», 2026-12-03).

Scope: one private repository for the private client repositories, in parallel to the public monorepo. The private monorepo may depend on the public one; the public one never depends on it. Nothing from it is written into a public repository: no tenant name, no commercial detail.

Its merge queue is Trunk.io, because the native queue is not available for private repositories on the Team plan ([decision](../architecture/decisions/2026-12-03-github-native-merge-queue-is-the-default.md)). The founder approves any purchase.

Founder's words, [decision 64](../architecture/decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md): «i privati si stanno in un monorepo parallelo privato.»

Done when the private repositories run as one private monorepo with a merge queue and the shared checks green.

## Log

- 2026-12-03, copilot / architecture-monorepos (opus) from architecture: created from the founder's decision 64.
- 2026-12-04T12:00Z done by copilot / parent-session (opus): cocreiamo-private exists (not verifiable from this tree)
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: cocreiamo-private exists, with rogita and freelance imported
