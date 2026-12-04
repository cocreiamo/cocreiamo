---
name: verifying-in-the-merge-queue
description: "Use when deciding what a pull request toward the default branch and the merge queue run, where the full suite runs, and which merge queue a repository uses: fast checks toward main, the full suite once at promotion to the green ref of each component."
metadata:
  family: organization
  paths: ".github/workflows/**"
---

# Verifying in the merge queue

The detail of rule 11 of `skills/verifying-hosted-first/SKILL.md`. The sequence of a lot is `skills/running-a-lot/SKILL.md`. Founder's decision of 2026-12-03, «si ok» ([decision](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability.md)): main and the green refs run at two speeds (the single `main-green` of that decision became one green ref per component on 2026-12-04, `architecture/decisions/2026-12-04-components-are-released-independently-from-their-own-green.md`). It replaces the time-limited greenfield exception that ran the heavy suite in the queue ([decision](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-11-29-greenfield-exceptional-ways-of-working.md), which is history).

## Use this when

- Writing the workflows of a repository that has a merge queue, or deciding what runs toward its default branch.
- Marking a pull request ready, starting a judge, or choosing a merge queue for a repository.

## Rules

1. **Toward the default branch, only the fast checks run: on the pull request and again, on the exact tree that will land, in the merge queue.** The full suite is not required in the queue and marking a pull request ready starts none. The judge starts on the fast checks green. Example: a pull request into `main` of a repository with a merge queue. Not: the full suite at every ready head, or again in the queue.
2. **The full suite runs once, at promotion to the green ref of each component, on the commit being promoted** (`GLOSSARY.md`, Main / green ref). A red run stops the promotion: the green ref stays at the last commit that passed, and the failure becomes a work item or a problem report. Example: a change merged on fast checks, found red by the full suite at promotion, and fixed forward by a new change. Not: a merge blocked for a slow test, or `main-green` moved past a red suite.
3. **A branch that is not the default branch keeps the full suite at ready**, as `skills/verifying-hosted-first/SKILL.md`, rule 3, says; a lot never has one, because lots branch from the default branch.
4. **What it costs**: a failure of the full suite is found after the merge, at promotion, not before it; `main` may carry a change that the full suite rejects, and a green ref never does. This is the vision text's own speed and gate 1 of the shape of the work, not an exception, so it has no end date.
5. **Where the default branch has a merge queue, a change reaches it only through the queue**; a green check on the pull request is the fast checks, not the promotion. Example: a change called ready for the queue, and called verified only once promoted to its green ref. Not: telling the leader a change is safe to release on the pull request's green check alone. Enforcer: the queue's required check; not checked: what an agent reports.
6. **The merge queue is GitHub's native queue by default; Trunk.io is for private repositories, or when its criterion holds**: GitHub's queue cannot carry the volume, or lacks a function that Trunk.io has (read from Trunk.io's documentation). Source: the decision [`github-native-merge-queue-is-the-default`](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-12-03-github-native-merge-queue-is-the-default.md), which read in the announcement of 2023-07-12 that the queue is available for private repositories only on Enterprise Cloud, so not on the Team plan; re-read the plan page of GitHub before a purchase.

## Questions to answer before proposing

- Does this base have a merge queue, and does it run only the fast checks?
- Where does the full suite run, and what happens to the green ref when it is red?
- Is the repository private, and which queue does it therefore use?

## Where the result goes

The workflows of the repository; the decision records cited above.
