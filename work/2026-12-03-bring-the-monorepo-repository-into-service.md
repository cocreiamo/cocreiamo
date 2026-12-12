---
id: "2026-12-03-bring-the-monorepo-repository-into-service"
scope: infrastructure
title: "Bring the monorepo repository into service: push its history, enforce its rule, reach it with the Apps"
type: change-request
state: dropped
owner: platform
author: platform / monorepo-repository (opus)
created: "2026-12-03"
closed: "2026-12-12"
origin: founder decision of 2026-12-03 (monorepo; the repository is created through code)
labels: []
value: 13
time-criticality: 8
risk-reduction: 8
size: 2
---

# Bring the monorepo repository into service: push its history, enforce its rule, reach it with the Apps

The code creates `cocreiamo/cocreiamo` empty (no initial commit, no licence file: the content sets it) and describes its main rule without enforcing it (`history_pending_repositories` in `source-control/rules.tf`), because a rule that asks for a pull request refuses the first push of a history.

To do, after the apply that creates it:

1. Push the migrated history to `main` (a person's step, or the session acting in the founder's stead; say so in the log).
2. Remove `cocreiamo` from `history_pending_repositories` by pull request: the rule becomes active.
3. Add `cocreiamo` to the installations of the Apps `cocreiamo-updates`, `cocreiamo-ai-author`, `cocreiamo-ai-reviewer` and `cocreiamo-ai-assistant`: only a person's sign-in changes which repositories an installation reaches (GAP-010).
4. Add the shared checks to its main rule and open its queue when its first workflow reports them (record `2026-12-03-require-the-shared-checks-on-the-repositories-that-lack-them`).
5. Confirm the dependency graph of the repository is on (the organization default for new repositories is on; the repository setting is not readable by the code).
6. Close when a run of the workflow of updates finds the repository and the rule is active.

## Log

- 2026-12-03, platform / monorepo-repository (opus): created with the pull request that creates the repository.
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (info): Checked on 2026-12-09: steps 1, 2 and 4 are met (history pushed, the rule on the main branch active and requiring the shared check and the queue). Steps 3, 5 and 6 need the founder's confirmation in chat (installations of the Apps, the dependency graph, a run of the updates workflow that finds the repository); the updates workflow still fails on its schedule (see the record on scheduled runs). Proposal: close once the founder confirms step 3.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the infrastructure and pipeline decisions behind it changed or its subject is gone), founder's approval of 2026-12-12 («si per tutto come consigli»).
