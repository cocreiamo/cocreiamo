---
id: "2026-12-03-tenancy-form-organization-tenants-and-tenant-zero"
date: "2026-12-03"
decided: "The tenancy form is definitive. The Organization is Cocreiamo as a company and its GitHub organization. Tenant zero is `cocreiamo`: the company's own tenant, the first one the platform serves. The tenant `freelance` is the founder's freelance activity, a brand like the others: its clients, the website of Cocreiamo included, are its subtenants. The tenant `rogita` is the real-estate brand. Each brand chooses how it isolates its subtenants (a database per customer, a column, or another way), and a brand may have more than one Anima instance. The subtenants of a brand are never public. The tenants of infrastructure/tenants/ are the subtenants of `freelance`; no client is named in git, only codenames."
words: "si ok; ok per … procedi"
supersedes: none
applied_in:
  - "strategy/business-model.md"
  - "strategy/vision.md"
  - "model/stakeholder/subtenants-live-where-the-brand-chooses.sysml"
  - "work/2026-12-03-glossary-takes-the-terms-of-decision-38-and-ai-assistant.md"
recorded_by: copilot
---

The first words are the founder's yes to the definitive form; the second are their go-ahead for the tenant zero. Before it the founder had said that the isolation of customers «cambia da brand a brand», that a brand might have N instances of Anima («un brand potrebbe avere N istanze anima»), that their freelance activity is itself a brand («sono tutti clienti del mio "brand da freelance"») and that they are sceptical about making those clients public.

This record replaces the part of [`2026-12-03-control-plane-platform-tenant-subtenant-organization`](2026-12-03-control-plane-platform-tenant-subtenant-organization.md) that says the tenants of infrastructure/tenants/ become "freelance clients" in a folder of that name: they are the subtenants of the tenant `freelance`. The rest of that record holds. The record format has no field that names a later record, so the link is here only. It also refines [`2026-12-03-the-freelance-projects-are-clients-and-the-brands-live-in-anima`](2026-12-03-the-freelance-projects-are-clients-and-the-brands-live-in-anima.md).
