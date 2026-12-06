---
id: "2026-12-06-12207-and-29148-before-the-product"
date: "2026-12-06"
decided: "The product stays frozen until ISO/IEC/IEEE 12207:2026 and ISO/IEC/IEEE 29148:2018 are done and everything is aligned to them. In parallel: the open gaps of the 12207 profile are closed, the 29148 profile is written, the requirements model gains a skill and rules for concerns, assumptions, attributes, a baseline and set checks, the implied requirements are extracted backward and the existing requirements realigned, and the requirements of the factory are written without building it. The parked items that serve neither standard stay parked, each kept visible as a requirement not yet satisfied. 12207 and 29148 run together; ISO/IEC 42001 and OWASP DSOMM come after. Everything runs autonomously; at the end the founder runs a clean-context reviewer over the requirements and reviews them."
words: "«si prodotto fermo piu a lungo.» «ok parcheggiate ma che siano buchi che sappiamo che dobbiamo chiudere e che non dimentichiamo vedi tu se requisiti non soddisfatti o cosa.» «ok per [12207 e 29148 insieme, la 42001 dopo]» «Prodotto fermo. In parallelo: chiusura delle lacune aperte della 12207, profilo 29148, skill e regole dei requisiti, estrazione all indietro e riallineamento dei requisiti esistenti, requisiti degli agenti autonomi (gruppo B) senza costruzione. Il gruppo C resta parcheggiato. Tutto in autonomia; alla fine lanci tu il revisore a contesto pulito e fai la tua revisione. 42001 e DSOMM dopo.» On the memory of the parent session: «però fallo»."
supersedes: none
authorises: []
scope: ""
alternatives:
  - "One standard at a time, 29148 after 12207 is fully aligned: not chosen, the two run in parallel lanes on disjoint files."
  - "Start the product while the standards are aligned: not chosen, the founder wants the product built once on aligned foundations."
  - "Delete or forget the parked items: not chosen, each stays as a requirement not yet satisfied."
applied_in:
  - "architecture/compliance/README.md"
recorded_by: copilot
---

## Decision

1. The product (Anima and every business unit) is frozen until both standards are done and aligned.
2. Five lanes run in parallel: the open 12207 gaps; the 29148 profile; the skill, rules and checks of the requirements model; the backward extraction and realignment of the existing requirements; the factory's requirements, not built.
3. The parked items (charts on the status site, the assistant always on, the organization router and its delivery, the assistant's identity, approval links in notifications, the assistant sending only out-of-threshold measures, the metrics in the product's observability) stay `future`, each traced to a requirement that the model reports as not yet satisfied.
4. The memory of the parent session moves to the private monorepo now (the 12207 gap of its dispensation).
5. The end: the founder runs a clean-context reviewer and reviews; the founder's yes fixes the baseline.
