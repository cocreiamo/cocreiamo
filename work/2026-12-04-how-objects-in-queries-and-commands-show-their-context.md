---
id: "2026-12-04-how-objects-in-queries-and-commands-show-their-context"
scope: anima
title: "How objects in queries and commands show which context owns them"
type: work-item
state: dropped
owner: platform
author: platform / anima-requirements (opus)
priority: normal
created: "2026-12-04"
satisfies: none
satisfies-reason: "an open design question, to be answered by the founder before a requirement is written"
links: []
touches: []
value: 5
time-criticality: 2
risk-reduction: 3
size: 2
---

# How objects in queries and commands show which context owns them

## Description

Every database has the schemas `queries` and `commands`, which hold the views and the procedures of all its contexts. A reader of an object there must be able to tell which context owns it, and the gateway and the grants must be able to tell too.

The naming is to be decided by the founder, with one recommendation first. Options to weigh: a prefix with the context name (`<context>_<object>`), a comment or a catalogue table that records the owner, or both. Done when the founder has decided and the decision is written as a requirement in `requirements/` (feature `security-boundaries` or `api`).

## Log

- 2026-12-04T00:00Z opened by platform / anima-requirements (opus)
- 2026-12-11, platform / anima-requirements lane (sonnet): dropped. The founder withdrew every requirement of Anima on 2026-12-11 («tutti i requisiti di anima ad oggi … non ci servono più, tutto anima lo ricomincio quindi tutti i requisiti sono sbagliati ad ora»); the features this question refined left the folder (decision 2026-12-11-the-requirements-of-anima-are-withdrawn-and-anima-restarts-from-scratch).
