---
id: "2026-11-27-gap-004-sysml2json-writes-its-output-at-the-first-dot"
scope: infrastructure
title: "GAP-004: SysML2JSON writes its output at the first dot of the path"
type: problem-report
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-11-27"
closed: null
origin: gaps.toml GAP-004, moved to a work record on 2026-12-03
labels: [gap]
value: 1
time-criticality: 1
risk-reduction: 1
size: 3
---

# GAP-004: SysML2JSON writes its output at the first dot of the path

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-004.

## Description

SysML2JSON names its output by cutting the input path at the first dot, so a path that contains a dotted directory writes the JSON somewhere else.

## Evidence

- Component: SysML v2 Pilot Implementation.
- Version: 0.63.1.
- Impact: The exported file is not where the caller expects it.
- Workaround: `shared/tools/src/lib/sysml-export.ts` (see its GAP-004 comment)
- Upstream: not reported
- Closed when: SysML2JSON writes the JSON next to the input whatever the path.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-004; the entry is deleted.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. The workaround path was a file that no longer exists.
