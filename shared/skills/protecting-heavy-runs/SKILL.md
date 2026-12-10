---
name: protecting-heavy-runs
description: "Use when pushing to, or changing the state of, a pull request whose heavy suite is running, or when about to dispatch a whole heavy run while a lot is in progress: what cancels the run, how a command's result is read, and when a whole run is allowed."
metadata:
  family: organization
  paths: ".github/workflows/**"
---

# Protecting heavy runs

A heavy run is minutes of build that a push or a state change throws away. Where checks run is `skills/verifying-hosted-first/SKILL.md`; when an author pushes and marks ready is `skills/running-a-lot/SKILL.md`, rule 13.

Not yet enforced: rule 1 is read by the agent until the hook exists (work record `work/2026-12-10-a-hook-refuses-a-push-during-a-heavy-run.md`).

## Use this when

- A review-moment suite is running on a pull request, and anyone is about to push, mark it draft or fix it.
- A command that changes a pull request's state has just been run.
- About to dispatch a whole heavy run (the full suite, outside promotion) while a lot is in progress.

## Rules

1. **No push and no return to draft while a heavy run of that pull request is in progress**: either cancels the run. Wait for it to finish, or push once the fixes are complete. Example: the fixes are pushed as one batch after the red run ended. Not: a push of a small correction while the suite still builds. Source: 2026-11-29, five runs cancelled after 12 to 13 minutes of build each ([learning](../../../architecture/learnings/2026-11-29-a-push-cancelled-a-heavy-run.md)). Enforcer: the author's and the driver's reading; not checked.
2. **The state is read after the command, never assumed.** A command whose result is not read (a draft toggle that failed on a gateway error) is how a run is cancelled anyway: after any command that changes a pull request's state, read the state (draft or ready, the checks running) before the next act. Example: `gh pr view` after the toggle. Not: going on because the command was sent.
3. **Where the base is the default branch, a lot never runs the whole heavy suite to explore.** It verifies with the light checks and, for system behaviour, with a run of only the tests it touches, meaning the tests that exercise the changed code; the whole suite runs once at promotion to the green ref of each component (`green/<folder>`) (`skills/verifying-hosted-first/SKILL.md`, rule 14). A whole run outside promotion is allowed at most once per lot, as final evidence after the light checks are green, and only when the driver grants it in the brief (`references/templates/brief.md`, Verification); if that run is red, the lot fixes with the light checks and selected runs, and a second whole run needs a new grant. On a base that is not the default branch, the run that marking ready starts is that base's gate (`skills/verifying-hosted-first/SKILL.md`, rule 15) and is not a whole run outside promotion; the ban on whole runs dispatched to explore holds there too. Example: a lot that changes one system behaviour runs the tests of that behaviour while it works, and the whole suite once, with the driver's grant, before it hands back. Not: a whole run to see what fails, or to learn how long the suite takes, or a second whole run after a fix. Source: 2026-11-30, a product repository: the leader asked for fewer whole runs and only selected ones, after several lots had each dispatched a whole run to explore. Enforcer: the brief's grant and the driver's reading of the runs of the lot; not checked.

## Questions to answer before proposing

- Is a heavy run in progress on this pull request?
- Did I read the state after the command that changed it?

## Where the result goes

The author's and the driver's practice; the sequence is `skills/running-a-lot/SKILL.md`.
