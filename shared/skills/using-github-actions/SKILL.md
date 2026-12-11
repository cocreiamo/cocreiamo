---
name: using-github-actions
description: "Use when writing or changing a GitHub Actions workflow, or waiting for and merging on its checks: how a called workflow reports, concurrency, the budget of private repositories, what a job needs switched on, where secrets are readable, and the limit of the interface."
metadata:
  family: technology
  paths: ".github/workflows/**"
---

# GitHub Actions

How the hosted workflows behave, each rule with how it is known. Where a rule gives no day, the day was 2026-11-29 or 2026-11-30 and was not recorded. Where and when checks run is `skills/verifying-hosted-first/SKILL.md`; the token a job presents elsewhere is `skills/using-github-job-tokens/SKILL.md`; repositories and packages are `skills/using-github-repositories/SKILL.md`.

## Use this when

- Writing a workflow, a reusable one or its caller, or a required check.
- A job fails at once, or a check is awaited before a merge.

## Rules

1. **A job of a called (reusable) workflow reports as `<caller job id> / <called job id>`**: that is the name a required check or a wait must use. Read in the vendor's documentation on 2026-11-30 (the page on reusable workflows of docs.github.com); the page read again on 2026-12-09 does not state the name, so until it is seen in a run it is Unverified.
2. **`concurrency` may be declared in the called workflow, where the `github` context is the caller's; the same group in caller and called cancels the caller.** Read in the vendor's documentation on 2026-11-30 (the pages on reusable workflows and on concurrency of docs.github.com). How the sites use it is `skills/keeping-a-site-repository/SKILL.md`, rule 7.
3. **`queue: max` in a `concurrency` block is documented by GitHub, but actionlint 1.7.12 rejects it.** Observed.
4. **With the organization's Actions budget at 0 and "prevent further usage" on, jobs of private repositories fail in two seconds once the month's included minutes are used**, with "recent account payments have failed or your spending limit needs to be increased"; public repositories were not affected. Observed on 2026-11-30. The budget is read with `gh api organizations/<org>/settings/billing/budgets`.
5. **On a new repository the dependency-review job fails with Forbidden until vulnerability alerts (the dependency graph) are turned on**, with `PUT /repos/{owner}/{repo}/vulnerability-alerts`. Observed on 2026-11-30.
6. **A secret of a repository is readable by a workflow of any branch; a secret of an Environment only by a job that names the Environment**, and an Environment can be limited to the default branch. So a secret that must not be read from a branch belongs to an Environment. Unverified: stated by the platform team on those days; the page on secrets read on 2026-12-09 does not say how a job reaches an Environment's secrets or that a branch limit applies.
7. **The provider integrations/github 6.13.0 writes a repository secret with `github_actions_secret` and the attribute `value`**; `plaintext_value` is deprecated. Observed.
8. **`gh pr merge` on a repository with no required check merges at once**, before the checks of the last push have reported: wait for the checks by name first. Observed on 2026-11-30, by our own mistake.
9. **The REST interface of GitHub allows 5,000 requests an hour to a user's credentials, shared by every tool of a session, and at least 5,000 to an App installation**: watch runs with an interval of 30 seconds or more, as in `gh pr checks --watch --interval 30`. Observed on 2026-11-30: watching at short intervals exhausted it.
10. Unverified: **a commit status can be written by any identity allowed to write statuses, a workflow of the judged branch included; a ruleset can bind a required check to the App that reports it.** Stated on 2026-11-30 and agreed with the product team; not verified against the vendor's documentation that day.
11. **A called workflow's job that names an Environment receives that Environment's variables by itself and its secrets only when the caller says `secrets: inherit`.** Observed on 2026-11-30: with none passed, the variable arrived and the three secrets were empty; with `inherit`, the job read them.
12. **A workflow is written to pass `mise run workflows:check` (actionlint, zizmor and the guard checks, the requirements `workflows-*` and `agent-jobs-*` in `requirements/`): no `pull_request_target`; no `${{ }}` in `run:` or in a github-script `script:` (pass the value through `env:`); `permissions:` at the top and on every job, as a mapping; `timeout-minutes` on every job that does not call a reusable workflow; an agent workflow is a file `agent-*.yml`, each of its jobs runs only `if: vars.AGENTS_ENABLED == 'true'` (the kill switch), and a job of it that holds a secret or an environment checks out only the default branch and never on a pull request event.** Decided on 2026-12-03 in the operating model of agentic work (injection: upstream, shift left, shield right). Enforcer: `mise run workflows:check`.
13. **A workflow that provides a required check has the `merge_group` trigger, and a job with nothing to do succeeds.** A check that reports on a pull request does not report in the merge queue by itself; a job-level path filter leaves the check missing. A skipped job reports success even when it is required (the vendor's documentation on job conditions, read on 2026-11-29): the verdict job of a required check is never skipped, and no other workflow has a job of that name. Unverified: that a called job whose steps are all skipped reports success in the queue. The queue itself is `skills/using-github-merge-queue/SKILL.md`.
14. **A scheduled workflow runs on the default branch only, and a public repository's is disabled after 60 days without repository activity** (the vendor's documentation of the `schedule` event, read on 2026-11-29). A red scheduled run notifies the person who last edited its schedule and nothing else: nothing turns it into an issue or a message.
15. **A workflow is generated, and a workflow step is one call to a command that is tested for real; a job that has never run is unverified, whatever its tests say.** A workflow is a value of the vocabulary in `shared/ci` (CUE), and `mise run generate` writes the YAML: a step is a pinned action or one `mise run <task>`, a call of a reusable workflow takes its inputs and its secrets from what the callee declares, so a caller that omits them cannot be generated (the case of rule 11), and a deploy switch is a typed switch, not the string "true". Keep in the workflow the checkout, the tools, the login, the passing of values (a typed command prints `key=value` lines, the step appends them to `$GITHUB_OUTPUT`) and the artifact transfer; whatever decides, parses or calls a tool is a typed command (TypeScript, `skills/closing-boundaries-by-design/SKILL.md`) tested against the real tool and, for a registry, a throwaway one. The first publishing run of a product failed on a line written from memory of what `podman load` prints. Not: shell in the YAML, a hand-written workflow, or a command tested on recorded outputs. The platform's own interface has no stand-in: a test of a command that calls it uses a stub with a recorded answer and says so, and a contract test checks the boundary.
16. **Give `packages: write` only to the job that pushes an image, and that job runs no tool of the repository and no code but one tested command.** Not: pushing from the job that builds and tests, whose steps run the code of the repository and of its forks.
17. **The GitHub Actions app cannot be a bypass actor of a repository ruleset** ("must be part of the ruleset source or owner organization"), so a branch cannot be restricted to one workflow. A workflow that must move a protected branch uses an installation token of an App of the organization, or a commit made through the API.
18. **The organization must allow "create and approve pull requests" before a repository can.** Enabling it on the repository alone fails with 409.
19. **A pending run in a concurrency group is cancelled and replaced by a newer one** (the vendor's documentation of concurrency): a push to the default branch with a pending run leaves that commit without a result, so key the group by the commit for what is not a pull request. A matrix with one failed leg and the others successful, fail-fast off, reports `failure` to the jobs that need it (observed on a probe run). Which of two check runs of one name on one commit a required check reads is not documented: unverified.
20. **A hosted runner of the plan (4 vCPU, 15.7 GB) sustained three container-heavy engines at once**: the slowest of k engines became ready in 54, 73, 95, 129 and 158 s for k = 1 to 5, with the least free memory 13762 to 10910 MiB (observed on 2026-11-29). Dated evidence, not a threshold. The plan allowed 60 jobs at once for a public repository (the vendor's table of 2026-12-09: Team 60, Free 20, Pro 40, Enterprise 500).
21. **A `run:` step with no `shell:` runs as `bash -e {0}`, without pipefail; only an explicit `shell: bash` runs as `bash --noprofile --norc -eo pipefail {0}`.** So `task | tee -a "$GITHUB_OUTPUT"` stays green when the task fails. The CUE vocabulary writes `defaults: run: shell: bash` at the top of every workflow, disabled ones included (it enables nothing), and no job or step names a shell without pipefail. Source: the vendor's documentation of `defaults.run.shell` (the shell table on the page "Workflow syntax for GitHub Actions" of docs.github.com), read on 2026-12-09. Enforcer: the requirement `everyWorkflowStepRunsBashWithPipefail`, the guard `shell` of `mise run workflows:check`.

## Questions to answer before proposing

- Is the required check named as rule 1 says it reports?
- Is the concurrency group in one place only, the caller or the called workflow?
- Is the repository private, and what happens to its jobs when the included minutes end?
- Can a workflow of a branch read this secret, or report this check?

## Where the result goes

The workflow in `.github/workflows/` of its repository; a reusable one in `.github/workflows/` here. Required checks, rulesets, Environments and secrets are the platform's, in units of `infrastructure/`, asked for with a work record for it (`agents/platform.md`).

## Sources

- https://docs.github.com/en/actions/reference/workflows-and-actions/reusable-workflows: github context of a called workflow, concurrency group shared by caller and called, secrets not passed on their own. Read 2026-12-09, GitHub Actions version none (hosted service).
- https://docs.github.com/en/actions/using-jobs/using-concurrency: pending runs replaced, cancel-in-progress, queue: max up to 100 and its conflict with cancel-in-progress. Read 2026-12-09, GitHub Actions version none (hosted service).
- https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows: schedule on the default branch only, 60 days of inactivity, who is notified, merge_group, pull_request_target. Read 2026-12-09, GitHub Actions version none (hosted service).
- https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-jobs-with-conditions: a skipped job reports success and does not block a required check. Read 2026-12-09, GitHub Actions version none (hosted service).
- https://docs.github.com/en/actions/how-tos/security-for-github-actions/security-guides/using-secrets-in-github-actions: repository and environment secrets, not passed to reusable workflows by themselves. Read 2026-12-09, GitHub Actions version none (hosted service).
- https://docs.github.com/en/actions/reference/limits: concurrent jobs of standard hosted runners by plan. Read 2026-12-09, GitHub Actions version none (hosted service).
- https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api: 5,000 requests an hour for users, installations at least 5,000. Read 2026-12-09, GitHub Actions version none (hosted service).
- https://docs.github.com/en/actions/concepts/overview/usage-limits-billing-and-administration: included minutes of an account; spending caps are not described. Read 2026-12-09, GitHub Actions version none (hosted service).
