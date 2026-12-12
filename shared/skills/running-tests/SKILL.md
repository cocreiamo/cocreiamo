---
name: running-tests
description: "Use when adding, running, timing or reorganising tests and checks of any repository: the moments they run at, what each may touch, one entry point per moment, parallelism, budgets and caching."
metadata:
  family: organization
  paths: "tests/**, .github/workflows/**"
---

# Running tests

Tool-agnostic: it states what a repository must declare and do, never which runner does it. Where checks run for agents, budgets of hosted jobs, waiting and what a lot's checks read are in `skills/verifying-hosted-first/SKILL.md`, which has its own numbering.

## Use this when

- Adding a test or a check, or deciding when it runs.
- A run is slow, flaky or too heavy for the machine.

## Rules

1. **Four moments, declared and never guessed from speed.** Commit: no identity and no real state. Review (before the merge, hosted, a read-only identity against real state allowed): what the pull request is reviewed on. Promotion (after the merge): what releases or applies. Runtime: scheduled against the live system. A wave is not a moment: it is how many blocks share one review-level verification.
2. **At commit only what needs nothing outside the process and the repository.** The one network allowed is fetching pinned, checksummed tools and providers into a cache; with a warm cache the commit moment runs offline.
3. **One entry point per moment, runnable locally and in CI with the same result**; a workflow step is one call to it, and the entry point is a typed command (TypeScript, tested with Vitest; `skills/closing-boundaries-by-design/SKILL.md`), never a script of shell or Python. Where it runs by default is rule 1 of `skills/verifying-hosted-first/SKILL.md`. The exception: a verification that needs an identity only the pipeline holds runs hosted only.
4. **Every test declares what it shares and what it disturbs**: named resources with a mode (read, write in its own namespace, exclusive); its class follows from that.
5. **Parallel by default, in processes**, with workers from the declared capacity of the machine class, never from the processor count; random order with the seed printed; a test that passes only on a second attempt has failed. Where a tool cannot randomise or report a seed, that is a gap of the tool, recorded in the repository's gaps, not a rule the repository fails. In a public repository standard runners cost nothing: split a heavy suite into parallel jobs up to the declared concurrent-job budget (learning `2026-11-28-heavy-suite-in-one-job`).
6. **Budgets are declared per moment and per machine class** as thresholds of the model, even when generous, each stating what its measure includes, the machine class and the dated evidence (`requirements/requirements-model.md`); the measure is read from the runner's own total.
7. **No fixed sleep as a wait**: poll a condition against a patience that is separate from any requirement threshold.
8. **Names created outside the process** derive from a run id and a worker slot, carry the run's label, and are removed by that label.
9. **A cached check names every input in its key** (the content of its inputs and the pinned version of the tool), writes its marker only after a pass, and has a test that a changed input invalidates it. That is not a removal.
10. **Lightening the commit moment moves a test to the moment it belongs to; it never deletes or weakens a check.** A real removal is recorded as deliberate with its reason.
11. **A live system changes one unit at a time, the plan read between** (the core).
12. **The adopter's trial gates a release.** At promotion a test runs the commands of the getting-started guide; and before each release an agent with fresh context, only the public documentation and the released artefact and no access to the repository, tries to start and use the product (`roles/adopter.md`). Its list of where it got stuck is attached to the release pull request, which the founder alone merges (`skills/crossing-a-one-way-door/SKILL.md`, rule 6).
13. **A test carries no secret-shaped literal**: it builds the value at run time.
14. **A rerun is not a fix.** A test that passes on a rerun has a cause: the hand-back says "rerun, not fixed", and the cause gets its own small lot with a reproduction. Example: a write-then-exec race failed 106 of 300 rounds and 0 of 300 after every executable was written to a staging name, closed and renamed before any thread forked. Not: "flaky, passed on the second run" as a closing line. Source: 2026-11-29 ([learning](../../../architecture/learnings/2026-11-29-a-rerun-hid-a-race.md)). Enforcer: the judge's reading of the hand-back; not checked.
15. **Work is done test-first.** The unknown of a task is its first failing test, written before the thing is built; and a check is seen to fail, on a realistic violation, before it is trusted (`skills/writing-fitness-functions/SKILL.md`, rule 6). Example: the test of a refusal is red against the code without the refusal, then green. Not: a test written after the code, or a check never seen failing. Source: the copilot, 2026-11-29, to be reviewed by the founder. Enforcer: the mutation score of every measured package (`mutationScoresFollowTheFloor`); the judge's reading for the order of work.
16. **The record of what is under test is written once** and checked unchanged at the end of the suite (learning `2026-11-29-a-test-replaced-the-image-under-test`).

## Questions to answer before proposing

- Which of the four moments is this, and where is that declared (the marker of the requirement)?
- What does it share or disturb, and under which budget on which machine class?
- Does it need the network, and can a warm cache avoid it?

## Where the result goes

The moment of each check is the marker `@FitnessFunction { trigger = Trigger::<moment>; }` of its requirement; budgets are thresholds of the model; a tool's limit is an entry of the repository's gaps.
