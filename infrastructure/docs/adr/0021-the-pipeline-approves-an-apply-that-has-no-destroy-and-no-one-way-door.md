---
number: 21
title: The pipeline approves an apply that has no destroy and no one-way door, after the reviewer's verdict
status: proposed
date: 2026-12-03
decision-makers:
  - founder
---

# The pipeline approves an apply that has no destroy and no one-way door, after the reviewer's verdict

## Context and Problem Statement

Every apply waits for the maintainer in the Environment `apply` (ADR-0006, R17). With one maintainer
and an organization run largely by agents, the pause is a queue, and most plans are small and
reversible. The founder decided on 2026-12-03 (decision 60) that the pipeline approves an apply by
itself when the plan has no destroy and no one-way door, and the reviewer's verdict is positive;
destroys and doors still go to the founder.

How does the pipeline approve, by which identity, and what keeps a change from approving itself?

## Decision Drivers

- A destroy and a one-way door are never approved without the founder (decision 60).
- The identity that approves is not the actor that wrote the change.
- Fail closed: what cannot be read, counted or recognised goes to the founder.
- Adopt before building; what is written is small and tested.
- The apply keeps its single purpose: the plans of its own run, approved as they were (ADR-0007).

## Considered Options

- Two Environments: `apply` with the maintainer as reviewer and `apply-auto` with none, chosen by a
  gate step of the plan job
- An App that reviews the pending deployment of `apply`
- A custom deployment protection rule, an App with a webhook
- One Environment without a reviewer for everything

## Decision Outcome

Chosen: two Environments, and a gate that chooses.

- **The classification (a).** `mise run pipeline:classify` reads the saved plan of every unit as data
  (`tofu show -json`) against `doors.toml`. A plan is clear only if no resource change is a destroy,
  a replace (delete with create, in either order), an import, a move or an action it does not know,
  and no changed resource is a door: a type listed as a door, a unit listed as a door unit
  (`bootstrap`), an address listed as a door, or a type that is in neither list. A plan that cannot
  be read, a unit whose plan is missing, an App that differs from its file or a merge setting that
  differs is not clear. A test fails until every resource type of the code is in exactly one list.
  The list says, for each door, what makes it irreversible.
- **The control files.** If the commit being applied changes the gate, its list, the workflows, the
  pipeline tasks, the credentials, the Apps or the bootstrap (`[control]` of `doors.toml`), the
  apply is a door: a change can never loosen the rule that approves it and be approved by it.
- **The verdict (b).** The commit must come from one merged pull request, whose merge commit is
  this commit, into main; the commit status `judge/verdict` on the head of that pull request must
  be `success` and written by the reviewer App (`cocreiamo-ai-reviewer`), which must not be the
  pull request's user nor an author or committer of any of its commits. Anything else, or any
  failure to read it, goes to the founder.
- **The approval (c).** The gate step of the plan job (read-only token: contents, pull requests and
  statuses; no cloud credential of its own beyond the plan job's) writes `auto=true` only when the
  switch `[approval] enabled` of `doors.toml` is `true`, the plan is clear and the verdict holds. The apply job names
  its Environment `apply-auto` when `auto` is true, `apply` otherwise. The apply itself is unchanged:
  the plans of the same run, applied as saved.
- **The identity that approves.** The approval is not given by a person or an App through the
  platform's review: the platform lets only users and teams review a pending deployment, and an
  App's decision needs a server to answer its webhook. It is the workflow on main, whose code was
  reviewed and merged under the rules above, reading two other actors: the reviewer App's verdict
  and the plan. The writer of the change is the author App, or the person who opened the pull
  request, and cannot be the reviewer; the control files keep the author from changing the gate in
  the same change that relies on it.
- **What it needs.** The Environment `apply-auto` (no reviewer, `can_admins_bypass` off, deployment
  branch policy `main`), its variables and the federation of the identity that applies for
  `apply-auto@refs/heads/main`: written in `bootstrap/`, which the founder applies by hand (ADR-0009).
  The trust of the role that changes the mail account on the second cloud platform names
  Environments; it is changed by hand to add `apply-auto`. The switch is `enabled = false` in `doors.toml`,
  a control file: the founder turns it on in a pull request they approve, and until then every apply goes to the maintainer as today.
- **Before the switch.** The rules of the main branch must again require the founder's review of the
  control paths (work record `2026-12-03-return-code-owner-review-for-the-ai-author-pull-requests`),
  since the control files are a door only for the pipeline, not for the merge; and the state must be
  recoverable (work record `2026-12-03-approve-applies-by-the-pipeline-3-versioned-recoverable-state`).

Requirement R17 is amended: the maintainer approves, except the runs this record describes.

### Consequences

- Good: a reversible, reviewed change is applied without waiting; the founder sees the destroys and
  the doors, which is what needs a person.
- Good: nothing changes when merged: the switch is off and the Environment is not yet there.
- Good: the list of doors is code with a test, and a new resource type forces a decision.
- Bad: a second Environment with the same identity; the one that applies is no longer entered by one
  gate only, and the trust of the second cloud platform is configured by hand.
- Bad: the first version is conservative: a move, an import and a change of an App or of the merge
  settings go to the founder.
- Bad: the verdict is read on the head of the pull request; the merge result is judged by the plan,
  not by the reviewer.

### Confirmation

`tests/repository/test_classify.py` (classification, list, verdict, decision, the gate failing
closed), `test_applied_plan_is_approved_plan` (the Environment is chosen only by the gate), the
bootstrap test `apply_without_a_reviewer_only_from_main`, and the section "Approval" of the summary of
every plan of a merge.

## Pros and Cons of the Options

### Two Environments, chosen by a gate

- Good: no server, no new App, one place where the rule is written and tested.
- Bad: the rule is in the workflow of main, so the control paths need the founder's review to merge.

### An App that reviews the pending deployment

- Bad: the platform accepts only users and teams as reviewers of a deployment.

### A custom deployment protection rule

- Good: the platform's own mechanism.
- Bad: it needs a hosted endpoint for the App's webhook: a machine to keep running.

### One Environment without a reviewer

- Bad: the founder would approve nothing, including destroys and doors.

## More Information

Founder decision 60 of 2026-12-03; work records `2026-12-03-approve-applies-by-the-pipeline-1-...`,
`-2-...`, `-3-...`; ADR-0006, ADR-0007, ADR-0009, ADR-0018.
