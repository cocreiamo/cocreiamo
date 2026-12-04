---
id: "2026-11-29-reusable-workflows-runner-label-and-cache-key-as-inputs"
scope: shared
title: "Reusable workflows: runner label and cache key as inputs"
type: change-request
state: dropped
owner: platform
author: coordinator-export (sonnet) from .github
created: "2026-11-29"
closed: null
origin: GitHub issue cocreiamo/.github#14
labels: []
---

# Reusable workflows: runner label and cache key as inputs

## Issue body (2026-11-29, founder)

Request from the platform team, relayed by the product coordinator on 2026-11-29.

The infrastructure repository cannot call the reusable workflows yet and keeps its own copies; this is the only open line of its adoption list.

Asked:

- `check.yml`: the runner label as an input (it runs on a newer runner label than the one fixed here), and a cache key that can include a hash of files, with a restore key (today the key is one variable of one file).
- The same runner input for `pull-request.yml` and `scorecard.yml`.

Related request from the product repository (its backlog task about running the light check inside a tools image): an input for a container image reference, passed as the job's container, with the tool-install steps skipped when it is set.

Priority: low.

- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): Cross-repository request; one check.yml, one runner policy
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: a request across repositories; one check.yml now takes the cache key file as input
