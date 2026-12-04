---
id: "2026-12-04-a-clients-data-is-kept-90-days-after-the-engagement-unless-agreed-otherwise"
date: "2026-12-04"
decided: "At the end of an engagement the data of a client that the organization still holds is erased 90 days after the end, unless the client agreed a different period; the period is written in the engagement record at its start."
words: "«si ok» to «Dati dei clienti: alla fine di un incarico li cancelliamo dopo 90 giorni, salvo un accordo diverso con il cliente?»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "No default, each engagement states its own period: not chosen, a default keeps an engagement that forgot to state one from keeping data for ever."
  - "A longer default, such as one year: not chosen, 90 days is enough to answer a question about the delivery, and data kept longer is a risk with no use."
applied_in:
  - "runbooks/ending-a-client-relationship.md"
recorded_by: copilot
---

## Context

The procedure for the end of a client relationship ([`the-founder-answers-the-open-questions-of-the-12207-gaps`](2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps.md), answer 4) proposed 90 days as the retention period and left it to the founder. The founder confirmed it in the chat.

## Decision

The retention period after the end of an engagement is 90 days by default. An engagement may agree another period with the client; it is written in the engagement record at its start. Erasure follows the procedure, on the client's request or at the end of the period, whichever comes first.

## Consequences

The requirement `aClientsDataIsKeptForADeclaredPeriod` has a default to check against: an engagement record without a period means 90 days.
