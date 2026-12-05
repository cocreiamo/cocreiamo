---
name: verifying-hosted-first
description: "Use when deciding where and when the checks of a lot run for agents: the push, the draft, the ready head, cancelling, budgets of hosted jobs, waiting, and what a lot's checks may read."
metadata:
  family: organization
  paths: ".github/workflows/**"
---

# Verifying hosted first

Where the checks of a lot run for agents, apart from `skills/running-tests/SKILL.md`, which holds the four moments and how a test is written. The sequence of a lot that these rules serve is `skills/running-a-lot/SKILL.md`.

## Use this when

- Deciding what runs on a push, on a draft, on a ready pull request.
- Declaring the hosted budget of a repository, or writing what a lot's checks read.

## Rules

1. **For agents the commit moment runs hosted by default, on every push of a work branch**, through its one entry point, which a person may always run locally. Before a push the workstation, and a pre-push hook where a repository installs one, runs only what protects the push itself: the secret scan, the commit signature and the formatting, because they are instant and a secret pushed to a public repository cannot be withdrawn. A branch is pushed early and its pull request opened as a draft.
2. **A new push cancels the superseded run of the same branch, for the commit and review moments only.** It never applies to the promotion moment: a workflow that applies or releases never cancels a run in progress.
3. **The review-moment verification does not run on a draft by default**: it runs when the pull request is marked ready where its base is not the default branch (rule 11). A repository may run it on drafts when it declares that this fits its budget (rule 4); the platform's review moment is a cheap plan that a reviewer reads. Who goes back to draft and who marks ready again after a fix is `skills/running-a-lot/SKILL.md`, rule 5, and only there.
4. **A repository declares a budget of concurrent hosted jobs and the number of jobs one push starts**, thresholds with the plan's published limit as dated evidence, so that agents working at once do not queue.
5. **Rule 1 is the default of a public repository on standard hosted runners**, where minutes cost nothing; a repository whose minutes are paid (a private one) weighs it again and records its choice. No runner of our own or larger one is added.
6. **Wait for hosted checks with the tool's own blocking watch** (`gh pr checks <number> --watch`), never by polling. A push or a return to draft cancels a heavy run: `skills/protecting-heavy-runs/SKILL.md`.
7. Unverified: **a rate limit.** GitHub publishes no numeric limit for starting workflow runs on github.com; its fair-use throttling has no published threshold.
8. **A check of a lot reads exactly what the lot adds**: the secret scan of a pull request takes the range of its commits, never every branch; the whole-history scan is the runtime moment.
9. **A scheduled run that fails opens a work item and names what failed; a repository says who notices a schedule that stopped.** The whole rule moved to `skills/scheduling-checks/SKILL.md`, rule 1.
10. **A gate is not judged by the code of the thing it gates.** A condition in a workflow file does not restrict the ref that can edit that file; a cache, a tag or a marker that a branch can write is not evidence for another branch. Put the check in the consumer's own file, or on the platform. Source: 2026-11-29, three findings of one lot: a "verified" marker that a pull request could write, a publication reachable from any ref, and a cache restored from a base branch. A pattern that holds: the right to write a released package belongs to a repository with one branch that only copies a digest (`skills/using-github-repositories/SKILL.md`, rule 14). Enforcer: the judge's reading; not checked.
11. **Main and the green refs run at two speeds.** A pull request toward the default branch, and its merge-queue entry, run the fast checks; the full suite runs once, at promotion to the green ref of each component (`green/<folder>`, `skills/releasing-a-component/SKILL.md`); a branch that is not the default branch keeps the full suite at ready. A failure of the full suite is found at promotion, after the merge (`skills/verifying-in-the-merge-queue/SKILL.md`).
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

## Questions to answer before proposing

- Which push or state starts this check, and does a draft start only the light ones?
- Does the check read more than the lot adds?

## Where the result goes

The workflows of the repository, and its dated position where it does not yet meet a rule (`skills/writing-standards/SKILL.md`, rule 10).

The records cited by the rules, as links: `references/sources.md`.
