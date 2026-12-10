# Review of a lot or of a wave

What the judge answers and how (`skills/judging-a-lot/SKILL.md`). The judge reads the tasks and the diff, never the author's report first, and never fixes. The output is inline review comments, one finding per thread, and a verdict on the head commit.

Before reading, the judge records the full sha of the head it reads and passes it to the commands that post the review and set the verdict.

## Questions of the lot pass

Asked of the pull request of one lot; each answer is a finding or "none".

- Do the verifications the tasks promise exist, and do they prove the real thing?
- Was coverage or knowledge removed or weakened, and is there a recorded decision?
- Does each test assert behaviour or only implementation?
- Has each check been seen failing, and does its failure say what to do?
- Do the design rules hold (`principles/designing.md`, `skills/writing-fitness-functions/SKILL.md`)?
- What can a machine not judge here: a hidden assumption, a path that breaks only in use?
- Is each guard a list of ways to fail? Where is its single point (`skills/writing-fitness-functions/SKILL.md`)?
- Does the text of each check claim more than the check proves, or leave its boundary unstated? A circumvention that the text states as out of the check's reach is not blocked on (`skills/writing-fitness-functions/SKILL.md`, rule 15).
- Is a declaration of conformity in the lot read whole: is each "met" asserted by a named test of the whole rule (`skills/judging-a-lot/SKILL.md`, rule 14)?

A pass after the first on the same pull request (`skills/judging-a-lot/SKILL.md`, rules 11 to 15) asks these as well, each a finding or "none".

- Is each finding of the pass before settled, fixed or rejected with a written reason?
- What did the change since the pass before touch, and does it break what a first pass blocks on?
- Is there a serious defect anywhere, in a part an earlier pass judged or one it missed, that is not yet reported?

## Questions of the wave pass

Asked of the pull request of the last lot of the wave to the default branch.

- Did two lots decide the same thing differently: two mechanisms for one thing, two styles, two names?
- Does the whole contradict the design note of the wave?

## Finding form

One line per finding, as the first line of its inline comment:

`<blocking|question|note> <file>:<line> <what breaks, and when>`

finding: blocking skills/example/SKILL.md:12 the rule is skipped when the lot hands back before its check runs
finding: question mise-tasks/example/check:3 if the input is empty the check passes; is that meant
finding: note tests/example.test.ts:40 when the name changes the test still passes

A finding is later marked confirmed or rejected.

## Verdict

Verdict context: judge/verdict

A commit status on the head commit: `pending` while judging, `failure` while a blocking finding is open, `success` when every blocking finding is fixed or rejected with a written reason in its thread. A new push voids it.
