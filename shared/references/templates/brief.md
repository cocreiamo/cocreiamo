# Brief

The sequence of a lot, from the first commit to closed, is `skills/running-a-lot/SKILL.md`: every agent reads it first, and no brief restates it. The whole instruction an agent gets for one lot, which is one pull request (`skills/running-a-lot/SKILL.md`, rule 1). Copy the headings and fill every one; a heading that does not apply says "none". Point to a task, a decision or a rule; never copy it.

## Lot

The role, the branch (from the integration branch of its wave, never pushing to it) and the number of its draft pull request. Also the sequence of the work this lot is part of (`skills/running-a-lot/SKILL.md`, rule 6): what comes before it, what comes after and depends on it, what else is in flight on the same paths, and any act that is not wanted (a re-run, a push, an edit of a shared file).

## Tasks it closes

The ids of the backlog tasks. The task says what and why and holds the acceptance as verification names; the pull request marks them done in the same change.

## Owned paths

The globs the agent may change, as intention; nothing else. A change needed outside them is a request in the pull request body. The platform shows the files actually changed.

## Forbidden paths

Each path another lot or team owns, with who owns it; generated and locked files.

## Decisions taken

Each decision already taken that the lot depends on, with its source, and the design note of the wave.

## Known and assumed

What is known, with its evidence; what is assumed; the unknown and the first test that resolves it, written before anything is built.

## Options considered

The existing options: the catalogue, adopted sources, established practice with named precedents. Custom code is last and is a gap.

## Reserved identifiers

The requirement, task, gap and other identifiers reserved for this lot, so that parallel lots cannot collide; none if none.

## Effort and stop

How much work the lot deserves, and the point at which the agent reports instead of going on.

## Before you design a guard

Only when the lot writes a guard, a refusal or a check; otherwise "none". Read `skills/designing-guards/SKILL.md` (rule 1: the good case declared and everything else refused, or the refusal at the single point where the thing happens, never a list of ways to fail; rule 2: what is hidden from use stays seen by the checks of what it declares) and `skills/writing-fitness-functions/SKILL.md`, rules 15 and 16 (state the boundary of the check, in plain words, with the consequence; a test fails, it does not act). Say here where the single point is.

## Verification

The sequence of `skills/running-a-lot/SKILL.md`: hosted first, push early, a draft pull request, the blocking watch; no ready with a check red. The mandatory pull-request conventions of the target repository go in here (for anima the full Review checklist items 1 to 18). Whole run outside the queue: granted once / none (`skills/protecting-heavy-runs/SKILL.md`, rule 3); none is the default when nothing is written.

## Report

The pull request body (`references/templates/lot-pull-request.md`), updated; the close comment is written by the driver.
