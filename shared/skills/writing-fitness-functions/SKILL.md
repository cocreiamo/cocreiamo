---
name: writing-fitness-functions
description: "Use when writing, reviewing or retiring a fitness function or any automated check: what makes one correct and not an end in itself."
metadata:
  family: organization
  paths: "tests/**, model/**"
---

# Writing fitness functions

A fitness function is more architectural than specific to the implementation. How they are executed and required is the platform's (`agents/platform.md`).

## Use this when

- Adding a check, a requirement that is a check, or a test that guards a promise.
- Reviewing a check, or asking whether one should still exist.

## Rules

1. **It protects an architectural property**: a promise of the system that stays true while implementations change (every service is bounded, every dependency is pinned, nothing reaches the outside except through the entry), stated without naming a product or an implementation.
2. **It has a reason to exist**: it cites the decision, requirement or class of defect it guards, and one can say what would silently break without it. If nobody can, it is an end in itself.
3. **It quantifies over a set discovered from the system** ("every unit", "no step"), never a hand-kept list: a new member is covered the day it appears, and an uncovered member is the violation.
4. **It is implementation-agnostic**: still right after the adapter or tool is replaced. It checks the contract or the observable effect, and structure only when the property is structural.
5. **A limit is a declared threshold** with its unit, machine class and dated evidence; a default always exists, an override is declared configuration, and the absence of a limit is the violation.
6. **It has been seen failing**: a companion feeds it a realistic violation, and where cheap the real artefact is mutated once to see it caught.
7. **Its failure names the violator and what to do next.** The failure of a size limit on texts says: split, move a whole rule to the skill that owns it and leave a pointer; never shorten or join lines. Source: 2026-11-29, four agents shortened text at a limit, eight times in a day, before being told to split.
8. **It declares its moment** (commit, review, promotion, runtime) and costs what that moment can afford.
9. **One property, one function**: it does not repeat what another check, the type system or the construction already guarantees; when the property becomes true by construction, it is retired with a recorded reason.
10. **It is stable**: it does not fail on a legitimate refactoring; one that fails without a real violation more than once is redesigned, not rerun.
11. **It is not self-serving**: it does not check the existence or formatting of its own artefacts for their own sake. A check on the way of working is legitimate when it guards a recorded decision, and is marked process, apart from checks on the product.
12. **It is the cheapest sufficient evidence**: first make the wrong thing impossible by construction, then a static check, then a behavioural test; the function is what remains when construction cannot do it.
13. **A check, and the requirement that states it, claim only what the check proves**: a check that a cited rule number exists does not prove it is the rule meant, and says so; what only a reader can catch is named, and left to the judge. Source: 2026-11-29, the citation check.
14. **A check is not trusted on what a branch can write**: rule 13 limits what a check claims, `skills/verifying-hosted-first/SKILL.md`, rule 10, limits who may write what it trusts.
15. **The boundary of an automated check is stated, not chased.** A check stops a contributor from doing the wrong thing by mistake through an ordinary road. Deliberate circumvention inside a change (reflection, a name built in pieces, parsing another command's output) is the reviewer's to refuse, and the text of the requirement says so in plain words, with the consequence if it happened. The judge does not block on a circumvention that the text states as out of the check's reach; it does block on a text that claims more than the check proves (rule 13). Example: "the check finds a literal name; a name built in pieces is for the reviewer, and the image would then be unpinned". Not: a check extended by one more exotic road at each pass. Source: 2026-11-29, three passes each found a more exotic road before the boundary was written. Enforcer: the judge's reading; not checked.
16. **A test fails; it does not act.** A test of a refusal runs the command with stand-ins for every external tool, so that a regressed refusal shows as "the command went on" and nothing real starts. Example: the stand-in of the image builder records its call and the test asserts it was not called. Not: a test that lets the real builder run if the refusal is lost. Source: 2026-11-29, a judge's mutant started a real image build from a test. Enforcer: the judge's mutation of the refusal; not checked.
17. **A pattern or an exclusion is tried on the real command it was written for**, read from the file that holds it, and not only on the examples of its own tests. Example: a companion built from a line of the product's script. Not: a companion written from the pattern's own idea of the command. Source: the copilot, 2026-11-29, to be reviewed by the founder. Enforcer: the judge's reading; not checked.
18. **A change to what a check does changes the requirement that states it in the same change** (learning `2026-11-29-a-fix-left-its-requirement-saying-the-old-thing`).
19. **A quality measure is ratcheted.** Its floor is the level measured today, rounded down; the check fails below the floor, and fails when the measure is more than a point above it, so the floor is raised in the same change that raised the measure and never lowered. A measure too slow for the commit moment runs in its own job, never under a raised budget. Example: the coverage of each folder (`requirements/coverage-floors-follow-the-measure.sysml`). Not: one floor for several components, or a floor left at an old level. Source: the founder's decision of 2026-12-04, «ratchet si ovvio» ([decision](../../../architecture/decisions/2026-12-04-patch-times-coverage-floors-and-central-audit-logs.md)). Enforcer: `coverageFloorsFollowTheMeasure`.
20. **Every readiness item is labelled by its nature**, so that nobody builds a check for what a default settles, nor leaves a duty to memory: _paved road_ (a default makes it met without thinking), _fitness function_ (an automated check fails when it is violated), _both_, or _manual_ (an organizational or legal duty, checked on a schedule). The paved road is preferred where one can exist; a manual item names its schedule. Example: the security headers of a site are a paved road of the shared site workflow. Not: an item with no label, or a check written for what a default already makes true. Source: the founder's decision of 2026-12-09, «ok» to the three labels. Enforcer: the reviewer's reading; not checked.

## Questions to answer before proposing

The review question for a model: what architectural promise does this protect, and name a change of implementation that should not break it: does it?

## Where the result goes

The requirement of the model, with its marker for the moment, its test and its `_detects_violation` companion (`requirements/requirements-model.md`).

The records cited by the rules, as links: `references/sources.md`.
