---
id: "2026-12-04-layered-units-stay-unwired-and-a-tenant-as-the-unit-study-is-prepared"
date: "2026-12-04"
decided: "The layered units of infrastructure (dns, sites, email, status, edge) are not wired to each other with outputs today. A design study is prepared on the tenant as the unit of state, plan and apply: which pieces stay platform and how to migrate, to be brought to the founder for a yes or no."
words: 'mi sembra fragile. forse l''unità "transazionale" è il singolo tenant? ... ok'
supersedes: none
alternatives:
  - "Wire the layered units with dependency outputs now: not chosen, the founder found the layers fragile and asked whether the tenant is the unit; wiring would harden the shape that may be replaced."
  - "Change the units straight away to one unit per tenant: not chosen, the founder asked for a study to decide on first (no code before the design is agreed)."
authorises: []
scope: ""
class: ""
applied_in:
  - "tenant-as-the-unit (in the private knowledge base)"
recorded_by: copilot
---

The founder's first sentence was their remark on the layered units; the «ok» answered the copilot's proposal: do not wire outputs between the layered units today, prepare a design study on the tenant as the unit, which pieces stay platform and how to migrate, and bring it for a yes or no. The words field joins the two quotations with an ellipsis.

undo: a later decision wires the units or adopts the study.
