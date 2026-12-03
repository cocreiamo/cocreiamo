---
name: reporting-to-the-leader
description: "Use when the driver reports progress, an estimate or a discovery to the person who leads: the one list of what is left, the first lines of a report, when a step may be called the last, and writing for a reader who was not there."
metadata:
  family: organization
  paths: "references/templates/writing-to-the-founder.md"
---

# Reporting to the leader

The leader reads reports against one list of what is left and was not there while the work was done. The form of a message is `references/templates/writing-to-the-founder.md`; done and decided are kept apart by `skills/learning-cycle/SKILL.md`, rule 9.

## Use this when

- Reporting progress, an estimate or a discovery to the person who leads.
- Something is found on the way that adds work.

## Rules

1. **What is left is one list, and it is the backlog of the repository.** The tasks still open, in the order they will be done, each in plain words, are the list; a task is done only when the thing is on the default branch or done on the platform (the backlog holds the intention, `skills/running-a-lot/SKILL.md`, rule 20; work the team gives itself goes straight to it, `skills/triaging-issues/SKILL.md`, rule 5; the plan lives in the repository, `skills/composing-agents/SKILL.md`, rule 4). Something found on the way becomes a task in the same turn it is found. Example: a defect met at night is a task before it is a sentence of a report. Not: a checklist kept beside the backlog (an issue, a session's notes), or a discovery that exists only as a story in a report; the notes of a judge keep their own single list (`skills/judging-a-lot/SKILL.md`, rule 21). Source: 2026-11-30, over one night each discovery of a coordinating agent reached the leader as an event of its own (four defects, three new lots, two changes of plan) with no single list of what remained; the list then written was an issue beside the backlog. Enforcer: the leader's reading; not checked.
2. **Every report starts with which tasks of the list moved** (done, added, reordered) and how many remain in the current block; the detail comes after. A report that adds work says so in its first line. Example: "Moved: 2 done, 1 added (a defect found by the first whole run); 5 remain in this block." Not: a report that opens with the story of the last discovery. Source: 2026-11-30, each report was well formed and none could be read against a list. Enforcer: the judge's reading of the report; not checked.
3. **No step is called the last before the first whole run.** Until everything has run together once on the real path, an estimate says what has never run together and that a first whole run usually finds defects. An estimate names what it depends on (own work, the leader's word, another team) and gives no duration that cannot be known. Example: "Not yet run together: the build, the promotion and the first start." Not: "only the last step is left" before that run. Source: 2026-11-30, the leader was given to understand that only the last step was left; that step was the first run of everything together and found four defects. Enforcer: the judge's reading of the report; not checked.
4. **A report is written for someone technical who did not follow the work.** It names each thing by what it does before its label (a pull request number, a task id or a job name is added after, never used alone); the first time it mentions a mechanism it says what it is in one clause; when the leader shows they have lost the thread, the next report re-introduces the whole in one page before continuing. Example: "the check that builds the image on every merge (job `build`)". Not: "PR 12 is green and TASK-9 follows". Source: 2026-11-30, the leader, technical but away from the work, had imagined everything finished and asked how the pipeline works. Enforcer: the judge's reading of the report; not checked.
5. **The leader's own actions are tasks of the same list, marked as theirs**, in their place in the order. Example: a task "leader: approve the release" among the others. Not: a request that appears only in a paragraph of a report. Source: 2026-11-30, as rule 1 of this skill. Enforcer: the leader's reading; not checked.

## Questions to answer before proposing

- Does the first line say which tasks moved and how many remain?
- Is everything the report adds or finds already a task of the backlog?
- Does each label come after what the thing does?

## Where the result goes

The backlog of the repository, and the first lines of each report (`references/templates/writing-to-the-founder.md`).
