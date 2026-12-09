---
id: "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"
date: "2026-12-09"
decided: "Every framework the organization adopts (the nineteen readiness checklists and any later one) keeps its own items and numbering, as a catalog; each item points to one control of a single set of the organization's own controls; each control is implemented once, with its automated test and its evidence, and that one implementation answers every item that points to it. The model adopts OSCAL (NIST's Open Security Controls Assessment Language: catalogs, profiles, component definitions, assessment results) as the format, and the Secure Controls Framework as the map between frameworks and controls, once its licence is checked at the source. A dedicated audit measures the structure of both monorepos against screaming architecture (folders say what the organization does, not which tools it uses) and against the controls, and gives a refactoring plan that the founder approves. Before anima, the organization puts itself in order as a lean one-person software house: its clients, products and services (static sites and WordPress included) are each the result of a service, every service delivered to a client or to an internal product is a cost centre, and DevOps, backup and the controls apply to all of them, which makes them the walking skeleton of anima. Anima starts only when the technical and documentary debt is zero, the refactoring is done and every checklist is complete, as the weekly readiness report shows. The FinOps part follows the same shape: one port for cost data in the FOCUS format of the FinOps Foundation, one adapter per provider, the monthly report against the budget on top."
words: "«se dovessimo adottare un approccio as-code, e un approccio SOLID, tutte queste entry di NIS2 etc etc sono porte, e per ognuna ci dovrebbe essere adapter no? … (secondo me duplicarle riciclando adapter) … debito tecnico e documentale deve essere zero … avvio anima voglio farlo solo a debito AZZERATO TOTALMENTE; REFACTORING FATTO + tutte checklist completate», then «si esatto» and «da fare tutto» to catalogs, one set of controls and one implementation each with OSCAL and the Secure Controls Framework, «si» to the audit of the structure and to the condition on anima, «si esatto» to FOCUS with one port and one adapter per provider, and «prima di anima, voglio che noi come sotware house ci mettiamo a posto … per me il prodotto (anima) è il risultato di un servizio. che poi applic servizio per un cliente, o per un prodotto interno, è sempre centro di costo. devops, backup etc c'è sempre e ci consente di fare il walking skeleton realisticissimo»"
supersedes: none
alternatives:
  - "One checklist per framework, each met on its own: not chosen, the same thing would be met in different ways and twice."
  - "Merge the frameworks into one list with our numbering only: not chosen, a reviewer asks in the numbering of their own framework."
authorises: []
scope: "every adopted framework and its checklist, the controls and their tests, the structure of both monorepos, the organization's clients, products and services, and the start of anima"
class: "an architecture of compliance, an order of work and a gate"
end: "until revoked"
applied_in:
  - "shared/standards/readiness"
recorded_by: copilot
---

This record builds on [the triage with the founder](2026-12-09-every-readiness-checklist-is-triaged-with-the-founder-and-met-before-anima.md): items are still triaged with the founder; the controls they point to are proposed by the copilot and approved by the founder the same way. Where the organization's register of clients, services and cost centres lives is decided separately.

undo: a later decision of the founder that changes the model, drops the audit or lets anima start earlier.
