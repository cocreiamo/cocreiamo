---
id: "2026-11-27-gap-002-terragrunt-action-prints-everything-it-runs"
scope: infrastructure
title: "GAP-002: The Terragrunt action prints everything it runs"
type: problem-report
state: dropped
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-11-27"
closed: null
origin: gaps.toml GAP-002, moved to a work record on 2026-12-03
labels: [gap]
---

# GAP-002: The Terragrunt action prints everything it runs

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-002.

## Description

It copies everything the command prints to the log of the job, and its pull request comment (input tg_comment) posts the same output; neither can be limited to a summary.

## Evidence

- Component: gruntwork-io/terragrunt-action.
- Version: v3.4.1, source read on 2026-11-28.
- Impact: The action cannot be used in a public repository that keeps plan values private (ADR 0008).
- Workaround: mise-tasks/pipeline/plan
- Upstream: not reported
- Closed when: The action can run a command without printing its output, and post a comment limited to resource addresses and actions.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-002; the entry is deleted.
- 2026-12-04T06:40Z dropped by copilot / parent-session (opus) in the backlog triage: no workflow uses the action any more; the pipeline calls OpenTofu through its own tasks
