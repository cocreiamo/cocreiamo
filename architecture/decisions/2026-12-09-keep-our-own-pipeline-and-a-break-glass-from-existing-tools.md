---
id: "2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools"
date: "2026-12-09"
decided: "Two recommendations of the copilot, approved together. (1) No drift or pipeline tool is adopted: plan, apply and drift stay our own GitHub Actions workflows around Terragrunt (ADR 0023 of infrastructure/, accepted), and our drift glue is covered by tests of its failure cases. (2) The break-glass of the owners is built from existing tools, not written by us: a skill written from the vendors' documentation first, then a pull-request-only bypass of the rulesets for the owners' role, temporary grants on Google Cloud through its Privileged Access Manager, an alert opened from the organization's audit log on every bypass, and a test of the break-glass every three months."
words: "«si ok come raccomandi  per entrambi.»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Adopt OpenTaco without a backend for the whole pipeline: not chosen, without its orchestrator it ignores pushes to main, needs the Terragrunt projects listed by hand, does not queue runs and writes plan text to public logs (ADR 0023)."
  - "Adopt a drift tool (Terramate, Gruntwork, Driftive, tofu-check, tfaction): not chosen, each fails one of no third party, Terragrunt with our cache, or plan detail kept out of public logs, and the most any removes is 232 lines (ADR 0023)."
  - "A break-glass of our own scripts: not chosen, the platforms already give a bypass list with a log, temporary grants and an audit log."
applied_in:
  - "infrastructure/docs/adr/0023-drift-and-pipeline-tools-are-not-adopted.md"
recorded_by: copilot
---

## Decision

1. **Our pipeline stays.** ADR 0023 of `infrastructure/` is accepted: no drift or pipeline tool is adopted. The drift glue that stays ours gets a test of each failure case, seen failing before it is trusted.
2. **Break-glass from existing tools.** First a skill written from the documentation of GitHub (ruleset bypass), Google Cloud (Privileged Access Manager) and the vendors' emergency-access guidance, with its sources; then one pull request of `infrastructure/` with the bypass of the owners' role in pull-request mode, the temporary grants, the alert from the audit log, and the quarterly test in the review cycle. The apply is approved after the founder reads its summary.
