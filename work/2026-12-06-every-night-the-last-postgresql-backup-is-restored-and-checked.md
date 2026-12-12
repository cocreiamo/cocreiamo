---
id: "2026-12-06-every-night-the-last-postgresql-backup-is-restored-and-checked"
scope: infrastructure
title: "Every night the last PostgreSQL backup is restored and checked"
type: work-item
state: dropped
closed: "2026-12-12"
created: "2026-12-06"
satisfies:
  [
    eachNightTheLastBackupIsRestoredIntoAThrowawayDatabase,
    aRestoredBackupMatchesItsManifest,
  ]
owner: platform
author: copilot / parent-session (opus) from cocreiamo
links: []
value: 8
time-criticality: 1
risk-reduction: 13
size: 5
---

# Every night the last PostgreSQL backup is restored and checked

## Description

Each night the last backup of each PostgreSQL database is restored into a throwaway PostgreSQL in the runner and checked: it starts, the schemas and row counts match the manifest of the backup, and a sample of queries answers. A backup never restored is not a backup. Condition to start: the first PostgreSQL database of an application built on Anima.

State `future`: asked by the founder on 2026-12-06 («restato non ora, ma apri in backlog o comunque fai requisito ancora non coperto»).

## Log

- 2026-12-06, copilot / parent-session (opus): recorded at the founder's word; nothing is started.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirements `eachNightTheLastBackupIsRestoredIntoAThrowawayDatabase`, `aRestoredBackupMatchesItsManifest` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). the founder said there is no PostgreSQL in production today (2026-12-12)
