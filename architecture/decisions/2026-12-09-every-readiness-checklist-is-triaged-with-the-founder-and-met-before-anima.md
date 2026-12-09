---
id: "2026-12-09-every-readiness-checklist-is-triaged-with-the-founder-and-met-before-anima"
date: "2026-12-09"
decided: "Work on anima, or any new product work (horizontal expansion), starts only after every item of the readiness checklists (OpenSSF Best Practices Badge at every level, OSPS Baseline, OpenSSF Scorecard, SLSA, ISO 27001 Annex A, the SRE readiness and error budget lists, DORA, the AWS Serverless Lens) is met, or is declared not applicable or excepted with its reason. Each item is triaged with the founder: the copilot gives, for each item, to whom it applies (the organization, the public monorepo, the client sites, or none) and one recommendation; the founder approves or corrects it; nothing is declared not applicable or excepted by an agent alone. A tool is adopted rather than built wherever one exists. A change to a client's site (its code, plugins, versioning, hosting or repository settings) is first told to the founder in chat, named by client only in the private monorepo, and done only after the founder's explicit pass for that change. The running cost of the organization stays within a budget of about 50 EUR a month for now, which includes the Google Workspace subscription, GitHub Team and any paid Cloudflare plan."
words: "«dovremmo risolvere tutto ciò […] prima di poter toccare anima o altro. dimmi se bisogna modificare cose in siti tipo giulia, sara etc […] siti clienti voglio prima mio lasciapassare» and, after reading the page of the checklists: «ideale è che tutta checklist la scremiamo con me che per ogni cosa o rettifico o approvo tua raccomandazione non vai in autopilota», «il mio budget è di circa 50€ al mese PER ORA. ci entra il mio abbonamento google workspace + github team + eventualmente pagare cloudflare», «volevo solo diventare una software house fatta bene anche per i già clienti prima di sviluppare anima etc (espansione orizzontale)»"
supersedes: none
alternatives:
  - "Start anima once the blockers of the audit are closed: not chosen, the founder wants every checklist resolved first."
  - "Agents mark items not applicable or excepted on their own: not chosen, the founder triages every item."
  - "Fix client sites within the stabilisation round without asking: not chosen, every change to a client site needs the founder's pass."
authorises: []
scope: "the order of work of the organization, the triage of every readiness checklist item, every change to a client's site, and the monthly running cost"
class: "an order of work, a reservation and a budget"
end: "until revoked"
applied_in:
  - "shared/standards/readiness"
recorded_by: copilot
---

The budget is the founder's figure for now («PER ORA»). The checklists are those of the weekly readiness report. The names of clients never appear in this repository; a client-site gap is reported in chat and recorded in the private monorepo.

undo: a later decision of the founder that lets anima start earlier, lifts the reservation on client sites or changes the budget.
