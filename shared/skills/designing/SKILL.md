---
name: designing
description: "Use when taking or proposing any design decision, by any team: the way of working, in four orders, not the output."
metadata:
  family: organization
  paths: ""
---

# Designing

Heuristic work is all design: the way of working is standardised, not the output. These are heuristics to follow, from the copilot's enumeration, not yet tested against evidence.

## Use this when

- Taking, proposing or reviewing any design decision.

## Rules

**First order, the act**

1. State the problem in one sentence before any solution.
2. Separate what is known, assumed and unknown.
3. Read what exists (code, logs, measurements, the documentation of the pinned version) before proposing.
4. One recommendation, with the alternative rejected and why; the founder leads the design: propose, get the decision, then build.
5. With thin evidence, choose what is cheapest to reverse.
6. Build the smallest thing that can be visibly wrong before the complete one.
7. Say first how you would know it is wrong.
8. Every bound explicit: no resource, time, size or retry without a declared limit.
9. Fail early and loudly: a missing input stops with a message naming it, never a silent default.
10. One fact, one home: point, do not copy.
11. Code that discards durable data fails closed: `skills/designing-guards/SKILL.md`, rule 3.
12. A guard is positive evidence of the good case, never a list of ways to fail, and what is hidden from use stays seen by the checks of what it declares: `skills/designing-guards/SKILL.md`.
13. Order work by the lead time it removes: what makes every later round cheaper goes first, and a rule learnt from a recurring defect is written into the standard the same day ([decision](../../../architecture/decisions/2026-11-29-lead-time-first.md)).
14. A defect is solved at its root: name the root cause and its class, fix the instance when it is cheap, and bring the design options that would remove the class; the copilot acts on the one it recommends when it is reversible and reports, and asks the founder for one that is not (`skills/one-way-doors/SKILL.md`). Rule 4 is the way to ask, rule 14 the case where no asking is needed: when both could apply, reversibility decides, and a doubt about it is asked. Source: the copilot, 2026-11-29, to be reviewed by the founder. Enforcer: postmortem, hand-back.
15. A stated cause marks each link of its mechanism as read or assumed. Wherever a root cause is written (a postmortem, a gap, a skill rule, a code header, a pull request description), every link says READ and where (a source file at a pinned commit, a log line, a reproduced trial) or ASSUMED; a cause with an assumed link is called a hypothesis in every place it appears and says what evidence would decide it; a reviewer checks the read links at their source. Not: a likely cause written as the cause. Source: 2026-11-30, product repository pull request 81: a hypothesis of capacity, handed to an author as likely, was refuted by the logs; the author then wrote that an adopted client sends a timed-out request again, which the pinned source refuted (its retry layer is discarded), and the claim had spread to four files before a judge read the source. Enforcer: the judge reads each read link at its source.
16. Each design area ends with a completeness pass: what mature projects of this kind have that we lack, adopted or skipped, each with a reason (learning `2026-11-28-completeness-pass`).
17. Open technology first (principle P7 of `architecture/strategy/principles.md`): prefer open-source technology with a compatible licence; a service run by a third party is used only if it is on the list of allowed providers, `architecture/strategy/allowed-providers.md`, and a closed dependency has a recorded reason and an exit.

18. Requirements are written by the method of `skills/specifying-requirements/SKILL.md`: concerns, use cases with an attacker, a state model, requirements with a method and assumptions, the what-happens-if review, and the founder's yes. This skill does not repeat it.

**Second order, the consequences**

1. Ask "then what?" twice: who must do something because of this, and when.
2. What does it make easy to do wrong later?
3. What happens at the limit: full, slow, absent, duplicated, late?
4. What does it cost every time, not only once?
5. Who finds out when it breaks, and how? If nobody, it is not done.
6. What does the default do for someone who never reads the documentation?
7. What becomes impossible to change afterwards?
8. What does it teach the next agent by example?
9. What does it do to work in parallel: shared files, machine, queue?
10. What does it do to the reader's attention: length, noise, false alarms?

**Third order, the structure**

1. What fails twice has its cause in the structure: find the shape that makes it likely.
2. Make the wrong thing impossible by construction rather than a rule to remember.
3. Put the check at the moment the mistake is made, not at the end.
4. Declare a fact once and derive the rest.
5. Keep the unit of change equal to the unit of ownership and of verification.
6. Make independent work touch independent files.
7. A measure states what it includes and where it holds.
8. Keep feedback shorter than the work it judges; when verification is slow, batch it, never skip it.
9. A gesture repeated by hand is a missing mechanism.
10. For what is live or irreversible, separate who proposes, who approves and who applies.

**Fourth order, the rules about rules**

1. A rule names its trigger and its enforcer, or it is a wish.
2. A rule cites the event or decision it comes from.
3. Adding a rule asks which rule it replaces or which mechanism makes it unnecessary; a new process category states its cost and which existing process it replaces (learning `2026-11-28-new-process-states-its-cost`).
4. Judge rules by effect (did the class recur), not by form.
5. A check must be seen failing; a rule must be seen preventing.
6. When a rule and the practice diverge, change one of them at once.
7. An exception has a reason and an end; without an end it is a new rule.
8. The method applies to itself.
9. What had to be said twice is written down.
10. Judge every rule by whether it reduces the founder's interventions.

## Questions to answer before proposing

- Which order am I in: the act, its consequences, the structure, or the rules?
- Which rule did I skip, and is that a reason or an omission?

## Where the result goes

The proposal to the founder; a decision in [`decisions/`](../../../architecture/decisions); a rule in the home that `skills/writing-standards/SKILL.md` gives.
