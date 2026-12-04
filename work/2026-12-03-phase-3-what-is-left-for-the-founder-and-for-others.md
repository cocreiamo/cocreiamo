---
id: "2026-12-03-phase-3-what-is-left-for-the-founder-and-for-others"
scope: infrastructure
title: "Phase 3 of the migration epic: what is left, who does it and why"
type: work-item
state: done
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-12-03"
closed: "2026-12-03"
origin: epic `2026-12-03-epic-migration-to-the-operating-model`, phase 3
labels: []
satisfies: none
satisfies-reason: "A list of what remains of a phase; each item has its own record or owner."
---

# Phase 3: what is left

## Description

Read from this repository's code and records on 2026-12-03.

- **Item 3, the guard**: `workflows:check` is now the shared task (actionlint, zizmor and the guard checks); it found nothing, and is in `check`.
- **Item 4, `gaps.toml` is `work/`**: done here: ten problem reports named `gap-nnn`, the workarounds name their code, the test reads them (R5). Left, with a dependency: the requirements as one file each with `@Source`. It needs the source kind "ADR" in the shared library, which is being added in `.github`; until it exists the requirements stay in `model/infrastructure.sysml`, whose sources are `// Source: ADR n.` lines. Then: split the model, add `satisfies` to the work items, run `requirements:trace`.
- **Item 5, the issues**: every issue of the repository has a record; the deletion and turning issues off wait for the founder, and for the pull request that exports the product's issues (anima #150, open on 2026-12-03).
- **Item 6, the assistant App and the Telegram bot** (all by the founder): the App `cocreiamo-ai-assistant` is described in `apps/` and is created and not installed (`configured-by-hand.yaml`); the founder installs it on the repositories that have a `work/`, accepts the permissions of the three Apps (no API does it, GAP-010), and generates the key, which stays on the assistant's host. Nothing here names the Telegram bot or the router: the router is the record `2026-12-03-operating-model-23-router-in-actions-delivering-to-openclaw` of the architecture repository, not built; the secret that holds the bot's token is set by the founder with a command they run, never read by an agent, once the router's repository exists. The apply of the bootstrap and of the Apps' permissions is the founder's.
- **Exit**: the three Apps exist (the coordinator one is gone from the code; its deletion on the platform was the founder's, 2026-12-03); issues are not yet off; the backlog is `work/`; the guard checks are green.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): created.
- 2026-12-03, platform / drift-issues-reqs (sonnet): closed. Item 4 is done: the requirements are one file each with `@Source` in `requirements/`, the work items name what they satisfy, and `requirements:trace` runs in `check`. Item 5 is done in code: the drift check no longer opens issues, Renovate's dashboard is off, and the repository settings turn issues off; the two dashboard issues (#116, #22) vanish with the setting. Item 6 stays the founder's and is carried by `2026-12-03-activate-the-approval-of-applies-by-the-pipeline.md` and `2026-12-03-notify-the-drift-pull-request-on-the-assistants-channel.md`.
