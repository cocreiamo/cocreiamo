---
state: closed
incident: "2026-12-10-incident-the-stacked-pull-requests-stalled-the-integration"
protection: "the checks that fail a pull request whose base is not main and a new agent pull request beyond five open (branch feat/queue-never-stalls), and the registers split one file per entry (branch feat/no-conflict-hotspots)"
---

# What happened

The timeline is the Log of the incident record. For about a day the integration into main stopped. A large base pull request (#146) carried about 15 others stacked on it. When the queue squashed the base, every stacked branch conflicted with main. Rebuilding them took a night of manual work, and in the morning a flaky test and conflicts on shared files emptied the queue again.

## Impact

- Lead time: about a day for every change of both monorepos. One pull request merged in the morning, against a queue that can merge about 40 an hour.
- Rework: a reconcile commit merged into 14 branches, 5 resolved by hand, and one faulty resolution redone.
- Founder time: decisions waited, and the founder asked for an audit.

## The cause

- The work was stacked on a large batch, not integrated into main in small pieces. READ: 15 pull requests had a base other than main (`gh pr list`, 2026-12-11).
- The queue squashes, and squashing cuts the history that stacked branches share with the base. READ: the queue's merge method is SQUASH (`infrastructure/source-control/rules.tf`), decided on 2026-12-04.
- Lanes merged each other's branches, so faults spread. READ: the reports of the lanes of 2026-12-10.
- Every lane edits the same shared files: the in-house register and the generated files. The local merge drivers do not run on GitHub. READ: the conflicting files of the reconcile merges.
- A flaky test ejects a whole queue group. READ: queue run 48749639905.
- More lanes ran (13) than the queue absorbs, against the session's own rule of 4 to 5. READ: memory `subagents-sonnet-in-repo-folder.md`.
- The incident was not recorded before the fixes. READ: this record was written on 2026-12-11.

## Contained and restored

#146 and #162 merged. The stacked branches were reconciled with main and taken over by lanes. Every pull request now targets main.

## The corrective action

The to-be flow plan approved on 2026-12-11, built as pull requests into main:

- Branch feat/queue-never-stalls:
  - no stacking and at most five open agent pull requests, both as checks;
  - flaky tests detected and quarantined with Trunk Flaky Tests;
  - unfinished work behind a feature flag or an abstraction, not a stack;
  - work ordered by cost of delay.
- Branch feat/no-conflict-hotspots: registers split one file per entry, generated files out of the commits, the fast checks before every push.
- Branch feat/flow-is-measured: lead time, work in progress, first-pass yield and queue ejections measured daily.
- The private monorepo gets the same.
- The session's memory holds at most five lanes and no stacking (private #74).

## Effectiveness review

2026-12-21. Counted then, from the flow measures:

- pull requests with a base other than main: target 0;
- queue ejections caused by flaky tests: target 0;
- conflicts after a merge on the registers or generated files: target 0;
- median lead time from open to merge: target under 4 hours.
