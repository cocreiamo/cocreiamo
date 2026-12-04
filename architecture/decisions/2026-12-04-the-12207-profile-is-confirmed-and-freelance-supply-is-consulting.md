---
id: "2026-12-04-the-12207-profile-is-confirmed-and-freelance-supply-is-consulting"
date: "2026-12-04"
decided: "The profile of ISO/IEC/IEEE 12207:2026 is confirmed as written: all 30 processes and annex A.2 apply, six are tailored (6.2.4, 6.4.2, 6.4.6, 6.4.10, 6.4.11, 6.4.12), and the gaps are the open records of the profile. For supply (6.1.2), for now the contracts of the freelance clients are consulting engagements, each case on its own, not a standard supply agreement. A criterion that says the founder has read a document is met by the founder's confirmation of the summary given in the chat."
words: "«si a tutto»; «ok» to each of the three groups (agreements and organization, management, technical); on supply: «per i contratti per ora consideriamoli consulenza quindi ogni caso è a sé ok? per i freelance»; on the rule that confirming the chat summary meets a criterion of reading: «si a tutto»"
supersedes: none
alternatives:
  - "Keep the work item of the profile open until the founder reads the matrix file itself: not chosen, the founder reads only the chat, and their confirmation of the summary given there is the reading."
  - "A standard supply agreement with one template for every freelance client: not chosen, the founder treats each contract as a consulting engagement on its own for now."
  - "Close the profile and every gap record at once: not chosen, a gap record whose own condition is not met stays open with a line that says what remains."
authorises: []
scope: ""
class: ""
applied_in:
  - "model/compliance/iso-iec-ieee-12207-2026/"
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "strategy/life-cycle-records.md"
  - "compliance/README.md"
recorded_by: copilot
---

## Context

On 2026-12-04 the founder was shown, in the chat, the whole profile of ISO/IEC/IEEE 12207:2026 clause by clause in plain words, in three groups: agreements and organization, management, and technical. They answered «si a tutto» and «ok» to each group. This confirms the claim of [`iso-12207-is-claimed-tailored-by-outcomes`](2026-12-03-iso-12207-is-claimed-tailored-by-outcomes.md), which said that the matrix is read by the founder before the work item of the profile is closed. The words of the founder were not a reading of the matrix file; they are the confirmation of the summary of it.

## Decision

- The profile stands as written: 30 processes and annex A.2 apply; six are tailored (6.2.4, 6.4.2, 6.4.6, 6.4.10, 6.4.11, 6.4.12); the gaps are the open records of the profile, each with its own condition of closing.
- Supply (6.1.2), the founder's words: «per i contratti per ora consideriamoli consulenza quindi ogni caso è a sé ok? per i freelance». For now the contract of a freelance client is a consulting engagement, each case on its own. No standard supply agreement is written. The supply record is one per engagement; the records of real clients are kept in the private monorepo under `freelance/<client>/`, never in this repository, which holds only the template and the rule (`strategy/life-cycle-records.md`).
- A criterion of a record that asks the founder to have read a document is met by the founder's confirmation of the summary given in the chat, quoted. The founder answered «si a tutto» to this rule on the same day.

## Consequences

The work item of the profile is closed. The gap records are closed or left open one by one, each with what remains in its Log. The first review of the cycle of risks and processes, the proposals for a record of integration anomalies and for a place of design, the concerns of suppliers, partners and investors, and the memory of the parent session remain open, because each needs a decision or an act of the founder.

## Undo

A later decision changes the model of the freelance contracts or reopens the profile; the profile files stay as the record of what was confirmed.
