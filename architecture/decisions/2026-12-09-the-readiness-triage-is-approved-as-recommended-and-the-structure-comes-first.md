---
id: "2026-12-09-the-readiness-triage-is-approved-as-recommended-and-the-structure-comes-first"
date: "2026-12-09"
decided: "The founder approves every recommendation of the readiness triage as recommended: 1,168 items across 19 checklists, each assessed and then adversarially verified by agents, with its status, evidence, applicability, recommendation, verify method, nature (paved road, fitness function, both, or manual) and target requirement; this includes the 8 items recommended as not applicable. One correction, as a rule: for a service that has no pricing API, a hand-written adapter (prices kept as code) is acceptable (item FINOPS-DATA-INGESTION). The order of work is: first finish what is almost complete, then what is partial, then what is missing, and nothing is left half done. No agent builds on the current structure before the structure is reorganized into its target shape."
words: "«ok non li riesco a leggere tutti. procediamo con approvo tutto come raccomandato -> chiudiamo bene ciò che è quasi completo, poi parzialmente completo e poi facciamo tutto ciò che è mancante, evitiamo cose fatte a metà»; for FINOPS-DATA-INGESTION: «approvo ma sappi che per servizi senza api di prezzi possiamo fare handcoded»; on the order: «prima riorganizzare già il tutto nella forma to be (niente swarm agentico che costruisce su cose sbagliate) … chiudere cose in corso o sospese libera capacità cognitiva (niente cose fatte a metà)»"
supersedes: none
alternatives:
  - "Read and approve the 1,168 items one by one in chat: not chosen, the founder cannot read them all and approves them as recommended."
  - "Start with the missing items, which are the largest gap: not chosen, the founder wants what is almost complete closed first, then the partial, then the missing, so that nothing stays half done."
  - "Build the missing items on the current structure and reorganize afterwards: not chosen, agents would build on a wrong structure; the structure comes first."
  - "Hold the 8 items recommended as not applicable for a second look: not chosen, the approval covers them."
authorises: []
scope: "the triage of the readiness checklist items and the order of work that follows it"
class: "an approval of recommendations, an order of work and a rule on pricing adapters"
end: "until revoked"
applied_in:
  - "shared/standards/readiness"
recorded_by: copilot
---

This record narrows [the decision that every readiness checklist is triaged with the founder](2026-12-09-every-readiness-checklist-is-triaged-with-the-founder-and-met-before-anima.md): there the founder approves or corrects the recommendation for each item; here the founder's blanket approval is the triage, and it is done. That decision otherwise stands, including that nothing is declared not applicable or excepted by an agent alone: the 8 items are not applicable because the founder approved them.

## What was approved

The bulk approval covers the list of recommendations of the triage: 1,168 items across 19 checklists. Each item was assessed by an agent and then adversarially verified by another, and carries its status, evidence, applicability (to whom it applies), recommendation, verify method, nature (paved road, fitness function, both, or manual) and target requirement.

## Where the triage data lives

The outputs of the agents are kept by the copilot, outside this repository. They will be imported into the checklists in the migration to the single mechanism (OSCAL catalogs to SysML requirements). They are not pasted here.

## The correction

For a service without a pricing API, a hand-written adapter, with the prices kept as code, is acceptable. It applies to item FINOPS-DATA-INGESTION and, as a rule, to every service that publishes no pricing API.

## Order of work

1. Finish what is almost complete.
2. Then what is partial.
3. Then what is missing.
4. Nothing is left half done: work in progress or suspended is closed first, which frees capacity.
5. No agent builds on the current structure before the structure is reorganized into its target shape.

undo: a later decision of the founder that corrects an item, changes the order of work or lifts the rule on pricing adapters.
