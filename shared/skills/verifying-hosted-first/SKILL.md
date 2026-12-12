---
name: verifying-hosted-first
description: "Use when deciding where and when the checks of a lot run for agents (the push, the draft, the ready head, cancelling, budgets of hosted jobs, waiting), what a pull request toward the default branch and its merge queue run, or what a scheduled run does when it fails."
metadata:
  family: organization
  paths: ".github/workflows/**"
---

# Verifying hosted first

Where the checks of a lot run for agents, apart from `skills/running-tests/SKILL.md`, which holds the four moments and how a test is written. The sequence of a lot that these rules serve is `skills/running-a-lot/SKILL.md`.

## Use this when

- Deciding what runs on a push, on a draft, on a ready pull request.
- Writing or changing a workflow that runs on a schedule, or a scheduled run fails or stops.
- Declaring the hosted budget of a repository, or writing what a lot's checks read.
- Writing the workflows of a repository that has a merge queue, or deciding what runs toward its default branch.
- Marking a pull request ready, starting a judge, or choosing a merge queue for a repository.

## Rules

1. **For agents the commit moment runs hosted by default, on every push of a work branch**, through its one entry point, which a person may always run locally. Before a push the workstation, and a pre-push hook where a repository installs one, runs only what protects the push itself: the secret scan, the commit signature and the formatting, because they are instant and a secret pushed to a public repository cannot be withdrawn. A branch is pushed early and its pull request opened as a draft.
2. **A new push cancels the superseded run of the same branch, for the commit and review moments only.** It never applies to the promotion moment: a workflow that applies or releases never cancels a run in progress.
3. **The review-moment verification does not run on a draft by default**: it runs when the pull request is marked ready where its base is not the default branch (rule 11). A repository may run it on drafts when it declares that this fits its budget (rule 4); the platform's review moment is a cheap plan that a reviewer reads. Who goes back to draft and who marks ready again after a fix is `skills/running-a-lot/SKILL.md`, rule 5, and only there.
4. **A repository declares a budget of concurrent hosted jobs and the number of jobs one push starts**, thresholds with the plan's published limit as dated evidence, so that agents working at once do not queue.
5. **Rule 1 is the default of a public repository on standard hosted runners**, where minutes cost nothing; a repository whose minutes are paid (a private one) weighs it again and records its choice. No runner of our own or larger one is added.
6. **Wait for hosted checks with the tool's own blocking watch** (`gh pr checks <number> --watch`), never by polling. A push or a return to draft cancels a heavy run: `skills/protecting-heavy-runs/SKILL.md`.
7. Unverified: **a rate limit.** GitHub publishes no numeric limit for starting workflow runs on github.com; its fair-use throttling has no published threshold.
8. **A check of a lot reads exactly what the lot adds**: the secret scan of a pull request takes the range of its commits, never every branch; the whole-history scan is the runtime moment.
9. **A scheduled run that fails opens a work item in the backlog through a pull request, or updates the open one** (issues are off in every repository; the drift alert does the same), naming what failed and linking the run; a scheduled workflow says what it found, never only that it failed. GitHub's documentation says: "In a public repository, scheduled workflows are automatically disabled when no repository activity has occurred in 60 days" (https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows, read 2026-11-29; re-read before relying on the figure), so a repository says who notices a schedule that stopped. Source: decision `architecture/decisions/2026-11-29-a-failed-scheduled-run-opens-an-issue.md`, 2026-11-29, changed by `2026-12-03-dates-written-in-files-become-backlog-work.md` (the item replaces the issue). Enforcer: each repository writes a test over its scheduled workflows that each has the step; none exists here, because this repository has no scheduled workflow; not checked: that anyone reads the work item, or notices a disabled schedule.
10. **A gate is not judged by the code of the thing it gates.** A condition in a workflow file does not restrict the ref that can edit that file; a cache, a tag or a marker that a branch can write is not evidence for another branch. Put the check in the consumer's own file, or on the platform. Source: 2026-11-29, three findings of one lot: a "verified" marker that a pull request could write, a publication reachable from any ref, and a cache restored from a base branch. A pattern that holds: the right to write a released package belongs to a repository with one branch that only copies a digest (`skills/using-github-repositories/SKILL.md`, rule 14). Enforcer: the judge's reading; not checked.
11. **Main and the green refs run at two speeds.** A pull request toward the default branch, and its merge-queue entry, run the fast checks; the full suite runs once, at promotion to the green ref of each component (`green/<folder>`, `skills/releasing-a-component/SKILL.md`); a branch that is not the default branch keeps the full suite at ready. A failure of the full suite is found at promotion, after the merge (`skills/verifying-hosted-first/SKILL.md`).
12. **No runner of our own and no larger one, for now**: shape the work to the standard hosted runners and the plan's concurrency, until revoked.

**What runs when**, the triggers a repository's workflows implement:

| What happens                                              | What runs                                                     |
| --------------------------------------------------------- | ------------------------------------------------------------- |
| Push to a draft                                           | the commit-moment checks (light)                              |
| Pull request toward the default branch; merge-queue entry | the fast checks, on the commit that will land                 |
| Pull request marked ready, base not the default branch    | the review-moment suite (heavy)                               |
| Default branch after a merge                              | the promotion moment: the full suite, once, to the green refs |
| Schedule                                                  | the runtime checks: full-history secret scan, drift, mirrors  |

This is what the standard declares. Each repository's workflows must implement the triggers, and its dated position says where they do not yet (`skills/writing-standards/SKILL.md`, rule 10).

Rules 13 onwards are the detail of rule 11. The sequence of a lot is `skills/running-a-lot/SKILL.md`. Founder's decision of 2026-12-03, «si ok» ([decision](../../../architecture/decisions/2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability.md)): main and the green refs run at two speeds (the single `main-green` of that decision became one green ref per component on 2026-12-04, `architecture/decisions/2026-12-04-components-are-released-independently-from-their-own-green.md`). It replaces the time-limited greenfield exception that ran the heavy suite in the queue ([decision](../../../architecture/decisions/2026-11-29-greenfield-exceptional-ways-of-working.md), which is history).

13. **Toward the default branch, only the fast checks run: on the pull request and again, on the exact tree that will land, in the merge queue.** The full suite is not required in the queue and marking a pull request ready starts none. The judge starts on the fast checks green. Example: a pull request into `main` of a repository with a merge queue. Not: the full suite at every ready head, or again in the queue.
14. **The full suite runs once, at promotion to the green ref of each component, on the commit being promoted** (`GLOSSARY.md`, Main / green ref). A red run stops the promotion: the green ref stays at the last commit that passed, and the failure becomes a work item or a problem report. Example: a change merged on fast checks, found red by the full suite at promotion, and fixed forward by a new change. Not: a merge blocked for a slow test, or `main-green` moved past a red suite.
15. **A branch that is not the default branch keeps the full suite at ready**, as `skills/verifying-hosted-first/SKILL.md`, rule 3, says; a lot never has one, because lots branch from the default branch.
16. **What it costs**: a failure of the full suite is found after the merge, at promotion, not before it; `main` may carry a change that the full suite rejects, and a green ref never does. This is the vision text's own speed and gate 1 of the shape of the work, not an exception, so it has no end date.
17. **Where the default branch has a merge queue, a change reaches it only through the queue**; a green check on the pull request is the fast checks, not the promotion. Example: a change called ready for the queue, and called verified only once promoted to its green ref. Not: telling the leader a change is safe to release on the pull request's green check alone. Enforcer: the queue's required check; not checked: what an agent reports.
18. **The merge queue is GitHub's native queue by default; Trunk.io is for private repositories, or when its criterion holds**: GitHub's queue cannot carry the volume, or lacks a function that Trunk.io has (read from Trunk.io's documentation). Source: the decision [`github-native-merge-queue-is-the-default`](../../../architecture/decisions/2026-12-03-github-native-merge-queue-is-the-default.md), which read in the announcement of 2023-07-12 that the queue is available for private repositories only on Enterprise Cloud, so not on the Team plan; re-read the plan page of GitHub before a purchase.
19. **Locally an agent runs only the tests of the files it touched; the full verification belongs to CI.** The procedure: change the files; run `npx vitest related <the changed files> --run` (or `vitest run <explicit test files>`) and `tsc --noEmit -p <the package>` when types changed, each in a scope that caps its memory (`node shared/tools/src/bin/capped.ts -- <command>`); push the branch and let CI judge, reading it once after a fixed wait. Never the whole suite, `mise run check`, `mise run typed:check`, an aggregate `test` task or a Bazel build or test: the workstation is shared and a whole run exhausted its memory (2026-12-10). Example: one changed library file, `vitest related` on it, a push. Not: `mise run check` before the push. Enforcer: the hook `refuse-heavy-local-run` of agent sessions (requirement `anAgentSessionRunsOnlyTheTestsOfTheFilesItTouched`), which refuses those commands and says to push and let CI judge; owners lift it with the break-glass of the session (`skills/providing-a-break-glass/SKILL.md`), the variable `COCREIAMO_OWNER_BREAK_GLASS` set in the environment the session starts from. A local Bazel build, where an owner allows one, takes the `local` configuration of `.bazelrc`, which caps its memory and processors.

## Questions to answer before proposing

- Does a failure of this schedule open or update a work item, through a pull request, that names what failed? Who notices if the schedule is disabled?
- Which push or state starts this check, and does a draft start only the light ones?
- Does the check read more than the lot adds?
- Does this base have a merge queue, and does it run only the fast checks?
- Where does the full suite run, and what happens to the green ref when it is red?
- Is the repository private, and which queue does it therefore use?

## Where the result goes

The workflows of the repository, and its dated position where it does not yet meet a rule (`skills/writing-standards/SKILL.md`, rule 10).

The records cited by the rules, as links: `references/sources.md`.

The workflows of the repository; the decision records cited above.
