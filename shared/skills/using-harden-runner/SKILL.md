---
name: using-harden-runner
description: "Use when adding, configuring or tightening the first step of a workflow job that hardens its runner (StepSecurity Harden-Runner): audit and block, the allowed endpoints, moving from audit to block with the insights of past runs, and what is known of its telemetry."
metadata:
  family: technology
  paths: ".github/workflows/**"
---

# Using Harden-Runner

What the action does on a hosted runner and how a job moves from watching its network to restricting it. Every rule is read from the documentation of the vendor (sources below) unless it says observed or `Unverified:`. That every job runs it first is a check of this repository (`requirements/every-job-hardens-its-runner-first.sysml`).

## Use this when

- Adding the step to a job, or changing its inputs.
- Moving a job from `audit` to `block`.
- A run fails or hangs in the step itself, or its insights page does not load.

## Rules

1. **Set `egress-policy` always, never rely on the default.** The action declares `egress-policy` with a default of `block` ("can be either audit or block"), while its readme shows only `audit`: a step with no value would block, with an empty `allowed-endpoints`. Our jobs say `audit` or `block` in the step.
2. **`audit` watches, `block` restricts.** In audit the outbound calls of the job are logged ("without blocking") and shown on the insights page of the run. In block, with `allowed-endpoints`, "any outbound calls not on the allowed list will be blocked". `allowed-endpoints` is read only when the policy is `block`; `denied-endpoints` names endpoints to deny.
3. **A list of known-malicious domains and addresses (the global block list) is enforced even in audit**, and allowing an indicator's domain does not override it. The protections of the secure registry for packages also apply in audit mode: `egress-policy` controls the monitoring of the network only.
4. **Our jobs stay in audit for now, by the founder's decision of 2026-12-09, and a new outbound destination must raise an alert** (the action is pinned at v2.24.0 by commit). Audit stops nothing that is not on the global block list: a job in audit is observed, not protected, so the alert is what makes it watched.
5. **How an alert is raised in audit, read from the vendor.** For each job the vendor builds a baseline of the destinations the job contacted in past runs ("Learning" while it is built). Detection of an outbound call that departs from the baseline works "even in `egress-policy: audit` mode", turns on after 100 runs of the job by default (settings: a number of runs or of days), and then flags the call as anomalous and "triggers real-time alerts". Until the baseline is stable no destination is anomalous: the first 100 runs of a job raise nothing. An expected destination gets a suppression rule. Detection events include New-Outbound-Network-Call and HTTPS-Outbound-Network-Call. Alerts leave by email, Slack or Microsoft Teams (Settings, Notifications: a profile with a destination and the events; Slack by webhook or by an app) and by webhook or S3 integration (admin console, Integrations, up to ten webhooks). It needs the StepSecurity backend: the telemetry of the step (rule 8) and the StepSecurity GitHub App, whose calls to GitHub are "authorized by the StepSecurity GitHub App you install" (the page of the App asks Actions read, Code write, Pull requests write and Workflows write, to open pull requests that fix workflow files; the documentation does not say that alerts need it). The Community tier does not support private repositories. Unverified: whether anomaly detection and notifications are free on a public repository (no page read names a tier for them), who must sign in to StepSecurity to set a profile, and whether an alert is raised for a destination first seen after the baseline is stable but while a run has failed to send telemetry.
6. **Move a job from audit to block in three steps, from the evidence of the runs.** (a) Run the job in audit and open the insights link of the build log or of the job summary. (b) In the Recommendations tab read the block policy suggested from the outbound calls of the current and past runs of that job. (c) Write it in the workflow as `allowed-endpoints`, or fetch it from the policy store (`use-policy-store: true` with an `api-key`) so that the workflow file does not change. Start a policy applied by pattern in audit, review its findings, then switch it to block. A job that has run few times has a thin baseline: run it on each of its paths (a pull request, a merge, a schedule) before it blocks.
7. **An allowed endpoint is a domain, a wildcard domain or an IPv4 address with a port**, as the policy store takes them: `api.github.com:443`, `*.googleapis.com:443`, `1.1.1.1:*`; the port is required (`*` for any), and a scheme, a path, a CIDR range, an IPv6 address or an entry without a port is rejected; an exact host entry overrides the wildcard for that host. Unverified: that the input `allowed-endpoints` of the action takes the same form (its description is one sentence; the pages read give the format for the policy store).
8. **Telemetry goes to the vendor's API, and what a job does when it cannot be reached is not documented.** `disable-telemetry` (default false) stops it, only with `block`, and only on the community tier; self-hosted runner deployments always send it; on the enterprise tier notifications and insights depend on it, so disabling it is not recommended. Observed on 2026-12-09: the telemetry endpoint sometimes times out. Unverified: whether a job then fails, waits or goes on, and whether the policy is applied; the pages read say nothing of a timeout, a fail-open or a fail-closed. Until a run is read for it, treat a timeout in the step's log as a defect to look at, not as a finding about the job; the class of the failure is in `skills/triaging-a-failed-run/SKILL.md`.
9. **Sudo and containers can be taken from the runner account** (`disable-sudo-and-containers`; `disable-sudo` is deprecated in its favour), and file monitoring turned off (`disable-file-monitoring`). We use neither; a job that needs sudo or containers does not set them.
10. **A policy by name needs the `id-token: write` permission** (`policy` input), and the policy store needs an `api-key`: a secret that the job reads (`skills/using-github-actions/SKILL.md`).

## Questions to answer before proposing

- Does the step set `egress-policy` itself, and is the value the one the job needs?
- Is the list of endpoints taken from the insights of runs of every path of the job, not from one run?
- What does the job do when the vendor's API does not answer, and was that read in a run?

## Where the result goes

The first step of each job in `.github/workflows/`; the list of endpoints beside it. Related skills: `using-github-actions`, `using-github-apps`.

## Sources

- https://github.com/step-security/harden-runner: the readme of the action: audit in the examples, the global block list, the domain allowlist. Read 2026-12-09, Harden-Runner version v2.24.0 pinned (latest release of 2026-12-02).
- https://raw.githubusercontent.com/step-security/harden-runner/main/action.yml: every input of the action with its default. Read 2026-12-09, Harden-Runner version v2.24.0.
- https://docs.stepsecurity.io/harden-runner: audit and block, the recommended policy of the insights, the policy store, `disable-telemetry`. Read 2026-12-09, Harden-Runner version v2.24.0.
- https://docs.stepsecurity.io/github-actions/harden-runner/workflow-runs.md: the `disable-telemetry` section. Read 2026-12-09, Harden-Runner version v2.24.0.
- https://docs.stepsecurity.io/github-actions/harden-runner/policy-store.md: the form of an allowed endpoint and the move from audit to block of a policy. Read 2026-12-09, Harden-Runner version v2.24.0.
- https://docs.stepsecurity.io/github-actions/harden-runner/harden-runner-installation.md: the installations and the runner job hooks; nothing on failure behaviour. Read 2026-12-09, Harden-Runner version v2.24.0.
- https://docs.stepsecurity.io/workspace/settings/notifications.md: the channels of the detection notifications and the Harden-Runner events, anomalous outbound calls included. Read 2026-12-09, Harden-Runner version v2.24.0.
- https://docs.stepsecurity.io/administration/admin-console/integrations/sample-detection-events.md: the types of detection events and the S3 and webhook delivery (the last 26 thousand characters unread). Read 2026-12-09, Harden-Runner version v2.24.0.
- https://docs.stepsecurity.io/administration/admin-console/integrations/webhook-integration.md: the webhook integration of events. Read 2026-12-09, Harden-Runner version v2.24.0.
- https://github.com/apps/step-security: the permissions the StepSecurity GitHub App requests. Read 2026-12-09, version none (hosted App).
