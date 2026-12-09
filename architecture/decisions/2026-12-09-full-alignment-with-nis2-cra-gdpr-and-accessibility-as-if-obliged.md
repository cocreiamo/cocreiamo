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

Scope of each part: NIS2 as a model for the organization's own security measures; the CRA for every product distributed, from the first release; the GDPR as processor for client sites; WCAG 2.2 AA as a floor for every site built. The CRA reporting deadlines (Art. 14) and the GDPR breach notification (Art. 33) were read from the official texts on 2026-12-09 and are cited in [the notification record](2026-12-09-a-security-address-and-written-notification-procedures.md); the other articles were read from the official texts (publications.europa.eu, CELEX XHTML) on 2026-12-09 and are verified. NIS2 Art. 2(1): the directive applies to entities which qualify as medium-sized enterprises or exceed the ceilings, so a micro enterprise is outside it; Art. 2(2)(a)(iii) brings in DNS service providers regardless of size, which is still to be checked against the guidance of the national cybersecurity agency for client domains. EAA Art. 4(5): microenterprises providing services are exempt from complying with the accessibility requirements. CRA Art. 13(8): the support period is at least five years, or the expected use time of the product if shorter. GDPR Art. 30(2): a processor keeps a record of all categories of processing carried out on behalf of a controller; Art. 30(5) lifts this for an organisation of fewer than 250 persons unless the processing is likely to result in a risk, is not occasional, or includes special categories of data, and the processing for client sites is not occasional, so the record is owed.

The founder's «si ok» to the list of already decided items (secrets in SOPS with Google Cloud KMS, administrators through Cloudflare Access with Google, the active scanners with their fixed patch times, lean observability until anima, a nightly encrypted backup to R2) is recorded in [the right shape from day 0](2026-12-09-the-right-shape-is-built-from-day-zero.md).

## Undo

A later decision of the founder supersedes this one.
