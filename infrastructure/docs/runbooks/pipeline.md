# The pipeline: read a plan, approve an apply, answer a drift pull request

What the maintainer does around the three workflows
([ADR-0007](../adr/0007-pipeline-without-an-orchestrator.md),
[ADR-0008](../adr/0008-plan-visibility.md),
[ADR-0010](../adr/0010-updates-and-drift.md)).

## Read the detail of a plan

The comment on a pull request and the summary of a run show addresses and
actions only. The detail is in the artifact of the run, encrypted.

1. Take the id of the run from its address (`…/actions/runs/<id>`).
2. `mise run plan:show -- <id>` prints the plan of each unit and, after
   them, everything OpenTofu printed in that run. It uses your own sign-in
   to Google Cloud and to GitHub.
3. Nothing it prints is pasted in an issue, a pull request or a commit.

An artifact is kept for 7 days. After that, start the run again.

## Approve an apply

1. A merge to `main` starts the workflow Apply. Its first job plans every
   unit; when no plan has a change the run ends.
2. Otherwise the run waits. Read its summary and, when an action is not
   obvious, the detail as above.
3. Approve the run. The second job applies the plans of that same run.
4. To refuse, reject the run and revert the merge with a pull request.

Who approves, and how much of the plan is read first:

| The saved plan             | Read before approving                          | Who approves                                                                                                                                           |
| -------------------------- | ---------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Adoptions only             | The totals                                     | The founder, or an agent under the founder's standing instruction for such plans                                                                       |
| An addition, change        | Each address and the names of what changes     | The founder, or an agent after the founder approved that change in the session                                                                         |
| Any destruction or replace | Each address that is destroyed, and the counts | The founder for that plan: on GitHub, or in the session in reply to a message that shows that list and nothing else; an agent may then approve the run |

An agent that approves writes in the approval comment that it is an agent,
what it read, and the founder's approval it acts on. A standing instruction
never covers a destruction, and an approval does not carry to another plan.

A destruction of several things is not one act: when it fails half-way,
the code is brought back to what now exists before anything else is
merged.

Runs never overlap: a merge made while a run waits is planned only when
that run has ended. If OpenTofu refuses a plan as no longer current, start
the run again.

## When a job fails

The log of the job ends with one error line for each cause: the unit whose plan
failed, the Apps that differ from their files (an App installed before its file
is merged, or a file whose App does not exist yet), or the stage that stopped
the run (sign-in, credentials, planning, sealing, summary). Read the detail of a
unit with `mise run plan:show -- <id>`. The plan of a pull request is part of
the check `required`, so a red plan blocks the merge, in the queue too; a change
no plan reads, a push and a pull request from a fork pass saying why.

## Answer a drift pull request

Once a day every unit is compared with the real resources. A difference
opens a pull request that adds the problem report
`work/<date>-drift-the-resources-differ-from-the-code.md`, or updates the
open one (its branch is `drift/<date>`) and comments on it.

1. Read the detail of the run named in the record.
2. Either the change made by hand is wanted: describe it in the code with a
   pull request. Or it is not: merge nothing and start the workflow Apply
   again from its last run, which brings the resource back.
3. Close the pull request, or set the record to done and merge it, when a
   run of the workflow Drift adds no new comment.

A merge that still waits for approval shows as drift: approve or refuse it.

## Add a unit

The state of a unit that never ran is created empty by the first command that
reads it, and the identity that plans cannot write to the bucket. So the plan
of a pull request leaves out a unit whose state the bucket does not hold, and
says so with a warning and a line of the summary. Run
`mise run pipeline:plan -- --affected` once on your own machine, on the branch,
with your own sign-in (on a machine nothing is left out, so this plan creates
the state); then run the check again, and the unit is planned.

## Add a repository

A repository of the platform is created by the code: one entry in
`created_repositories` of `source-control/repositories.tf`, its settings in
`repositories.json`, its rule in `source-control/rules.tf`, its place in
`architecture.toml` and in the list of `.github/workflows/updates.yml`. It is
created empty, with no initial commit, so that the history of what moves into
it is pushed as it is. The rule of its main branch asks for a pull request, and
a pull request needs a main to merge into: a repository protected while empty
cannot receive its first commit (seen on 2026-12-01). So the name of the
repository stays in `history_pending_repositories` (the rule is described and
not enforced) until the history is pushed; a pull request then removes it
(the list is empty since 2026-12-04: the history of the monorepo is in).
A repository that already exists is not created by the code: it is adopted as
found and configured by hand (GAP-007). Which repositories an App's
installation reaches is a person's step (GAP-010).

## Run a plan on your own machine

`mise run pipeline:plan` plans every unit with your own sign-in and writes
the summary in `.cache/pipeline/summary.md`. Nothing is applied from a
machine: `pipeline:apply` is for the run that was approved.

## Change how a repository merges

The merge settings of the platform's repositories are in `repositories.json`
([ADR-0019](../adr/0019-merge-settings-as-code.md)). Change the file by pull
request. The resource `github_repository.merge_settings` of the bootstrap
(`bootstrap/merge-settings.tf`) reads the file, and the founder's own apply
of the bootstrap sets the settings; the pipeline neither compares nor sets
them, because its identity cannot read them (GAP-007). A setting changed by
hand shows as a difference at the next plan of the bootstrap, unless written
in the file. A repository of a tenant is never named in the file.
