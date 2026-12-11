---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: shared
satisfies: none
satisfies-reason: "the requirement it serves, hostedRunsRestrictOutboundTraffic, is named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-adopt-the-security-workflows-of-the-gap-report.md",
  ]
touches: [".github/workflows/**"]
value: 3
time-criticality: 2
risk-reduction: 8
size: 3
---

# Move the runner hardening from audit to block

## Description

Every job of every workflow starts with `step-security/harden-runner` in `egress-policy: audit` (requirement `everyJobHardensItsRunnerFirst`). After a few weeks of runs, read the destinations each job reached (the insights of the audit), write them as `allowed-endpoints` per job, and change the policy to `block`, one workflow at a time, the checks first and the deploys last. A destination that is not declared must fail the job, so each workflow is exercised once in `block` before the next. Closes `hostedRunsRestrictOutboundTraffic` (still in `shared/tests/pending.toml`) and the Scorecard and DSOMM items on restricted outbound traffic.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus) with the audit step in every job (decision 2026-12-04-adopt-the-security-workflows-of-the-gap-report); the run history that feeds the block list begins once the organization's list of allowed actions is applied
