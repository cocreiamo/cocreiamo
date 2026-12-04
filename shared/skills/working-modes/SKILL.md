---
name: working-modes
description: "Use when taking, handing over or claiming a work record, or deciding who drives a piece of work: the AI assistant (copilot) on the developer's machine and the autonomous agent in GitHub Actions."
metadata:
  family: organization
  paths: "work/**, mise-tasks/work/**"
---

# Working modes

Approved by the founder on 2026-12-03: one method, two modes. The agent (team), its skills, roles, the records of `work/`, pull requests and review are the same in both; only who drives changes.

## Use this when

- Starting a work record, or choosing whether it is for the copilot or the autonomous agent.
- Handing work from one mode to the other.

## Rules

1. **Assistant mode, local** (the AI assistant, also called the copilot): the developer coordinates, being the product management with the copilot, and is accountable; the copilot delegates to subagents, each an author or a reviewer, and acts for them as a tool, under their identity, in git worktrees on their machine. It is for work that needs a GPU or local resources, unusual work, and the founder's decisions. A commit declares the help with `Assisted-By: <agent> (<model>)`.
2. **Autonomous mode, in GitHub Actions**: a deterministic workflow, not an agent identity, coordinates in the developer's place; the agent acts as a team member under its own App identity, with the least privilege. It is for all normal work. A commit carries `Authored-By: <agent> / <run> (<model>)`. A human stays accountable (RACI); the agent acts alone within its autonomy level.
3. **Event-driven, no daemon, no poll**: an `open` record on main starts the coordination workflow, which starts an author job; an opened pull request starts a reviewer job, a different agent. The workflow only starts, watches and integrates by fixed rules (`skills/running-a-lot/SKILL.md`, rule 21); it decides nothing, and no model runs in it. State is only in files.
4. **One at a time**: Actions `concurrency: work-<record file stem>` for a record, `concurrency: coordination` for the coordination workflow. Claiming is pushing the branch `work/<stem>` (`mise run work:claim`; the class `branch-claim` of `standards/naming.toml`): it is never forced, a rejected push means taken, and the branch stays as visible proof.
5. **A job has a timeout of 60 to 90 minutes**, 2 to 3 times the usual 30-minute lead time; a failed job writes what happened in the Log of the record.
6. **Hand-off goes through a record**: when the autonomous agent needs local work or a decision, it opens a work item or a decision request assigned to the developer, and the copilot takes it by the same method.
7. **The two identities never mix**: the copilot uses the developer's; the autonomous agent never does.
8. **An autonomous agent never changes the mechanism that governs it** (its workflows, skills, settings, hooks): it opens a work item for the founder.
9. **A personal assistant of a person is the copilot mode**: it acts for the person under its own minimal identity, and its host never holds administrator credentials of the organization. The rules are in `references/personal-assistant.md`.
10. **A work branch is short-lived: two days from its last commit** (the threshold `maxDaysWorkBranch` of `requirements/work-branches-are-short-lived.sysml`). The weekly run reports each older branch (`mise run branches:check-age`) and deletes none: its owner merges it or closes it. Source: decision `2026-12-04-branch-governance-and-the-doubtful-cases-of-the-night`. Enforcer: `workBranchesAreShortLived`.
11. **Incomplete work that is merged sits behind a flag, not on a long-lived branch.** The change is cut into steps that each leave `main` green; what is not finished is off by default and its flag is removed when it is. A branch is never kept to hold work back. Source: the same decision (trunk-based development). Not checked: the judge reads it.

Enforced: `mise run work:check`, `work:index:check`; the trailer by `work:trailers` (a warning for now); the claim has tests. Not checked: the choice of mode, and the workflows of the autonomous mode, which are not built yet.

## Questions to answer before proposing

- Could this run in an Actions job? If not, why does the copilot have to?
- Could two runs take the same record, and what rejects the second?
- Is anything an agent needs kept anywhere but in git?

## Where the result goes

The branch `work/<stem>` and its record; a need of the platform, as a record in the platform's `work/`.
