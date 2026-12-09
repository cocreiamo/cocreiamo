---
id: "2026-12-09-full-alignment-with-nis2-cra-gdpr-and-accessibility-as-if-obliged"
date: "2026-12-09"
decided: "The organization aligns fully with NIS2, the Cyber Resilience Act, the GDPR and accessibility as if it were obliged. It is a micro enterprise, outside the scope of NIS2 (Art. 2(1)) and exempt from the European Accessibility Act as a service provider (Art. 4(5)), and adopts them anyway. Every product it distributes follows the CRA from day one, with a support period of at least five years (Art. 13(8)). For client sites it is a GDPR processor: a data processing agreement template per client and a record of processing activities under Art. 30(2). Every site it builds meets WCAG 2.2 level AA."
words: "«io so che sono escluso da NIS2, ma è best practice allinearci a essa. voglio avere LA FORMA GIUSTA da giorno 0. nis2, cra, accessibilità e gdpr giusto fin da subito. non facciamo solo ciò per cui siamo obbligati»"
supersedes: none
alternatives:
  - "Align only with what the organization is obliged to: not chosen, the founder wants the right shape from day 0 ([principle](../../shared/principles/the-right-shape-from-day-zero.md))."
  - "Align when a client or a regulator asks: not chosen, the alignment would then be redone under pressure."
authorises: []
scope: ""
class: ""
end: ""
applied_in:
  - "architecture/decisions/2026-12-09-one-mechanism-for-compliance-catalogs-requirements-and-tests.md"
recorded_by: copilot
---

The words were said in Italian on 2026-12-09.

Scope of each part: NIS2 as a model for the organization's own security measures; the CRA for every product distributed, from the first release; the GDPR as processor for client sites; WCAG 2.2 AA as a floor for every site built. The CRA reporting deadlines (Art. 14) and the GDPR breach notification (Art. 33) were read from the official texts on 2026-12-09 and are cited in [the notification record](2026-12-09-a-security-address-and-written-notification-procedures.md); the other articles named here (NIS2 Art. 2(1), EAA Art. 4(5), CRA Art. 13(8), GDPR Art. 30(2)) are unverified until read when their controls are written.

The founder's «si ok» to the list of already decided items (secrets in SOPS with Google Cloud KMS, administrators through Cloudflare Access with Google, the active scanners with their fixed patch times, lean observability until anima, a nightly encrypted backup to R2) is recorded in [the right shape from day 0](2026-12-09-the-right-shape-is-built-from-day-zero.md).

## Undo

A later decision of the founder supersedes this one.
