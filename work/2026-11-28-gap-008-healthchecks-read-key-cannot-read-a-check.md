---
id: "2026-11-28-gap-008-healthchecks-read-key-cannot-read-a-check"
scope: infrastructure
title: "GAP-008: A read-only Healthchecks key cannot read a check back"
type: problem-report
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-11-28"
closed: null
origin: gaps.toml GAP-008, moved to a work record on 2026-12-03
labels: [gap]
touches: ["monitoring/terragrunt.hcl"]
value: 1
time-criticality: 1
risk-reduction: 1
size: 3
---

# GAP-008: A read-only Healthchecks key cannot read a check back

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-008.

## Description

A key that only reads lists the checks without the identifier that the provider reads a check by, and cannot list the integrations at all.

## Evidence

- Component: healthchecks.io.
- Version: API v1, observed on 2026-11-28 with provider kristofferahl/healthchecksio 2.3.0.
- Impact: The identity that plans sees a check that exists as missing, so the unit would show a difference at every plan and every drift check.
- Workaround: monitoring/terragrunt.hcl
- Upstream: not reported
- Closed when: A key that only reads can read a check by its identifier, or the provider reads a check by the key the service gives to such a key.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-008; the entry is deleted.
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (major): Finding: because of this gap the unit `monitoring/` is left out of what the pipeline compares, so the one heartbeat that watches the drift check is itself unwatched: a change made in the console, or a deleted check, shows at no plan. See `heartbeats-for-every-scheduled-run`; a way is to adopt the check through a key with the permission to read it and then put the unit back.
