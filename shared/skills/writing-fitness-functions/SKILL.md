---
name: writing-fitness-functions
description: "Use when adding, reviewing or retiring a check, a test that guards a promise, or a guard, refusal or scan that keeps a bad case out: what a correct check states, how it is seen failing, and how a guard is shaped so it is not completed one case per review."
metadata:
  family: organization
  paths: "tests/**, model/**"
---

# Writing fitness functions

A fitness function is more architectural than specific to the implementation. How they are executed and required is the platform's (`agents/platform.md`).

## Use this when

- Adding a check, a requirement that is a check, or a test that guards a promise.
- Reviewing a check, or asking whether one should still exist.
- Writing a refusal, a mark, a validation, a deny list, a scan or any check that stands between a mistake and its effect.
- Judging one (`references/templates/judge-review.md` asks the questions of rules 1 and 2).

## Rules

1. **It protects an architectural property**: a promise of the system that stays true while implementations change (every service is bounded, every dependency is pinned, nothing reaches the outside except through the entry), stated without naming a product or an implementation.
2. **It has a reason to exist**: it cites the decision, requirement or class of defect it guards, and one can say what would silently break without it. If nobody can, it is an end in itself.
3. **It quantifies over a set discovered from the system** ("every unit", "no step"), never a hand-kept list: a new member is covered the day it appears, and an uncovered member is the violation.
4. **It is implementation-agnostic**: still right after the adapter or tool is replaced. It checks the contract or the observable effect, and structure only when the property is structural.
5. **A limit is a declared threshold** with its unit, machine class and dated evidence; a default always exists, an override is declared configuration, and the absence of a limit is the violation.
6. **It has been seen failing**: mutation testing changes its code and a test must fail on each mutant, under the floor of its package that may only rise (`mutationScoresFollowTheFloor`); where mutation does not reach (a test that reads the repository), a companion feeds it a realistic violation, and where cheap the real artefact is mutated once to see it caught. Source: the founder's decision of 2026-12-11 ([decision](../../../architecture/decisions/2026-12-11-mutation-testing-renovate-and-the-agent-port.md)).
7. **Its failure names the violator and what to do next.** The failure of a size limit on texts says: split, move a whole rule to the skill that owns it and leave a pointer; never shorten or join lines. Source: 2026-11-29, four agents shortened text at a limit, eight times in a day, before being told to split.
8. **It declares its moment** (commit, review, promotion, runtime) and costs what that moment can afford.
9. **One property, one function**: it does not repeat what another check, the type system or the construction already guarantees; when the property becomes true by construction, it is retired with a recorded reason.
10. **It is stable**: it does not fail on a legitimate refactoring; one that fails without a real violation more than once is redesigned, not rerun.
11. **It is not self-serving**: it does not check the existence or formatting of its own artefacts for their own sake. A check on the way of working is legitimate when it guards a recorded decision, and is marked process, apart from checks on the product.
12. **It is the cheapest sufficient evidence**: first make the wrong thing impossible by construction (generated from one typed source), then by type (it does not compile), then by a contract test at the boundary; a check is what remains when none of those can reach (`skills/closing-boundaries-by-design/SKILL.md`, rule 3). A check is written in TypeScript as a pure function of its inputs, with its companion declared by `fitness(<RequirementName>, ...)` of `shared/core`; not in Python or in shell.
13. **A check, and the requirement that states it, claim only what the check proves**: a check that a cited rule number exists does not prove it is the rule meant, and says so; what only a reader can catch is named, and left to the judge. Source: 2026-11-29, the citation check.
14. **A check is not trusted on what a branch can write**: rule 13 limits what a check claims, `skills/verifying-hosted-first/SKILL.md`, rule 10, limits who may write what it trusts.
15. **The boundary of an automated check is stated, not chased.** A check stops a contributor from doing the wrong thing by mistake through an ordinary road. Deliberate circumvention inside a change (reflection, a name built in pieces, parsing another command's output) is the reviewer's to refuse, and the text of the requirement says so in plain words, with the consequence if it happened. The judge does not block on a circumvention that the text states as out of the check's reach; it does block on a text that claims more than the check proves (rule 13). Example: "the check finds a literal name; a name built in pieces is for the reviewer, and the image would then be unpinned". Not: a check extended by one more exotic road at each pass. Source: 2026-11-29, three passes each found a more exotic road before the boundary was written. Enforcer: the judge's reading; not checked.
16. **A test fails; it does not act.** A test of a refusal runs the command with stand-ins for every external tool, so that a regressed refusal shows as "the command went on" and nothing real starts. Example: the stand-in of the image builder records its call and the test asserts it was not called. Not: a test that lets the real builder run if the refusal is lost. Source: 2026-11-29, a judge's mutant started a real image build from a test. Enforcer: the judge's mutation of the refusal; not checked.
17. **A pattern or an exclusion is tried on the real command it was written for**, read from the file that holds it, and not only on the examples of its own tests. Example: a companion built from a line of the product's script. Not: a companion written from the pattern's own idea of the command. Source: the copilot, 2026-11-29, to be reviewed by the founder. Enforcer: the judge's reading; not checked.
18. **A change to what a check does changes the requirement that states it in the same change** (learning `2026-11-29-a-fix-left-its-requirement-saying-the-old-thing`).
19. **A quality measure is ratcheted.** Its floor is the level measured today, rounded down; the check fails below the floor, and fails when the measure is more than a point above it, so the floor is raised in the same change that raised the measure and never lowered. A measure too slow for the commit moment runs in its own job, never under a raised budget. Example: the coverage of each folder (`requirements/coverage-floors-follow-the-measure.sysml`). Not: one floor for several components, or a floor left at an old level. Source: the founder's decision of 2026-12-04, «ratchet si ovvio» ([decision](../../../architecture/decisions/2026-12-04-patch-times-coverage-floors-and-central-audit-logs.md)). Enforcer: `coverageFloorsFollowTheMeasure`.

Rules 20 onwards: a guard keeps a bad case out. How it is shaped decides whether it is finished once or completed one case per review. The general heuristics are `principles/designing.md`.

20. **A guard is written as positive evidence of the good case, never as a list of ways to fail.** A guard that enumerates bad cases (a deny list of arguments, a scan for spellings, a list of places a variable may be set) is completed one case per review. Write it so that the good case is declared explicitly and everything else is refused, or so that the refusal sits at the single point where the thing happens: one resolver that refuses, every entry point running the guard itself, in its own process. A scan may stay only as a second net, and is named so. The judge asks of every guard: is this a list of ways to fail, and where is the single point? Example: a completion mark written only for a run declared whole. Not: a mark refused by a list of the ways to be partial; a guard run once in a job whose later step is a new process. Source: 2026-11-29, three lots, three times ([learning](../../../architecture/learnings/2026-11-29-a-guard-is-evidence-of-the-good-case.md)). Enforcer: the judge's question; not checked.
21. **Declare versus use: what is hidden from ordinary code because it must not be used yet is still seen by the checks of what it declares** (licence, pin, version, name). Example: an entry marked not yet adopted is skipped by the code that copies entries and read by the pinning check. Not: one hiding that makes every reader, the checks included, blind to the entry. Source: 2026-11-29, entries hidden from every reader made the pinning check blind exactly for the entries about to be copied ([learning](../../../architecture/learnings/2026-11-29-hidden-from-use-must-stay-declared.md)). Enforcer: the judge's reading; not checked.
22. **Code that discards durable data fails closed.** It deletes only what it can prove it created and nothing else has touched; a question it could not answer is never treated as answered "no"; when the proof is missing it stops and tells the operator what it found and what to do. Source: 2026-11-29, a product's first-start guard that could delete a restored database, and a script in which one failed read dropped the identity database of a completed engine ([decision](../../../architecture/decisions/2026-11-29-code-that-discards-durable-data-fails-closed.md)). Enforcer: the judge's reading; a test per such code that its unproved case deletes nothing.
23. **The best guard is the one that cannot be bypassed because the wrong thing cannot be written.** Where two files must agree, generate one from the other or both from a typed source (a caller of a reusable workflow takes its secrets from the callee); where it cannot be generated, type it; a scan or a contract test is the last rung (`skills/closing-boundaries-by-design/SKILL.md`, rule 3). A guard is TypeScript, a pure function with its companion; not a shell scan of text. Source: the founder's decision of 2026-12-09 ([decision](../../../architecture/decisions/2026-12-09-yaml-and-hcl-are-wiring-logic-is-typed.md)).
24. **Every readiness item is labelled by its nature**, so that nobody builds a check for what a default settles, nor leaves a duty to memory: _paved road_ (a default makes it met without thinking), _fitness function_ (an automated check fails when it is violated), _both_, or _manual_ (an organizational or legal duty, checked on a schedule). The paved road is preferred where one can exist; a manual item names its schedule. Example: the security headers of a site are a paved road of the shared site workflow. Not: an item with no label, or a check written for what a default already makes true. Source: the founder's decision of 2026-12-09, «ok» to the three labels. Enforcer: the reviewer's reading; not checked.

## Questions to answer before proposing

The review question for a model: what architectural promise does this protect, and name a change of implementation that should not break it: does it?

- Is this a list of ways to fail? Where is the single point at which the thing happens?
- What does hiding this entry from use hide from the checks of what it declares?

## Where the result goes

The requirement of the model, with its marker for the moment and its test, seen failing by the mutation score of its package (`requirements/requirements-model.md`).

The records cited by the rules, as links: `references/sources.md`.

The guard, with its test, seen failing by mutation (`skills/writing-fitness-functions/SKILL.md`, rule 6); the judge's finding where it is a list.
