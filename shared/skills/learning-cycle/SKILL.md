---
name: learning-cycle
description: "Use when something is learned during work (a defect, a surprise, a wrong guess, a platform behaviour), when handing back, or when processing the learnings register."
metadata:
  family: organization
  paths: "learnings/**, references/templates/learning.md"
---

# The learning cycle

What is learned is recorded where it belongs and becomes a rule, a form or a check; nothing is left to memory.

## Use this when

- Handing back a task: the field `Learnings` is mandatory.
- Adding or processing an entry of the register.

## Rules

1. **Learnings are kept in [`learnings/` of `cocreiamo/architecture`](https://github.com/cocreiamo/architecture/tree/main/learnings), one file per learning**, so that two agents never conflict. The file name and the id are `<date>-<slug>`; the template is `references/templates/learning.md`.
2. **Fields**: `id`, `date`, `observed_by` (a role, never a person), `observed` (one sentence), `evidence` (a run id, file and line, documentation URL, or command and output; in a public repository never a value, an identifier or a subtenant's name), `proposed_home` (`skill`, `charter`, `template`, `check`, `gap`, `register`, `decision`, `postmortem` or `core`, then what), `status`.
3. **Status** is `captured`, `promoted to <home> at <commit>` (a commit of the default branch, such as the merge commit, or `#<pull request>`: a commit of a squashed branch does not resolve), or `rejected: <reason>`.
4. **A learning that can be written into its real home in the same change goes straight there**; the register is the inbox and audit trail for the rest, and the entry is then written already promoted.
5. **The hand-back has a mandatory field `### Learnings`**, one line per learning with its file, or `none`. The shared repository holds no hand-back template yet: the product repository adds the field to its own.
6. **The review processes the inbox** at each promotion (`skills/reviewing-standards/SKILL.md`): each captured entry is promoted or rejected, and none stays captured for more than the threshold of promotions held in the model.
7. **At the close of each wave, the effect of the rules is counted**: per class named in the learnings and postmortems, the recurrences after the date of the rule meant to prevent it; a rule whose class recurs is redesigned as a mechanism or retired. The command is specified here, not yet built, and it reads the `class` field the learning template now carries ([learning](https://github.com/cocreiamo/architecture/blob/main/learnings/2026-11-29-the-effect-of-a-rule-is-not-counted.md)).
8. **An agent keeps no private memory of what it learns.** What an agent learns goes to the shared standard: first choice an improved rule of a skill, a role or a template, which authors and judges read before working; a learning file is the record of what was observed, never the remedy by itself. The same day, and a session that starts from the repository's own instructions for agents and its plan and not from a private note, are the driver's additions, to be reviewed by the founder. The driver keeps the plan in the repository (the design note of each wave, the backlog) and writes the handover (`references/templates/handover.md`); the founder's decisions go to [`decisions/`](https://github.com/cocreiamo/architecture/tree/main/decisions). The founder's words: «non voglio che usi piu la tua memoria. tutto ciò che diventa un tuo apprendimento va in .github dove devi come memoria condivisa, possibilmente la lezione che ti porti a casa come procedura migliroamento skill o system prompt. sempre ciò.» ([decision](https://github.com/cocreiamo/architecture/blob/main/decisions/2026-11-29-an-agent-keeps-no-private-memory.md)). Example: a lesson learnt at noon is a changed rule of a skill by evening, with the learning file beside it. Not: a memory note, or a learning file left `captured` as if it were the fix. Enforcer: the driver's reading; not checked.
9. **A report separates what is done from what is decided but not done.** Done is on a branch, with its commit; decided and not done is listed apart; a learnt rule is solved only when it is in a skill or a template, and a report says plainly when it is not yet (`references/templates/writing-to-the-founder.md`). Example: "Done: rule written in the skill, commit abc1234 on the branch; decided, not done: the check that enforces it". Not: "solved" for a lesson that so far is only a learning file or a note. Source: 2026-11-29, the founder read as done what the driver later listed as still to do. Enforcer: the judge's reading of the report; not checked.
10. **A learning is public text**: its evidence names no value or real subtenant name; the plan it came from stays in (`principles/secret-if-it-fails-when-known.md`).
11. **A study ends as a dated, sourced technology skill**; each of its rules says whether it was read (source, date), observed, or `Unverified:`.

## Questions to answer before proposing

- Is there evidence that someone else can re-run or read?
- Is the proposed home the one the trigger of `skills/writing-standards/SKILL.md` gives?

## Where the result goes

[`learnings/<id>.md`](https://github.com/cocreiamo/architecture/tree/main/learnings); when promoted, the status names the file and commit that now hold the rule.
