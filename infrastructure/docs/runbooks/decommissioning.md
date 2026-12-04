# Decommissioning: remove a component, a repository or an account

Use this when something of production (a repository, a Worker, a unit, a bucket, a token, an account) stops being used. The first case is the deletion of the ten repositories that the monorepo replaced, on 2026-12-04; its records are the examples of each step.

A destroy of live resources is approved by the founder for that plan only, after the list of what is destroyed was shown (`skills/approving-a-destroy/SKILL.md`). Nothing here is a standing authorisation.

## Before

- The founder has decided, and the decision is a record in `architecture/decisions/` with the thing named and an `undo:` line that says plainly when it is one-way (a deleted repository is: its history stays only in the monorepo that took it).
- The inventory (`mise run //infrastructure:inventory:show`, printed from `architecture.toml`) says what the thing is and who administers it.

## Steps

1. **Move what must stay.** The code, the records and the history that others still need go to their new home first; the old home is deleted only after that is merged (decision `2026-12-04-the-old-repositories-leave-the-code-before-they-are-deleted`: the code stops describing the thing before the thing is deleted, because the next apply would otherwise write to something that no longer exists).
2. **Take the thing out of the code in one pull request**: its entry in `repositories.json`, its rulesets, its unit, its credential hand-over, its node in `architecture.toml`, its deadline in `deadlines.yaml`. A requirement that only the thing needed retires in the same change, with its test, and says why in the decision. Then `mise run generate` rewrites the map and the inventory, and `mise run check` must pass.
3. **Revoke before deleting.** A token, an app installation or a secret that the thing held is revoked on its platform and removed from `secrets/` (the procedure is `secrets.md`; for one that may have been exposed, `leaked-credential.md`).
4. **Keep what the retention rules keep.** The state of a unit that is destroyed stays in the state store with its earlier versions (`state.md`); a log or a record that a rule requires is exported to the monorepo before the thing is deleted.
5. **Delete, through the pipeline where the thing is code, and by hand only where it was never code.** What was created by hand is listed in `configured-by-hand.yaml`; its entry leaves that file when the thing is deleted.
6. **Read back.** Plan every unit and read the summary: no difference. List the platform's objects of the same kind and confirm that the thing is gone.
7. **Record.** The Log of the work record, or the record of the apply, says what was deleted, on what date and by whose approval.

## What this procedure does not cover

A tenant's data is deleted by the rules of `docs/privacy/`, not here.
