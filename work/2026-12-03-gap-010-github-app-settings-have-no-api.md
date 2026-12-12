---
id: "2026-12-03-gap-010-github-app-settings-have-no-api"
scope: infrastructure
title: "GAP-010: No API edits the settings of an existing GitHub App"
type: problem-report
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-12-03"
closed: null
origin: gaps.toml GAP-010, moved to a work record on 2026-12-03
labels: [gap]
touches: ["configured-by-hand.yaml"]
value: 2
time-criticality: 1
risk-reduction: 2
size: 3
---

# GAP-010: No API edits the settings of an existing GitHub App

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-010.

## Description

No API edits the settings or permissions of an existing GitHub App, and the resource that sets the repositories of an App installation (github_app_installation_repositories) works only with the token of a person, not with the token of an App.

## Evidence

- Component: GitHub.
- Version: REST API, observed on 2026-12-03.
- Impact: The permissions of an App and the repositories it reaches cannot be applied by the pipeline.
- Workaround: configured-by-hand.yaml
- Upstream: not reported
- Closed when: An API edits an existing App, and an App token can set the repositories of an installation.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-010; the entry is deleted.
