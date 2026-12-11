---
id: "2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps"
date: "2026-12-04"
decided: "Six answers on the gaps of the 12207 profile. (1) A problem report may name an interface across repositories, and the work check requires its description. (2) Every folder of the monorepo that has a design keeps it in model/design/. (3) No concerns are stated for suppliers, partners and investors for now. (4) What happens to a client's data at the end of the relationship, export, erasure and retention, is written now as requirements and as a generic procedure. (5) The first quarterly review of risks and processes is held with the founder in the next session. (6) The parent session moves its own memory to the private monorepo."
words: "«si» to the six recommendations of the parent session; on the concerns of suppliers, partners and investors: «nessuno per ora»; on the data at the end of a client relationship: «Scrivi fin da subito export, cancellazione eccetera, come farli ... al momento ho [the clients] ... sono [the client sites], WordPress su Hostinger per ora, quindi non abbiamo ancora i loro siti dentro il nostro monorepo, però possiamo già definire il modo di fare ... quando toccheremo quei repo di quei siti vedremo la compliance»"
supersedes: none
alternatives:
  - "Wait to write the data requirements until the client sites are in the monorepo: not chosen, the founder wants the way of doing it defined now and the compliance read when those repositories are touched."
  - "Invent concerns for suppliers, partners and investors so that the map is complete: not chosen, none are stated for now."
  - "A scheduled workflow that runs the contract tests of a provider against its consumers now: not chosen here, the field and the check of the record come first; the workflow waits for the first interface that two folders share."
applied_in:
  - "work/2026-12-03-record-integration-anomalies-and-interface-checks.md"
  - "work/2026-12-03-give-every-repository-a-place-for-design.md"
  - "work/2026-12-03-stakeholder-concerns-without-a-requirement.md"
  - "work/2026-12-03-operation-maintenance-and-disposal-records.md"
  - "work/2026-12-03-process-and-risk-review-cycle.md"
  - "runbooks/ending-a-client-relationship.md"
  - "model/stakeholder/"
recorded_by: copilot
---

## Context

The founder was asked, in the chat, the questions that the gap records of the 12207 profile left open ([`the-12207-profile-is-confirmed-and-freelance-supply-is-consulting`](2026-12-04-the-12207-profile-is-confirmed-and-freelance-supply-is-consulting.md)). The answers are in their words above; the answer on data speaks of the clients, and their names are not written here (the repository is public): they are client sites.

## Decision

1. An integration anomaly is a problem report with the field `integration: <folder>/<interface>` and a section `## Interface`; `mise run work:check` fails one without the section. The declaration of an interface in the model of its provider is by the convention below, and the contract tests of the interface are those of the requirement `componentInterfacesHaveContractTests`.
2. The design of a folder is `model/design/`, SysML files beside the requirements, one file per design element, with `satisfy <requirement> by <element>;`. The folder is created only where there is a design to put in it.
3. Suppliers, partners and investors have no stated concerns for now; the record of the concerns is closed on that.
4. The requirements of export, erasure and retention of a client's data are written now (`model/stakeholder/`), with a generic procedure for a client site hosted outside the monorepo on a managed WordPress host (`runbooks/ending-a-client-relationship.md`). The record of each real client is in the private monorepo under `freelance/<client>/`. The retention period in the procedure is the copilot's proposal until the founder confirms it.
5. The first quarterly review of the risks and of the processes is held with the founder in the next session; the record stays open until it is held.
6. The parent session moves its memory to the private monorepo itself; that record is left to it.

## Consequences

The records of the gaps are closed or updated one by one. The compliance of the client sites is read when their repositories are touched, not before.

## Undo

A later decision changes any of the six answers; the requirements and the procedure are plain files.
