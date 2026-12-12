---
id: "2026-12-06-ephemeral-kubernetes-clusters-test-what-runs-on-kubernetes"
scope: infrastructure
title: "Ephemeral Kubernetes clusters test what will run on Kubernetes"
type: work-item
state: dropped
closed: "2026-12-12"
created: "2026-12-06"
satisfies: [eachRunThatTestsAComponentForAClusterUsesAClusterOfItsOwn]
owner: platform
author: copilot / parent-session (opus) from cocreiamo
links: []
value: 3
time-criticality: 1
risk-reduction: 5
size: 8
---

# Ephemeral Kubernetes clusters test what will run on Kubernetes

## Description

A cluster created inside the runner (kind or k3d) for each run tests the operators, charts and admission rules of the platform as production would run them, and is gone after the run. Condition to start: the first component that runs on Kubernetes (Anima on Cozystack).

State `future`: asked by the founder on 2026-12-06 («restato non ora, ma apri in backlog o comunque fai requisito ancora non coperto»).

## Log

- 2026-12-06, copilot / parent-session (opus): recorded at the founder's word; nothing is started.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirement `eachRunThatTestsAComponentForAClusterUsesAClusterOfItsOwn` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). reopen together with Cozystack
