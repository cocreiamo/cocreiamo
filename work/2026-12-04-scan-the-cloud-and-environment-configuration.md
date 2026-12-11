---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "from the gap report against OpenSSF Scorecard, Best Practices, SLSA and OWASP DSOMM of 2026-12-04; the requirements it serves are named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["infrastructure/**", ".devcontainer/**"]
value: 3
time-criticality: 2
risk-reduction: 5
size: 3
---

# Scan the cloud and environment configuration

## Description

A configuration scanner over `infrastructure/` and `.devcontainer`, a secret scan of the built Worker bundles, and the drift schedule turned back on after the credentials round. Closes four DSOMM activities of testing configuration and artefacts.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
- 2026-12-04T13:00Z copilot / parent-session (opus): trivy.yml added (SARIF to code scanning) and infrastructure/.trivyignore (reason and expiry beside each entry); the folder check already ran trivy config through the root pin of the tool, so mise.toml and mise.lock of the folder are unchanged. Remaining: .devcontainer, secret scan of Worker bundles, drift schedule; left open
