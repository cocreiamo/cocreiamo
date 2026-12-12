---
id: "2026-11-27-gap-001-sysml-pilot-has-no-command-line-validator"
scope: infrastructure
title: "GAP-001: The SysML v2 pilot implementation has no command-line validator"
type: problem-report
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-11-27"
closed: null
origin: gaps.toml GAP-001, moved to a work record on 2026-12-03
labels: [gap]
value: 2
time-criticality: 1
risk-reduction: 3
size: 5
---

# GAP-001: The SysML v2 pilot implementation has no command-line validator

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-001.

## Description

There is no command-line validator. Its interactive shell reads a model on standard input and always exits 0, even when the model has errors.

## Evidence

- Component: SysML v2 Pilot Implementation.
- Version: 0.63.1.
- Impact: A model error would not fail a check by itself.
- Workaround: `shared/tools/src/lib/sysml-check.ts` (see its GAP-001 comment)
- Upstream: not reported
- Closed when: The pilot implementation offers a validator whose exit status reports errors and warnings.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-001; the entry is deleted.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. The workaround path was a file that no longer exists.
