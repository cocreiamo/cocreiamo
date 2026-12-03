---
id: "2026-11-28-sequential-identifiers-collide"
date: "2026-11-28"
observed_by: copilot
observed: "Sequential identifiers (requirements, postmortems, gaps, tasks, decision records) are allocated as the next free one and collided repeatedly between parallel agents; reserving them works only while a coordinator remembers. Learnings use date and slug and cannot collide. It needs a concrete proposal (scheme, cost, migration) before any change."
evidence:
  - "cocreiamo/anima, collisions between parallel agents on 2026-11-28."
proposed_home: "check: a scheme of identifiers that cannot collide, to be proposed"
status: "promoted to requirements/shared.sysml at #64"
effectiveness_review: "By 2027-01-31: id collisions between parallel branches, 0 since the scheme"
---
