---
id: "2026-12-06-every-night-the-last-postgresql-backup-is-restored-and-checked"
scope: infrastructure
title: "Every night the last PostgreSQL backup is restored and checked"
type: work-item
state: future
created: "2026-12-06"
satisfies: none
satisfies-reason: "A requirement not covered yet: it is written when this item opens, from the description below."
owner: platform
author: copilot / parent-session (opus) from cocreiamo
links: []
---

# Every night the last PostgreSQL backup is restored and checked

## Description

Each night the last backup of each PostgreSQL database is restored into a throwaway PostgreSQL in the runner and checked: it starts, the schemas and row counts match the manifest of the backup, and a sample of queries answers. A backup never restored is not a backup. Condition to start: the first PostgreSQL database of an application built on Anima.

State `future`: asked by the founder on 2026-12-06 («restato non ora, ma apri in backlog o comunque fai requisito ancora non coperto»).

## Log

- 2026-12-06, copilot / parent-session (opus): recorded at the founder's word; nothing is started.
