---
id: "2026-12-09-atlas-manages-the-d1-schemas"
date: "2026-12-09"
decided: "Atlas (Pro plan, after the 30-day trial) manages the schemas of D1 declaratively: migrations are generated in Atlas's native directory format and applied by wrangler; a weekly drift check compares the schema with the declaration; the history of versions is kept in mirror tables named _history, filled by triggers; cost tables are append-only."
words: "«atlas onestamente mi va. adottiamolo … storia versioni basta una tabella speculare _history», then «ok atlas»"
supersedes: none
alternatives:
  - "Hand-written migrations: not chosen, they drift and are not checked against a declaration."
  - "A versioning scheme of the history in a separate store: not chosen, a mirror table is enough for the founder."
authorises: []
scope: ""
class: ""
end: ""
applied_in:
  - "infrastructure/"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09.

The Pro plan is a running cost inside the budget of about 50 EUR a month ([record](2026-12-09-every-readiness-checklist-is-triaged-with-the-founder-and-met-before-anima.md)); its price is checked before the trial ends. That wrangler applies Atlas's directory format and the limits of Atlas on D1 are unverified until read from their documentation ([read the documentation before writing glue](2026-12-09-read-the-documentation-before-writing-glue.md)).

## Undo

A later decision of the founder supersedes this one; the schemas remain plain SQL and survive without Atlas.
