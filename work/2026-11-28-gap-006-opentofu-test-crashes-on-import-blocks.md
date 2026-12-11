---
id: "2026-11-28-gap-006-opentofu-test-crashes-on-import-blocks"
scope: infrastructure
title: "GAP-006: The OpenTofu test command crashes on a configuration with an import block"
type: problem-report
state: open
owner: platform
author: platform / phase-3-work-records (opus) from infrastructure
created: "2026-11-28"
closed: null
origin: gaps.toml GAP-006, moved to a work record on 2026-12-03
labels: [gap]
touches: ["bootstrap/terragrunt.hcl"]
value: 2
time-criticality: 1
risk-reduction: 2
size: 3
---

# GAP-006: The OpenTofu test command crashes on a configuration with an import block

Known gap of an adopted component or platform. A workaround in the repository names this record by its code GAP-006.

## Description

The test command crashes on a configuration that contains an import block when the provider is simulated ("Importing is not supported in testing context").

## Evidence

- Component: OpenTofu.
- Version: 1.13.10.
- Impact: A unit that adopts existing resources could not be tested without credentials.
- Workaround: bootstrap/terragrunt.hcl
- Upstream: not reported
- Closed when: The test command plans a configuration with import blocks against a simulated provider.

## Log

- 2026-12-03, platform / phase-3-work-records (opus): moved here from `gaps.toml`, entry GAP-006; the entry is deleted.
