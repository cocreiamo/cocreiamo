---
id: "2026-11-28-gap-007-github-hides-merge-settings-from-a-reader"
scope: infrastructure
title: "GAP-007: GitHub shows how a repository merges only to a caller that can write it"
type: problem-report
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-11-28"
closed: null
origin: gaps.toml GAP-007, moved to a work record on 2026-12-03
labels: [gap]
value: 1
time-criticality: 1
risk-reduction: 2
size: 3
---

# GAP-007: GitHub shows how a repository merges only to a caller that can write it

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-007.

## Description

How a repository merges pull requests (allowed methods, commit titles, deletion of the merged branch) is shown only to a caller that can write the contents of the repository; another caller receives those settings as off.

## Evidence

- Component: GitHub.
- Version: REST API, documentation read on 2026-11-28.
- Impact: The identity that plans only reads, so a repository described as code would show a difference at every plan and every drift check, and ignoring those settings would send wrong values at the next change.
- Workaround: the merge settings are read through GraphQL, which shows them to a caller that reads, and set by the apply (ADR-0019); the other settings of a repository stay in configured-by-hand.yaml
- Upstream: documented as intended by the platform (Get a repository: viewing merge-related settings needs contents read and write, read on 2026-12-01); the provider's issue 679 was closed as not planned in 2025; no request to the platform found on its community forum on 2026-12-01
- Closed when: A permission that only reads lets a caller see the merge settings of a repository.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-007; the entry is deleted.
