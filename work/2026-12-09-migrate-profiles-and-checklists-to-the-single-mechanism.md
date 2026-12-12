---
id: "2026-12-09-migrate-profiles-and-checklists-to-the-single-mechanism"
scope: .
title: "Migrate the conformance profiles and the TOML readiness checklists to OSCAL catalogs pointing to requirements"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: "copilot / foundations (sonnet)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "follows a decision of the founder of 2026-12-09; the requirements it adds are named when it is done"
outcome: change
links:
  [
    "architecture/decisions/2026-12-09-one-mechanism-for-compliance-catalogs-requirements-and-tests.md",
    "architecture/decisions/2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt.md",
  ]
touches:
  - "architecture/compliance/**"
  - "shared/standards/readiness/**"
  - "architecture/model/**"
---

# Migrate the conformance profiles and the TOML readiness checklists to OSCAL catalogs pointing to requirements

## Description

Decision [one mechanism for compliance](../architecture/decisions/2026-12-09-one-mechanism-for-compliance-catalogs-requirements-and-tests.md): frameworks become OSCAL catalogs; each item points to one SysML requirement that has its test. The existing clause matrices and the TOML checklists become views over them, kept in one place.

Acceptance:

1. Every readiness item and every clause of a profile is a catalog item pointing to exactly one requirement.
2. A check fails for an item that points to none or to a requirement without a test.
3. No fact is kept in two places: the old files are generated from the catalogs or removed.

## Log

- 2026-12-09T16:00Z opened by copilot / foundations (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; the profiles it would migrate are not kept), founder's approval of 2026-12-12 («si per tutto come consigli»).
