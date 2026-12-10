---
id: "2026-12-10-the-ten-facts-of-the-organization-are-answered"
date: "2026-12-10"
decided: "The ten facts of shared/compliance/components.cue that only the founder can answer are answered as the copilot proposed in chat, with one correction: the client sites run WordPress. Every answer is reviewed by 2027-06-10; two also have a trigger that reopens them earlier."
words: "«ok tutte le risposte che hai detto» (to the ten proposed answers); on the ninth, which the proposal had wrong: «hai tolto wordpress da [the two client sites]??» (the names of the clients are withheld, the repository is public)"
supersedes: none
alternatives:
  - "Leave the facts asked: not chosen; every item that reads an asked fact counts as applicable, which overstates the work."
  - "Answer runs-wordpress no, as first proposed: wrong; the founder corrected it, both client sites are WordPress."
applied_in:
  - "shared/compliance/components.cue"
  - "shared/readiness/compliance.json"
recorded_by: copilot
---

## Context

The compliance model asks ten facts no code can derive. The copilot proposed an answer to each in chat; the founder accepted all of them and corrected the ninth. The answers below are the copilot's formulation, which the founder approved as a whole (a bulk approval, listed item by item).

Undo: a later decision changes an answer; each fact is one value in `shared/compliance/components.cue`.

## Decision

| #   | Fact                               | Answer                                             | Reopens earlier when                                     |
| --- | ---------------------------------- | -------------------------------------------------- | -------------------------------------------------------- |
| 1   | processes-minors-data              | no                                                 |                                                          |
| 2   | takes-payments                     | no, today                                          |                                                          |
| 3   | processes-personal-data            | yes: the product rogita will process personal data |                                                          |
| 4   | is-dns-or-registrar-reseller       | no, today                                          | the organization becomes a reseller of DNS or of domains |
| 5   | is-essential-or-important-entity   | no: a microenterprise in no NIS2 sector            |                                                          |
| 6   | places-products-on-the-eu-market   | no, today                                          | the first release of anima or rogita: it becomes yes     |
| 7   | receives-mail-on-own-domain        | yes                                                |                                                          |
| 8   | is-a-microenterprise-under-the-eaa | yes                                                |                                                          |
| 9   | runs-wordpress                     | yes (corrected: the proposal said no)              |                                                          |
| 10  | has-staff                          | no                                                 |                                                          |

Every answer is to be reviewed by 2027-06-10 (six months); past that date the fact counts as asked again.

## Consequences

- Correction of 9: the proposal said no WordPress, which was wrong; both client sites are WordPress sites, kept in the private monorepo.
- A detector cannot guard 9 across repositories from here. The private client registry (`freelance/facts/clients.cue` of the private monorepo) declares a WordPress theme for each client site, but the compliance check runs in the public monorepo, whose CI cannot read the private one, and copying the fact here would give it a second source. The public detector `wordpress-theme` contradicts a `no` only when a WordPress theme lands in this tree. The guard that closes the gap belongs to the private monorepo, which can read this public fact: a check there that fails when a client declares a theme and `runs-wordpress` here is not `true`.
- The triggers of 4 and 6 are not computed: whoever releases anima or rogita, or starts reselling DNS or domains, reopens the fact.
