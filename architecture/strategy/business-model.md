# Business model of Cocreiamo

Phase B of TOGAF (Business Architecture), written on 2026-12-03 from the founder's vision text and decisions. A statement marked **[Inference]** is the writer's, not a source, and waits for the founder. No commercial detail belongs here: the repository is public.

## The four levels

| Level     | In business terms                                                                                                                                                  | One of          | Owns                               |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------- | ---------------------------------- |
| Platform  | Cocreiamo's common offer: infrastructure, security, observability, the catalog of capabilities                                                                     | one             | nothing of a vertical              |
| Tenant    | A brand: a vertical business line of Cocreiamo, for example `rogita` (real estate); `cocreiamo` is tenant zero and `freelance` is the founder's freelance activity | one per brand   | a budget; its Anima instances      |
| App       | One product of the vertical: what the user uses, an application for one audience that composes several contexts of the tenant's Anima instance                     | many per tenant | its data and domain rules          |
| Subtenant | A customer of a brand; never public                                                                                                                                | many per App    | what the brand chooses (see below) |

- The tenancy form: the Organization is Cocreiamo as a company; tenant zero is `cocreiamo`, the company's own tenant; the tenant `freelance` is the founder's freelance activity, whose clients (the website of Cocreiamo included) are its subtenants; the tenant `rogita` is the real-estate brand ([record](../decisions/2026-12-03-tenancy-form-organization-tenants-and-tenant-zero.md)). The GCP projects of `infrastructure/tenants/` are those subtenants, not platform tenants; no client is named in git.
- The terms are those of [decision 38](../decisions/2026-12-03-control-plane-platform-tenant-subtenant-organization.md): a tenant is a brand, a subtenant is a customer of a brand, the control plane is today's infrastructure, and Organization means only Cocreiamo as a company and its GitHub organization.
- A tenant has zero to N Anima instances, and an instance has exactly one PostgreSQL server with N databases, each holding N contexts (schemas). An App is what the user uses and calls the contexts through the gateway of the instance; it is not a database ([record](../decisions/2026-12-04-anima-vocabulary-and-openness.md), which supersedes [the earlier one](../decisions/2026-12-03-the-four-levels-anima-is-the-instance-an-app-is-a-database.md)).
- Each brand chooses how it isolates its subtenants: a database per customer, a column, or another way. A brand may have more than one Anima instance. The subtenants of a brand are never public ([record](../decisions/2026-12-03-tenancy-form-organization-tenants-and-tenant-zero.md)). The vision text's own reading, that a subtenant is only a logical record separated by rules in the data and the identity, is one choice a brand may make.
- Whether a vertical offers one shared App to all its customers or one App per customer depends on its business model (vision text). The platform allows both.
- The platform's capabilities are managed centrally. A tenant may turn them on or off and configure them; it may not replace them or ask for exceptions outside the standard (vision text, section 1).

## Who pays whom

The vision text does not state it; the following is the writer's reading, approved by the founder ([record](../decisions/2026-12-03-the-six-inferences-and-six-additions-are-approved.md)):

- The subtenant (the end customer) pays the vertical business for the service it uses. The vertical is Cocreiamo's own business line, so that revenue is Cocreiamo's.
- Each tenant carries a budget; the platform's costs are shown back to it per tenant and per subtenant (the vision text plans cost reporting and, later, metering and billing; billing is not part of day one).
- No partner or agency owns a tenant, so no revenue passes to one by ownership. How a collaborator is paid is not decided ([record](../decisions/2026-12-03-verticals-are-built-by-cocreiamo-in-collaboration-with-others.md)).
- A vertical that becomes a company later would start paying Cocreiamo for the platform. Nothing is decided about that.

## Verticals

- Built by Cocreiamo, possibly in collaboration with others; never owned by a partner.
- A vertical may become a company later; until then it is a business line.
- Brand names are public and may be written; the names of clients and of persons may not ([record](../decisions/2026-12-03-brand-names-may-be-written-rogita-is-the-first.md)).

## Open licence and commercial `ee/`

What was read: the decision `2026-11-30-anima-is-offered-under-agpl-or-elastic` of the anima repository and its licensing skill. Anima's own code is offered under the recipient's choice of the GNU Affero General Public License, version 3 only, or the Elastic License 2.0, and Cocreiamo offers commercial licences on top. The skill says the code stays open source because the AGPL option is always available; the Elastic option alone is source-available, not open source. Hosting under the AGPL is allowed; under the Elastic option a hosted or managed service for third parties is not. The trademark policy, not the licence, is the commercial lever. The published repositories of the platform stay under the AGPL.

The `ee/` directory of anima is outside that offer. It takes the PolyForm Free Trial License 1.0.0, REUSE identifier `LicenseRef-PolyForm-Free-Trial-1.0.0`: evaluation under 32 consecutive days; production needs a commercial licence, and the commercial contract is written case by case ([record](../decisions/2026-12-03-ee-takes-the-polyform-free-trial-licence.md)). The change of licence text in anima waits for the end of the anima freeze. No record says which features sit in `ee/`, so none is described here. The legal texts of the licences were drafted by an agent and still need a legal review (anima decision `2026-11-27-licence-and-brand-of-the-core`).
