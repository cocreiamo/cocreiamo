---
name: reviewing-standards
description: "Use at each promotion to review every skill, charter, core line and template against the standard, and to process the learnings inbox; the prompt the reviewing model receives."
metadata:
  family: organization
  paths: "compliance/reviews/**, references/templates/review-report.md"
---

# The review at each promotion

At each promotion a model reads all standards and the learnings register and writes a dated report. The deterministic part is held by the model: the report exists and names every file it reviewed, and no learning stays captured beyond the threshold.

## Use this when

- A promotion is prepared in a repository that holds standards.
- Writing the review report (`references/templates/review-report.md`, to [`compliance/reviews/<promotion>.md`](https://github.com/cocreiamo/architecture/tree/main/compliance/reviews)).

## Rules

1. **Reviewer**: a fresh-context model that did not write the standards under review.
2. **The prompt it receives** is the text of this skill's section below, the files to review, and nothing else.
3. **Output**: the report, with `reviewed` listing every file read and one finding per line; each finding becomes a task, and each learning is promoted or rejected with its status updated in the same change.
4. **The judgement is the model's** and is repeated at each promotion; the checks that make it hold are the deterministic ones of the model.

## Questions to answer before proposing

The prompt:

> Read every file under `agents/`, `skills/` and `references/templates/`, then [`learnings/`](https://github.com/cocreiamo/architecture/tree/main/learnings). For each file apply the questions of `skills/writing-standards/SKILL.md` and its size budget. Then check coherence: no two files state one fact; no rule contradicts another; every core line names its enforcer and applies to every action of every team; every charter points instead of restating; every pointer resolves; and for the comments in the files of a change, apply the two tests of `skills/writing-comments/SKILL.md`. Then, for each learning with status `captured`, decide: promote it (name the home, write it, set the status) or reject it (give the reason). Write the report from `references/templates/review-report.md`: list every file you read in `reviewed`, every learning handled in `learnings`, and one finding per line stating the file, the problem and the proposed task. Do not fix files in the review; report.

## Where the result goes

[`compliance/reviews/<promotion>.md`](https://github.com/cocreiamo/architecture/tree/main/compliance/reviews); findings go to the backlog as tasks.
