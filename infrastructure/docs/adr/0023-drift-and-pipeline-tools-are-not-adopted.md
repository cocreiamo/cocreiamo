---
number: 23
title: "No drift or pipeline tool is adopted; the drift check stays our own workflow"
status: accepted
accepted: 2026-12-09
date: 2026-12-09
decision-makers:
  - founder
---

# No drift or pipeline tool is adopted; the drift check stays our own workflow

## Context and Problem Statement

[ADR-0007](0007-pipeline-without-an-orchestrator.md) rejected orchestrators for the whole pipeline because of servers, third-party clouds that can start an apply, and write credentials reachable from unmerged code. [ADR-0010](0010-updates-and-drift.md) rejected "an orchestrator for drift" in one line, without reading any drift feature. The founder asked to judge every adoptable tool again for the drift check alone, which needs only the read-only `plan` identity, on a schedule, from `main`; and, as a second question, whether OpenTaco without a backend could be the whole pipeline.

Facts below were read from each project's own documentation or repository on 2026-12-09 (the URL is given with each). A fact marked "not read" was not found on the pages that were read; nothing is from memory, and no tool was run.

## Decision Drivers

- The drivers of ADR-0007: no server, no third-party service holding access, as little code of our own as possible, write credentials never reachable from unmerged code.
- The repository is public: only addresses and actions are public, the detail is encrypted ([ADR-0008](0008-plan-visibility.md)).
- Terragrunt units run with `terragrunt run --all`, the offline provider cache and OpenTofu.
- A drift becomes a pull request that adds a problem report, written by the App that proposes updates; the repository keeps no issues ([ADR-0010](0010-updates-and-drift.md), amended).

### Our drift glue today (counted on 2026-12-09)

| Piece                                                                 | Lines | Only drift?                                                    |
| --------------------------------------------------------------------- | ----- | -------------------------------------------------------------- |
| `.github/workflows/drift.yml`                                         | 152   | yes                                                            |
| `infrastructure/mise-tasks/pipeline/drift-report` (the report writer) | 80    | yes                                                            |
| `pipeline/plan`                                                       | 96    | no: also the plan of a pull request and of a merge             |
| `pipeline/lib.sh` (sign in, credentials, seal)                        | 84    | no                                                             |
| `pipeline/summary.jq`                                                 | 26    | no (the ADR-0008 summary)                                      |
| `pipeline/leak-check`                                                 | 130   | no (searches public logs for values)                           |
| `pipeline/heartbeat`                                                  | 20    | no (tells the monitor outside the platform that the check ran) |

The most a drift tool can remove is the first two rows, 232 lines. The other 356 lines serve the plan and apply too, and the ADR-0008 summary and the heartbeat are needed whatever runs the plan.

## Considered Options

- Our own workflow, as today
- Terramate CLI
- OpenTaco (Digger) drift mode, without a backend
- OpenTaco with its backend
- Gruntwork Pipelines / Terragrunt Scale drift detection
- Driftive
- `dflook/terraform-github-actions` (`tofu-check`)
- `tfaction` (found while searching)
- Spacelift and env0
- OpenTaco without a backend as the whole pipeline (second question)

## Decision Outcome

Chosen option: "Our own workflow, as today", because no tool meets criteria 1 to 4 together, and the closest candidates would remove at most 232 lines at the price of a new dependency that bypasses `pipeline:plan`. This is a recommendation for the founder to accept or reject.

1. Keep `drift.yml`, `drift-report` and the shared tasks. Re-judge only if a tool appears that runs our `pipeline:plan` and only writes the report.
2. Do not adopt OpenTaco as the whole pipeline: see the last section. The documentation read does not show the properties ADR-0006 needs.
3. This ADR is the record of the evaluation, so the question is not asked again without new facts. If accepted, the one-line rejection in ADR-0010 points here.

### Consequences

- Good, because nothing new holds access and the ADR-0008 summary stays the only public output.
- Good, because the drift report keeps its one-pull-request shape, signed by the App.
- Bad, because 232 lines of drift-only glue stay ours to keep current.
- Bad, because there is no per-resource history and no notification beyond the pull request and the heartbeat.

### Confirmation

Nothing is built by this ADR.

## Pros and Cons of the Options

Criteria: (1) no server and no third-party service holding access; (2) Terragrunt units, offline provider cache, OpenTofu; (3) no resource value in public logs; (4) opens or updates a work item or pull request by itself; (5) lines removed; (6) maturity; (7) what it adds.

### Our own workflow, as today

- Good on (1) to (4): it is `pipeline:plan`, the encrypted plan, the `jq` summary and a pull request opened by the App.
- Bad on (5): nothing removed.
- Bad on (7): no history per resource.

### Terramate CLI

Read: https://github.com/terramate-io/terramate, https://terramate.io/docs/cli/automation/github-actions/drift-check-workflow, https://terramate.io/docs/cli/cmdline/run, https://terramate.io/docs/cloud/drift/synchronization-from-cli, https://terramate.io/pricing (all 2026-12-09); `gh api` of the repository (2026-12-09).

- (6) Good: MPL-2.0; v0.17.4 released 2026-11-09; 3.6k stars; pushed 2026-12-09; "We maintain all code in-house" (the company `terramate-io`).
- (2) Good: the blueprint has a Terragrunt variant (`--terragrunt`, `terragrunt plan -out`) and an OpenTofu one. Bad: it works on Terramate stacks, a configuration beside each unit (whether it can be derived from our units was not read), and the blueprint installs its own Terragrunt, not our offline cache and mise tasks.
- (1) Bad: "Terramate Cloud support is required for those workflows at the moment"; `--sync-drift-status`, `--tofu-plan-file` and `--status` are "only available when connected to Terramate Cloud". That is a third-party service, signed in by OIDC, receiving drift status and logs.
- (3) Bad: the sync sends "the drift status and logs"; resource-level changes only with a plan file. What the cloud does with the logs was not read.
- (4) Bad: the blueprint opens no issue and no pull request; it reports to the cloud and Slack. The report stays ours.
- (5) Removes none of the 232 lines.
- (7) Good: when a drift began and how long a stack stayed drifted, Slack alerts, an optional reconcile step. Community tier free: 2 users, 1,000 resources, 30 days of data; Teams $449 a month. What we lack, kept in the third party's service.

### OpenTaco (Digger) drift mode, without a backend

Read: https://docs.opentaco.dev/ce/drift/backendless-github-actions.md, https://docs.opentaco.dev/ce/drift/github-issues.md, https://docs.opentaco.dev/ce/drift/backendless-troubleshooting.md, https://github.com/diggerhq/digger (2026-12-09).

- (1) Good: the page says the mode is for "drift detection to run only in GitHub Actions with no OpenTaco application dependency"; the sample uses `mode: drift-detection` and `no-backend: true` on a cron and `workflow_dispatch`.
- (6) MIT; 5.1k stars; pushed 2026-12-04; the latest version tag found is v0.6.155 of 2026-10-30 (`gh api`). Bad: still 0.x; the pages do not name maintainers beyond "Digger" the company.
- (2) Not read: the drift pages do not say how projects are found, or whether `terragrunt run --all` or our cache apply. The Terragrunt page says project generation "happens in the backend" (see the last section), which suggests listing every unit by hand.
- (3) Not read: the drift pages do not say what is logged or whether plan text enters the issue; they say the issue "records the project(s) with drift".
- (4) Partly: a GitHub Issue (`INPUT_DRIFT_GITHUB_ISSUES: 'true'`). The repository keeps no issues, so the pull request stays our glue. Updating or closing the issue was not read. A search result listed GitHub Issues as an enterprise feature while the community pages read above document it; the disagreement stays open.
- (5) At most the report writer, and only if issues were accepted; `drift.yml` stays.
- (7) Slack alerts.

### OpenTaco with its backend

Read: https://docs.opentaco.dev (2026-12-09).

- Bad on (1), as in ADR-0007: an orchestrator service and a database, or the vendor's cloud. Nothing found changes that.

### Gruntwork Pipelines / Terragrunt Scale drift detection

Read: https://docs.gruntwork.io/2.0/docs/pipelines/concepts/drift-detection, https://docs.gruntwork.io/2.0/docs/pipelines/guides/running-drift-detection, https://terragrunt.com/terragrunt-scale (2026-12-09); a search result on the subscription terms (that page was not opened).

- (6) Bad: not open source. Pipelines is described as a binary downloaded with a Gruntwork subscription, access ending with it (search result, not verified on the page). The pricing page does not state the licence.
- Price: Free up to 25 units; Team from $500 a month with a 200-unit limit; drift detection is listed as a Team feature (https://terragrunt.com/terragrunt-scale). Our unit count was not made for this ADR.
- (1) Authentication through the vendor's GitHub App or a token: the pages read do not say which a Team plan needs.
- (4) Opens a pull request on the branch `drift-detection` and "updated or replaced" while unmerged. Bad: "Merging the pull/merge request triggers a `terragrunt apply`", an apply outside our approval ([ADR-0021](0021-the-pipeline-approves-an-apply-that-has-no-destroy-and-no-one-way-door.md)).
- (2), (3) Terragrunt yes; OpenTofu and plan text in logs not read.
- (5) Would replace both pieces but brings its own apply path, which ADR-0007 refused.

### Driftive

Read: https://github.com/driftive/driftive (README), `gh api` (2026-12-09).

- (6) Apache-2.0; v0.35.0 released 2026-12-02; 36 stars; 4 contributors. Small and young.
- (1) Good: a CLI, Docker image or GitHub Action; needs a GitHub token (issues) and a Slack webhook (Slack). No hosted service on the page.
- (2) Supports Terraform, Terragrunt (>= 0.73.0) and OpenTofu (>= 1.6.0), analyses projects concurrently. Bad: it runs its own plan per project; `terragrunt run --all`, our provider cache and our encrypted plan were not read and are probably bypassed.
- (3) Not read: `--stdout` "log state drifts to stdout (default: true)"; what the plan prints was not read.
- (4) A GitHub issue per drift, an optional summary issue, `close_resolved: true`, `max_open_issues`. Issues, not a pull request.
- (5) Would remove the report writer, but then the plan runs twice (our `pipeline:plan` for the pull request and Driftive for drift), and drift would no longer share the encrypted plan.
- (7) Slack, automatic closing of resolved issues.

### `dflook/terraform-github-actions` (`tofu-check`)

Read: https://github.com/dflook/terraform-github-actions and its `tofu-check` README (2026-12-09); `gh api`.

- (6) v3.1.3 released 2026-11-10; 998 stars; one user as owner; GitHub detected no licence.
- (2) Bad: a single root module per call (`path`); Terragrunt not mentioned.
- (3) Not read.
- (4) Fails the job and sets `failure_reason: changes-to-apply`; no issue or pull request.
- (5) Removes nothing.

### `tfaction`

Read: https://suzuki-shunsuke.github.io/tfaction/docs/drift-detection (2026-12-09); `gh api`.

- (6) MIT; v2.4.0 released 2026-12-09; 409 stars; one maintainer's account.
- (4) One GitHub issue per root module, reused and closed when clean; plan and apply results posted as comments on the issue (a public place here); not a pull request.
- (2) Terragrunt: that page links to another page, not read.
- (5) A whole pipeline framework, so it conflicts with ADR-0007.

### Spacelift and env0

Read: https://docs.spacelift.io/concepts/stack/drift-detection (2026-12-09). The env0 page redirected to another host and was not read.

- Bad on (1): Spacelift runs drift as proposed runs of a stack it hosts ("Drift detection only works on private workers", with the access of a normal run). Hosted platforms hold the access that ADR-0007 refuses to give; env0 was not read.

## OpenTaco without a backend as the whole pipeline

Read on 2026-12-09: https://docs.opentaco.dev/ce/howto/backendless-mode.md, https://docs.opentaco.dev/ce/howto/apply-on-merge.md, https://docs.opentaco.dev/ce/howto/using-terragrunt.md, https://docs.opentaco.dev/ce/reference/terragrunt-parsing.md, https://docs.opentaco.dev/ce/features/pr-level-locks.md, https://docs.opentaco.dev/ce/features/plan-preview.md, https://docs.opentaco.dev/ce/howto/plan-artifacts.md; `gh api` of `diggerhq/digger`.

(a) Apply on push to main, with write credentials in an Environment only main enters. Possible on paper, not shown. The documented apply on merge is a commit to the default branch: `on_commit_to_default: [digger apply]` in `digger.yml`, with `disable_digger_apply_comment: true` and `disable_digger_apply_status_check: true` to turn off the other apply paths. The page does not say it works with `no-backend: true`, and says nothing of credentials. The backendless page itself tells to add the `issue_comment` trigger, the one that applies from a comment before the merge. A workflow with only a `push` trigger and the `apply` Environment is conceivable; it would have to be tested. The classification of ADR-0021 and the plan reuse between jobs are not offered.

(b) Terragrunt project generation without the backend. At best manual. The Terragrunt page says "the generation happens in the backend where no access to SOPS variables exist", and recommends listing projects by hand (`terragrunt: true` per project) because dynamic generation "may be deprecated". The parsing reference does not say which component runs it. Today Terragrunt itself works out the affected units and their order; by hand we would list every unit and lose that.

(c) Locking and concurrency. The backendless page says "No concurrency; all plans / applies need to run sequentially", "Clashing applies from other jobs will fail as they cannot be queued", and the action "starts on every push or comment". Locks live in a DynamoDB table, a GCP bucket or Azure tables of our own; `pr_locks: false` turns them off. Our `concurrency` group queues runs and never cancels one in progress (ADR-0007, point 6); the tool makes a clash fail. Worse than today.

(d) The crash reported in April 2026 (v0.6.143). Not confirmed either way. Tags up to v0.6.155 (2026-10-30) exist; the troubleshooting page of the drift mode lists no crash; a search of the repository's issues found no matching report, and an open pull request of 2026-11-08 changes how a pull request's project locks are taken ("all or nothing", #2768). Not run; it would have to be tested.

(e) Plan text in the public log. Not shown. The plan-preview page says Digger "runs `terraform plan` whenever a pull request is raised, and appends output as comment", a public place on this repository; the pages read give no option to turn the comment off or to limit it to addresses and actions, and do not say whether the job log carries the plan. Plan artifacts can go to GitHub artifacts (deprecated), S3, a GCP bucket or Azure storage; whether they are encrypted is not said. Our plan is encrypted by OpenTofu and only the `jq` summary is public. This is against ADR-0008 unless a test proves otherwise.

(f) What it would replace and add. It would replace the comment, the apply task and the concurrency group. It would not replace the `jq` summary, the plan encryption, the classification of ADR-0021, the leak check, the App checks or the heartbeat. It adds PR-level locks, apply from comments (which ADR-0006 refuses before the merge) and policies. Maturity: version 0.x, MIT, one company.

Conclusion: the documentation read does not show (a) without the backend, shows (b) as at best manual, shows (c) as worse than a GitHub concurrency group and does not answer (e); (d) is open. Credentials can be handled well, but by our Environments, not by this tool. Not adopted; revisit only after a test in a scratch repository that answers (a) and (e) in the affirmative.

### Who runs it the way we would: field reports

Searched on 2026-12-09 with `gh search code` (`no-backend`, `on_commit_to_default`, `terragrunt` in `digger.yml`), `gh search issues` on the project's repository, and a web search. Nobody was found who runs all of: no backend, Terragrunt, OpenTofu, apply on push to main from a protected Environment, on a public repository. What was found:

- Zenn article "Automating Terraform PRs with OpenTaco (Digger) Backendless Mode: Pitfalls from Setup to Production", https://zenn.dev/odetarou/articles/opentaco-digger-backendless-terraform-ci?locale=en, read 2026-12-09. The closest report: backendless, GitHub Actions, AWS, version v0.6.143, Terraform 1.12.2. Closeness: no Terragrunt, no OpenTofu, no Environments (author on the free plan), apply from a comment before the merge (against ADR-0006). Pitfalls it lists: "The Backendless mode Digger only processes `pull_request` and `issue_comment` events" (a push to main is ignored); `no-backend: true` alone exits with code 2 and needs `disable-locking: true` as well (the crash of (d), still true on v0.6.143); the per-project `branch` filter is ignored; comment-triggered runs check out the default branch; no merge queue (`merge_group` skipped, issue 1337); `undiverged` unsupported ("No policies will be supported"); sequential PRs go stale; drift remediation from issues is not implemented in backendless mode; plan output goes to the job log and to comments, and the drift workflow had to strip lines with `sed`. Concurrency there is a GitHub `concurrency` group with `cancel-in-progress: false` plus the S3 state lock, as ours.
- https://github.com/winebarrel/digger-example, read 2026-12-09. Backendless, OpenTofu, GitHub Actions, AWS OIDC; the repository is archived. Closeness: the plan identity is read-only with writes only to state, plan and lock table (like ADR-0006), but there is no Terragrunt and apply is done by hand because the role is read-only. It shows the lock table needs a write permission that our plan identity does not have (we plan with `-lock=false`).
- https://github.com/wangzitian0/infra, read 2026-12-09, `digger.yml` and workflows. Terragrunt units listed by hand (`terragrunt: true`); the file says apply after a merge is "now handled by self-hosted Digger Orchestrator ... receives push webhooks and triggers apply automatically" with `on_commit_to_default: apply`. Closeness: it uses the orchestrator we refused (ADR-0007) for exactly the push-to-main apply, and its CI keeps plain `terragrunt plan/apply` jobs for the automatic path.
- https://github.com/rimvydascivilis/alpha-infra, read 2026-12-09: Terragrunt with `generate_projects` and `terragrunt_parsing`; last push 2024-10-28; one star. No more than a configuration.
- The issues of `diggerhq/digger`, read 2026-12-09: 1423 (open since 2024-05-06) "GitHub Action CI Backendless mode + Terragrunt will cause a segmentation fault"; 2668 (open, 2026-06-24) `apply_requirements: [approved]` "is not enforced in backendless GitHub Actions" on v0.6.146, so an unapproved pull request is applied; 2679 (open) backendless "ignores most documented comment flags"; 2761 (open, 2026-11-03) a failed plan posts an empty "Error during init." comment.
- Others found and not read in full: an example with OpenTofu and AWS (https://github.com/oneuptime/blog/tree/master/posts/2026-03-20-opentofu-with-digger-pr-automation), a vendor comparison (https://stackorder.io/compare/digger/) and a walkthrough with the vendor's cloud (https://www.percona.com/blog/deploying-percona-operator-for-mysql-with-opentaco-for-iac-automation/). None was read to the workflow level, so none counts as evidence here.

What this changes in the answers above: (a) the only report of a push-to-main apply uses the orchestrator, and the backendless reports say pushes to main are ignored: no. (b) Terragrunt backendless: an open segmentation-fault report and one by-hand configuration: unproven. (d) The crash is confirmed on v0.6.143 by the April 2026 article; not tested on v0.6.155. (e) The plan goes to comments and logs: confirmed as a practice by the reports, still no way found to keep it out.

### Cost of adopting fully (plan, apply after merge, drift)

Adopting means replacing `.github/workflows/plan.yml` (75 lines), `apply.yml` (158), `pipeline/apply` (42) and the drift pair (232), 507 lines in all, with `digger.yml` listing 20 units by hand, workflows for three triggers (pull request, comment, drift), a lock table or bucket in the cloud with a write permission for the planning identity (ADR-0006 change), and, to get a push-to-main apply with the Environment, the orchestrator (ADR-0007 reversed). What stays ours anyway: the encrypted plan, the `jq` summary, the leak check, the classification of ADR-0021, the App checks and the heartbeat. We would trade 507 lines for a dependency with open defects in exactly the areas that guard us (approval not enforced, push ignored, plan in comments), and add a rule we cannot check: that its comments stay out of the public.

Recommendation: keep ours for plan, apply and drift (option "Our own workflow, as today"). Adopt for drift only: no, because the drift mode needs the plan to go through Driftive's or OpenTaco's own command, gives issues where we want a pull request and saves at most 232 lines. Adopt fully: no, for the reasons above. Revisit if the project ships an apply on push without the orchestrator, plan output limited to addresses and actions, and a fix of the two open reports (1423, 2668).

## More Information

- Gaps: the licence and price of Pipelines come from its pricing page and a search result, not from a licence text; the logging of Terramate Cloud, Driftive and `tofu-check` was not found; no tool was run.
