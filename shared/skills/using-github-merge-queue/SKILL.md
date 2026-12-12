---
name: using-github-merge-queue
description: "Use when changing what a workflow runs in the GitHub merge queue for an entry: judging an entry on its own files to skip a heavy suite for a text-only change, the event payload and its refs, the compare limit, and cancelling stale queue runs with a job that holds a right."
metadata:
  family: technology
  paths: ".github/workflows/**, .github/actions/**"
---

# Using the GitHub merge queue

What the merge queue gives a run and what a workflow can do with it, each rule with how it is known. Read on 2026-11-30 unless a rule says otherwise. The triggers and required checks of workflows are `skills/using-github-actions/SKILL.md`; the install of tools in a queue run is `skills/using-mise/SKILL.md`, rule 11.

## Use this when

- Skipping a heavy suite for an entry that changes only text.
- Changing how the runs of an entry that was regrouped or removed are cancelled.
- Reading the payload of the event `merge_group`.

## Rules

1. **What the event carries** (the schema of `merge_group` in octokit/webhooks): `head_sha` is the commit of the group, `base_sha` its parent, `head_ref` its full ref (schema read on 2026-12-09; the example ref is not in it), for example `refs/heads/gh-readonly-queue/main/pr-104-<sha>`. In `gh run list --event merge_group` the branch of a queue run is that ref without `refs/heads/`, and the commit in it is the one the entry was grouped on, so a regrouping changes it. Unverified: that `base_sha` of an entry stacked on another is the commit of the one ahead.
2. **The compare endpoint lists "up to 300 changed files for the entire comparison", on the first page only** (docs.github.com, REST, commits, compare two commits): a list of 300 is not trusted.
3. **This repository groups by `HEADGREEN`, so a run of the queue compares with the default branch, never with the entry ahead.** With `HEADGREEN` "only the commit at the head of the merge group" must pass its required checks (docs.github.com, REST, repository rules, `grouping_strategy`), so the head's run has to check every entry the branch does not hold yet: the base is `origin/main`, and the guard `mergeQueue` of the workflows refuses `merge_group.base_sha`. An entry may be judged on its own files only under `ALLGREEN`, where each entry's commit must pass. Every entry still gets a run of its own: "Merge limits do not combine `merge_group` builds" (docs.github.com, managing a merge queue). Neither page says a failed group is split. Read 2026-12-12.
4. **A lane that skips the heavy suite for a text-only entry lists the entry's files and runs the whole suite on any doubt:** one file outside the declared text-only paths, a list that cannot be told or a failure of the job. The verdict job passes saying what it skipped. A path that the build or a test reads never goes into the list, and a test derives that from what the heavy jobs read. Unverified: the whole path on the platform until the first queue run of a text-only entry.
5. **Write nothing of the platform's text to `GITHUB_OUTPUT`, a file name least of all:** a name with a newline would add a line. Summaries are counts only; steps that append a command's output print hashes, identifiers, declared names, versions and digests, never a path of a change.
6. **Stale queue runs are cancelled by one job.** A queue run is keyed by its head ref and cancels the run of its group, which alone cancels nothing, because a regrouped entry has a ref of its own; the first failing shard stops the others. A job cancels the queued and in-progress runs of the workflow whose ref has the same base and pull request number and another commit, earlier than itself, never a run of another pull request.
7. **That job is the one job of the file that holds `actions: write`,** because cancelling another run needs it and the token of a job reads only by default; the right also lets a job dispatch and re-run workflows and delete runs, artifacts and caches, so the job's code is one step that runs the command and nothing else. It runs the command from the tree of the queue entry and not from the default branch: the workflow file is the entry's (the event's `GITHUB_SHA` is the group's commit), so a file of the default branch would not lessen what an entry can do with the right. It reads no secret, runs only in the queue and nothing waits for it, so that a failure to cancel stops no merge. Unverified: the cancelling itself, until a second entry of one pull request runs.

## Questions to answer before proposing

- Is every path of the text-only list one that neither the build nor a test of the heavy jobs reads?
- What does the entry do when the list of files cannot be told: does it run the whole suite?
- Does a job that holds a right run only in the queue, and does anything wait for it?
- Is a fact about the event read (a page, a payload, a run) or assumed, and is it marked?

## Where the result goes

The text-only paths to a declaration file of the repository; the jobs to its workflow; the commands to its tasks. Related skills: `using-github-actions`, `using-mise`.

## Sources

- https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue: merge methods, grouping setting, merge_group trigger, prefix of the queue branches. Read 2026-12-09, GitHub merge queue version none (hosted service).
- https://docs.github.com/en/rest/repos/rules: `grouping_strategy` and the other parameters of the rule `merge_queue`. Read 2026-12-12, GitHub REST version none (hosted service).
- https://docs.github.com/en/rest/commits/commits#compare-two-commits: up to 300 files for the whole comparison, shown on the first page only. Read 2026-12-09, GitHub REST version none (hosted service).
- https://raw.githubusercontent.com/octokit/webhooks/main/payload-schemas/api.github.com/merge_group/checks_requested.schema.json: head_sha, base_sha, head_ref, base_ref of the merge_group payload. Read 2026-12-09, octokit webhooks version main.
- https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-jobs-with-conditions: a skipped job reports success. Read 2026-12-09, GitHub Actions version none (hosted service).
