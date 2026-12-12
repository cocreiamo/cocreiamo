---
id: "2026-11-27-gap-003-sysml2json-fails-on-spaces-in-its-library-path"
scope: infrastructure
title: "GAP-003: SysML2JSON fails on the spaces in the path of its own library"
type: problem-report
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-11-27"
closed: null
origin: gaps.toml GAP-003, moved to a work record on 2026-12-03
labels: [gap]
value: 1
time-criticality: 1
risk-reduction: 1
size: 3
---

# GAP-003: SysML2JSON fails on the spaces in the path of its own library

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-003.

## Description

The SysML2JSON exporter looks library files up by URL-encoded path and fails on the spaces in the directory names of its own library.

## Evidence

- Component: SysML v2 Pilot Implementation.
- Version: 0.63.1.
- Impact: The JSON export of the model, which the traceability test reads, fails without a workaround.
- Workaround: `shared/tools/src/lib/sysml-export.ts` (see its GAP-003 comment)
- Upstream: not reported
- Closed when: SysML2JSON resolves its own library without aliases.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-003; the entry is deleted.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. The workaround path was a file that no longer exists.
