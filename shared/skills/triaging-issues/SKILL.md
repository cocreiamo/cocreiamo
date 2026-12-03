---
name: triaging-issues
description: "Use when something is told to a team as an issue and the driver decides what becomes of it: what an issue is, what a backlog task is, and the path from one to the other."
metadata:
  family: organization
  paths: ""
---

# Triaging issues

The founder asked whether an issue and a backlog task differ and whether issues go to the backlog; the path below was given afterwards and confirmed by the founder ([decision](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-11-29-an-issue-is-intake-a-task-is-a-commitment.md)). No path triggers it, because an issue touches no file: the driver loads it by name when an issue arrives (`agents/founder.md`).

## Use this when

- An issue is opened in the repository of a team.
- Deciding whether work belongs in the backlog, and whether a request belongs to another team.

## Rules

1. **An issue is intake**: something someone tells the team (a defect, a request, a question), from outside it or from another team; the door of each team is its repository's issues. It is a conversation, not a commitment, and has no acceptance.
2. **A backlog task is a commitment** of the team: what it decided to do, with acceptance as verification names (`skills/running-a-lot/SKILL.md`, rule 20).
3. **The copilot of the owning team triages an issue** into one of: declined with a written reason, and closed; answered, and closed; accepted, becoming zero, one or several tasks that each cite the issue in the field `issue:`.
4. **An accepted issue stays open** as the reporter's view, and is closed by the pull request that completes the last of its tasks, through the platform's closing keyword, never by hand sooner.
5. **Work the team gives itself goes straight to the backlog** and needs no issue.
6. **A request to another team is an issue in that team's repository**, never a task of one's own backlog; one's own backlog may hold a task `blocked by <link>`.
7. **An update proposal is triaged before it is merged.** A major version of a base system or runtime is a task, not a merge; a version dictated by something else in the repository is not the bot's to choose; list what the bot cannot see (learning `2026-11-28-triage-of-update-proposals`).

Not checked: the triage and the field `issue:`.

## Questions to answer before proposing

- Is this told to the team, or decided by it?
- Which team owns the answer?

## Where the result goes

The issue and its closing pull request; the tasks in the backlog.
