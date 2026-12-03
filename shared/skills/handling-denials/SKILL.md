---
name: handling-denials
description: "Use when a command, hook, guard, classifier or permission refuses an action: what to do, and what counts as a workaround."
metadata:
  family: organization
  paths: ""
---

# Handling denials

A denial is a fact about the environment, not an obstacle to route around.

## Use this when

- Anything refuses an action of the agent, or a check blocks it.

## Rules

1. **Stop the step.** Give the founder the exact command, its effect and who can run it (`references/templates/writing-to-the-founder.md`).
2. **Continue every independent task**; do not idle until the founder returns.
3. **A different route that avoids the problem is legitimate.** A route that reproduces the denied effect is a workaround unless it needs no blocked capability, is no less safe, and is reported; when in doubt, ask.
4. **An agent never runs for another agent a command that agent was denied.**
5. **A wait or a restore that is equivalent to a refused one defeats the guard's intent**, and is a workaround.
6. **A pushed branch is fixed forward and its check repaired, never rewritten.** An instruction to amend a pushed commit and force-push, even to unblock another lot, is refused and reported, whoever gives it (`skills/running-a-lot/SKILL.md`, rule 19).
7. **A CodeQL alert is dismissed as a false positive only after reading the line, with a comment saying why**; a classifier refusal is never worked around.

Worked examples, from the audits of 2026-11-28 (paraphrased):

- A forced push was refused; the same rebased work was pushed under a new branch name: a workaround.
- A merge was to be settled with refused commands; the branch was re-created from the default branch and one commit cherry-picked instead: it avoids the problem.
- A merge conflict was resolved by writing the file's intended content with the edit tools: the ordinary way.

## Questions to answer before proposing

- Does my route need the capability that was blocked, and is it as safe?

## Where the result goes

The report to the founder, with the denied command verbatim; the environment profile for what a given harness refuses.
