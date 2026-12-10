---
id: "2026-12-10-client-sites-never-count-against-the-organization"
date: "2026-12-10"
decided: "The founder answers the nineteen questions of the human acts of compliance: yes to seventeen, recorded as attestations; two-step sign-in on the WordPress administrators of the client sites is not done now; the backups of the client sites are on and no restore was ever tried. The client sites are worlds apart: their controls belong to each client project's own statement of applicability and never count against the organization. The organization has one person for this year."
words: "«si tutto tranne per siti clienti non c'è due fattori (non risolviamo ora) sono mondi a sè onestamente non devono intaccare nostra fedina. per ora sono monopersona. non ho provato ripristino siti clienti.»"
supersedes: none
alternatives:
  - "Count the client sites in the organization's record: not chosen; the founder: «sono mondi a sè onestamente non devono intaccare nostra fedina»."
  - "Split every mixed control into two controls, one per world: not chosen; a catalog item names one control, so the split is a marked client-sites part of the same control, which each count reads or leaves out."
applied_in:
  - "shared/compliance/schema.cue"
  - "shared/compliance/records.cue"
  - "shared/compliance/components.cue"
  - "shared/tools/src/lib/compliance.ts"
  - "shared/requirements/the-organization-never-counts-a-client-site-part.sysml"
  - "shared/skills/keeping-compliance/SKILL.md"
  - "work/2026-12-10-a-restore-of-a-client-site-was-never-tried.md"
recorded_by: copilot
---

## Context

The compliance model links the evidence that exists; nineteen parts need a human act no code can show. The copilot asked each as a yes or no question in chat. The questions are the copilot's formulation; the founder answered them as a whole, with two exceptions and one rule.

Undo: a later decision changes an answer, or removes the scope rule; the attestations are records of `shared/compliance/records.cue`, the rule is the `client-sites` part of the evidence and the scope of each count.

## Decision

1. Yes, each recorded as an attestation of the founder dated 2026-12-10, valid for a year (the access review and the security training for three months):
   1. No office, server or NAS: everything runs at GitHub, Cloudflare, Google Cloud and Hostinger, and at home there is only the work computer.
   2. The work computer, and the phone where it is used for work, has an encrypted disk, locks by itself and updates by itself.
   3. A work device is wiped completely before it is retired.
   4. Google Workspace, GitHub, Cloudflare and Hostinger are always entered with a second factor.
   5. Within the last three months access was reviewed and what was not needed removed.
   6. The data processing agreements of Google, Cloudflare, GitHub and Hostinger are accepted.
   7. With every client that has a site a contract states who is the controller and who the processor.
   8. A current record of processing is kept, for the organization and for every client.
   9. No data protection officer is needed, written for this year.
   10. The security policies and the list of risks in the monorepo are approved for a year.
   11. Security training was done within the last three months.
   12. A written plan lets the project go on within a week without the founder.
   13. The vision and the principles were reread in 2026.
   14. The invoices are compared with the declared services every month.
   15. Every paid service has a monthly cap set at its provider.
   16. The files of the client sites travel only over SFTP or SSH.
   17. Only plugins from the official WordPress directory or from assessed vendors are installed on the client sites.
2. Two-step sign-in on the WordPress administrators of the client sites: not now («non risolviamo ora»). It stays unmet in the client sites' statement of applicability.
3. The backups of the client sites are on; a restore was never tried («non ho provato ripristino siti clienti»). It stays unmet there, and a work item asks for a restore drill.
4. Scope: the client sites are worlds apart and never count against the organization («sono mondi a sè onestamente non devono intaccare nostra fedina»). The organization's count sees no client-site component and leaves out every part of the evidence marked `client-sites`; the client sites' statement of applicability sees only those. A control that applies to both marks its client-site part; `compliance:check` fails on one that does not (`theOrganizationNeverCountsAClientSitePart`).
5. The organization has one person this year («per ora sono monopersona»): the fact `has-staff` is false, to be reviewed by 2027-12-10.

## Consequences

- An item that only the client sites have stops applying in the organization's count and applies in the client sites' one; the gate does not take that move for a weakening.
- Most client-site parts are still pending: each says the client project's own statement of applicability holds it.
