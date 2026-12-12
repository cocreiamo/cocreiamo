---
id: "2026-11-29-gap-009-github-hides-ruleset-bypass-from-a-reader"
scope: infrastructure
title: "GAP-009: GitHub shows who bypasses a ruleset only to a caller that can write it"
type: problem-report
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-11-29"
closed: null
origin: gaps.toml GAP-009, moved to a work record on 2026-12-03
labels: [gap]
touches: ["configured-by-hand.yaml"]
value: 2
time-criticality: 1
risk-reduction: 3
size: 3
---

# GAP-009: GitHub shows who bypasses a ruleset only to a caller that can write it

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-009.

## Description

Who bypasses a ruleset is shown only to a caller that can write the ruleset; another caller receives the list as empty.

## Evidence

- Component: GitHub.
- Version: REST API, observed on 2026-11-29.
- Impact: The identity that plans only reads, so a ruleset with a bypass actor shows a difference at every plan and every drift check, and ignoring the list would send it empty at the next change of that ruleset.
- Workaround: configured-by-hand.yaml
- Upstream: not reported
- Closed when: A permission that only reads lets a caller see who bypasses a ruleset.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-009; the entry is deleted.
