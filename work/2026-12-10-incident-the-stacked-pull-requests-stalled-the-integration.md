---
id: "2026-12-10-incident-the-stacked-pull-requests-stalled-the-integration"
scope: .
title: "Incident: the pull requests stacked on the typed migration stalled the integration into main"
type: incident
state: done
owner: enabling
author: "coordinator session"
priority: high
created: "2026-12-10"
closed: "2026-12-11"
---

# Incident: the pull requests stacked on the typed migration stalled the integration into main

## Description

Severity: medium: impact on the whole delivery flow of both monorepos for about a day; urgency high, every open change was blocked.

Recorded late, on 2026-12-11. The rule asks for the record before any fix, and it was not written on time. That is itself one of the causes in the postmortem.

## Log

- 2026-12-10, day: about 15 pull requests were stacked on the branch of #146 instead of main. Lanes merged one another's branches, and the faults of one spread to the others (coverage, a missing lock file, a test outside Bazel, an HSTS precondition).
- 2026-12-10, day: many jobs failed on the hourly GitHub API allowance that every run of the repository shares.
- 2026-12-10 23:38 UTC: the queue ejected #146 on 504 errors from GitHub release downloads (the SysML pilot and tar). It was requeued after the downloads recovered.
- 2026-12-11 00:13 local: #146 merged, squashed by the queue. Every stacked branch turned CONFLICTING.
- 2026-12-11 night: a reconcile commit (main's tree, both histories as parents) was merged into 14 branches. 5 needed manual resolution. The first resolution of the in-house register put seeds back over the census verdicts on two branches; a key-by-key three-way merge restored them.
- 2026-12-11 morning: in the queue, a flaky test (`test_R11_toml_files_formatted_detects_violation`) ejected #157 and its group. A merge then made four other pull requests CONFLICTING on the shared register and the generated files.
- 2026-12-11: the founder asked for an audit and approved the to-be flow plan. The protections are below.
