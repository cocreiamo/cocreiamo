---
name: designing-guards
description: "Use when designing or reviewing a guard, a refusal or a check that must keep the wrong thing out: how it is shaped so that it is not completed one case per review, and what it must still let a check see."
metadata:
  family: organization
  paths: "tests/**, model/**"
---

# Designing guards

A guard keeps a bad case out. How it is shaped decides whether it is finished once or completed one case per review. The general heuristics are `skills/designing/SKILL.md`; what a check may claim is `skills/writing-fitness-functions/SKILL.md`.

## Use this when

- Writing a refusal, a mark, a validation, a deny list, a scan or any check that stands between a mistake and its effect.
- Judging one (`references/templates/judge-review.md` asks the questions of rules 1 and 2).

## Rules

1. **A guard is written as positive evidence of the good case, never as a list of ways to fail.** A guard that enumerates bad cases (a deny list of arguments, a scan for spellings, a list of places a variable may be set) is completed one case per review. Write it so that the good case is declared explicitly and everything else is refused, or so that the refusal sits at the single point where the thing happens: one resolver that refuses, every entry point running the guard itself, in its own process. A scan may stay only as a second net, and is named so. The judge asks of every guard: is this a list of ways to fail, and where is the single point? Example: a completion mark written only for a run declared whole. Not: a mark refused by a list of the ways to be partial; a guard run once in a job whose later step is a new process. Source: 2026-11-29, three lots, three times ([learning](../../../architecture/learnings/2026-11-29-a-guard-is-evidence-of-the-good-case.md)). Enforcer: the judge's question; not checked.
2. **Declare versus use: what is hidden from ordinary code because it must not be used yet is still seen by the checks of what it declares** (licence, pin, version, name). Example: an entry marked not yet adopted is skipped by the code that copies entries and read by the pinning check. Not: one hiding that makes every reader, the checks included, blind to the entry. Source: 2026-11-29, entries hidden from every reader made the pinning check blind exactly for the entries about to be copied ([learning](../../../architecture/learnings/2026-11-29-hidden-from-use-must-stay-declared.md)). Enforcer: the judge's reading; not checked.
3. **Code that discards durable data fails closed.** It deletes only what it can prove it created and nothing else has touched; a question it could not answer is never treated as answered "no"; when the proof is missing it stops and tells the operator what it found and what to do. Source: 2026-11-29, a product's first-start guard that could delete a restored database, and a script in which one failed read dropped the identity database of a completed engine ([decision](../../../architecture/decisions/2026-11-29-code-that-discards-durable-data-fails-closed.md)). Enforcer: the judge's reading; a test per such code that its unproved case deletes nothing.
4. **The best guard is the one that cannot be bypassed because the wrong thing cannot be written.** Where two files must agree, generate one from the other or both from a typed source (a caller of a reusable workflow takes its secrets from the callee); where it cannot be generated, type it; a scan or a contract test is the last rung (`skills/closing-boundaries-by-design/SKILL.md`, rule 3). A guard is TypeScript, a pure function with its companion; not a shell scan of text. Source: the founder's decision of 2026-12-09 ([decision](../../../architecture/decisions/2026-12-09-yaml-and-hcl-are-wiring-logic-is-typed.md)).

## Questions to answer before proposing

- Is this a list of ways to fail? Where is the single point at which the thing happens?
- What does hiding this entry from use hide from the checks of what it declares?

## Where the result goes

The guard, with its test and its `_detects_violation` companion (`skills/writing-fitness-functions/SKILL.md`, rule 6); the judge's finding where it is a list.
