---
name: judging-a-lot
description: "Use when judging a lot or a wave before it merges: the fresh reader, its passes (the first, the later ones and how many), its findings and verdict, how a finding is fixed and where the notes go."
metadata:
  family: organization
  paths: "references/templates/judge-review.md, roles/reviewer.md"
---

# Judging a lot

The author's report is an account; the judge reads the work. `roles/reviewer.md` is this role.

## Use this when

- A pull request that is a lot is marked ready for review.
- The integrated wave goes to the default branch.
- Findings of a judge are to be fixed.
- A lot has a judged head, findings were fixed and the judge is asked again.
- Deciding how many judge passes a lot gets, or where the notes of a pass that ended with success go.
- Writing the brief of a judge or of a fixer.

## Rules

1. **The judge has fresh context, did not write the lot and does not read the author's pull request body before judging.** It reads the tasks (the acceptance) and the diff. Its model is Sonnet like every agent's, never a stronger one (`skills/composing-agents/SKILL.md`, rule 8); that it is a different agent with a fresh context is the founder's decision ([decision](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader.md)). Enforcer: the brief of the judge.
2. **Two passes.** Per lot, on its pull request; per wave, on the pull request that carries the integrated wave to the default branch. The questions are fixed in `references/templates/judge-review.md`. A machine's job is not asked: names, paths and dead code are the checks'.
3. **A finding is typed `blocking`, `question` or `note`**, with file, line and the concrete scenario in which it breaks, written as one inline review comment, one thread each (form checked: `lots:check`). A first pass blocks on the kinds of harm the lot's brief names: for a standard, what makes an agent act wrongly; for code, what loses data, lets through what must be refused, or calls tested what was not.
4. **The verdict is a commit status on the exact head commit**, context `judge/verdict` (declared once, in the template and the tool): `pending`, `failure` while a blocking finding is open, `success` when each is fixed, or rejected with a written reason in its thread that the driver has accepted (rule 6). A new push voids it by construction; what changed is judged again.
5. **The judge never fixes.** A finding is the brief of the fix: an author, the one resumed or another, answers thread by thread and resolves the threads it fixed; a thread it rejected stays open with its reason, for the driver.
6. **A blocking finding stops the lot** until fixed or rejected with a written reason (the founder's decision). Who decides a rejection: the driver, who writes the decision in the thread; if the matter is a one-way door, or the driver and the judge still disagree, it goes to the founder in a packet (the driver's reading, awaiting the founder).
7. **Each finding is later marked confirmed or rejected**, so that the judge's precision is counted from the close comment.
8. **The commands** are `mise run review:post-findings <pull request> <sha> <file>` (one review of type comment on the judged commit; a finding outside the diff or on a submodule goes into its body; an empty file posts the body alone, the record that every question was answered none) and `mise run review:set-verdict <pull request> <sha> <state> <text>`. The judge records the full sha of the head it reads first, before reading, and passes it to both. Each refuses, posting nothing, a sha that is not a commit of that pull request (another lot, the base, an unknown one). When it is a commit of the pull request but no longer the head, the verdict is recorded on the judged commit, the findings go into the review body under a heading that says the head moved, and the command says the lot must be judged again and exits non-zero. The head is read last, just before the write; a push between that read and the write is still possible, and is caught because the status is bound to the judged sha and `lots:status` shows a verdict only from the status of the current head, so the new head shows as not judged. The judge starts only on green checks (`skills/running-a-lot/SKILL.md`, rule 6).
9. **Why a fresh reader.** An author's account of its own lot overstates conformity; a sample read by another finds it. Evidence, first real run, 2026-11-29, a lot of registers and declarations: of 24 sampled claims of "met", 6 were unsound; of 12 of "not applicable", 8; an authorisation was recorded without the founder's word; the author's account showed none of it. It cost about 204 thousand tokens and 8 minutes.
10. **Only the judge writes the context `judge/verdict` and the findings review of a lot.** An author or fixer never does, for any reason and whoever asks. A proof of the commands is `review:set-verdict --proof`, which writes `judge/proof` and cannot write the real context, on a scratch pull request or a commit made for the proof; the stand-in tests stay the proof of behaviour. Enforcer: the proof mode of the tool; not checked: that an author never calls the real mode.
11. **A pass after the first judges the change since the pass before and whether that pass's findings are settled**; it does not re-open what an earlier pass judged and the change did not touch. Not re-opening means a later judge does not repeat the earlier pass's work nor dispute its judgement on matters of degree; it never means silence, and rule 13 wins over this rule.
12. **Within the change a later pass blocks on exactly what a first pass blocks on** (rule 3).
13. **A serious defect seen anywhere, including one in a part an earlier pass judged and one an earlier pass missed, is always reported, and blocks when it is of a blocking kind**: narrowing the scope of a pass never narrows the duty to report.
14. **A declaration of conformity is read whole, never sampled.** "Met" means a named test asserts the whole rule; a line is otherwise "not met: partly", naming what is checked and what is not, with a task that lists it. Sampling such a file does not converge. Example: every line of a declaration of 59 read, 56 turned "not met: partly". Not: a sample of 17, 3 overclaims found, then 7 of the 10 that remained. Source: 2026-11-29 ([learning](https://github.com/cocreiamo/architecture/blob/main/learnings/2026-11-29-a-declaration-of-conformity-was-sampled.md)). Enforcer: the brief of the judge; not checked.
15. **Why later passes are limited to the change.** Source: 2026-11-29, five passes on a standard had 6, 5, 2, 1 and 0 blocking findings, and four on a small security fix converged after the second; what made them converge was not re-opening settled matters, not a lowered bar. A first wording, "judge only the change, block only on what makes an agent act wrongly", was a wrong generalisation from judging a standard and was corrected by the judge of the pull request that recorded it ([learning](https://github.com/cocreiamo/architecture/blob/main/learnings/2026-11-29-passes-converge-when-the-brief-limits-them.md)). Enforcer: the brief of the judge; not checked.
16. **A guard is judged by `skills/designing-guards/SKILL.md`, a check by its stated boundary (`skills/writing-fitness-functions/SKILL.md`, rule 15).**
17. **A lot gets at most one judge pass and one verification** while the product is greenfield with no users. A finding of the pass is fixed in one batch (`skills/running-a-lot/SKILL.md`, rule 13) and the lot goes in; notes go to the follow-up list (rule 21). The limits are the copilot's reading of the founder's single answer to a table, not the founder's words ([decision](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-11-29-greenfield-exceptional-ways-of-working.md)).
18. **A lot that discards or removes things still gets as many passes as it needs**: data, volumes, images, history, any code whose unproved case deletes (the first order of `skills/designing/SKILL.md`).
19. **Not relaxed by the limit of rule 17**: destroying data, publishing what was not tested, secrets, rewriting pushed history, and a record that says something false. The release stays the founder's word ([decision](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-11-29-a-release-is-merged-only-when-the-founder-says.md)).
20. **The limit of rule 17 ends** when the product has its first adopter, or on the founder's word; then rule 17 is reconsidered, not kept by default. Example: a lot of workflow text, one pass, three notes on the list. Not: a fourth pass on a lot of text to answer notes.
21. **Notes do not reopen a lot.** A pass that ends with success and notes lets the lot in; the driver moves the notes to one named follow-up list that it owns, each with its owner lot. Example: three notes, three lines of the list, each naming the open lot that will touch the file. Not: one more commit on the judged lot to answer notes, which costs a heavy round and a pass. Source: 2026-11-29, every such commit cost both ([learning](https://github.com/cocreiamo/architecture/blob/main/learnings/2026-11-29-notes-do-not-reopen-a-lot.md)). Enforcer: the driver; not checked.
22. **The exception to rule 21 is a false sentence** in a requirement, a decision or a task: it is corrected before integration, or assigned in the same hour to an open lot on the same paths, and the assignment is written where the sentence is. A note is not a false sentence because it is a matter of degree or taste; the judge types a false sentence blocking, not note.
23. **The judge asks which protections the change removes, not only which tests;** a test count does not show coverage. The field is `Coverage removed or weakened` of `references/templates/lot-pull-request.md` (learning `2026-11-29-coverage-removed-none-was-true-of-tests-only`).

Not checked: whether a finding is right; whether the judge read the diff before the body; whether the model differs. Proved once: a commit status can be set on a head commit by the sign-in in use (the pull request that records this skill).

## Questions to answer before proposing

- What would this judge have missed that the author's report hid?
- Is each finding a scenario, not an opinion?
- What did the change since the last pass touch, and is each earlier finding settled? Is anything serious seen outside the change reported?
- Does this lot discard or remove anything, or publish? Has the limit of rule 17 ended?
- Is this note a false sentence, or an improvement? Which open lot owns the path, and is the note on the follow-up list?

## Where the result goes

`references/templates/judge-review.md`, the pull request's review threads and the status of its head commit; the follow-up list of the driver for the notes, and the brief of the judge for the number of passes.
