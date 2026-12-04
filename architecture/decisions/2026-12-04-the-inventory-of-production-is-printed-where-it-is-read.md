---
id: "2026-12-04-the-inventory-of-production-is-printed-where-it-is-read"
date: "2026-12-04"
decided: "The inventory of production is no longer a committed file: `mise run //infrastructure:inventory:show` prints it from architecture.toml when someone reads it, and the register of committed generated files loses its entry."
words: "«si ok togliamo e rigeneriamo quando serve»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Keep the committed file as an exception of the register: not chosen, the register only becomes shorter."
applied_in:
  - "infrastructure/mise-tasks/inventory/show"
  - "infrastructure/mise-tasks/generate/generators.py"
recorded_by: copilot
---

## Context

The inventory of production (decision of 2026-12-04, recover generic pieces and adopt mature CI practices) was written to `infrastructure/docs/inventory.md` by the generator. A committed generated file is edited by every change that touches its source, and the register of such files in `shared/tests/test_ci_parallelism.py` only becomes shorter.

## Decision

The generator keeps building the inventory and refusing an empty or vague declaration; the task `inventory:show` prints it, and the file is removed. The test of `inventoryOfProductionIsGenerated` fails if the file comes back.

## Consequences

No change conflicts on the inventory; a reader runs one command instead of opening a file, and the inventory is never stale.
