# Architecture principles of Cocreiamo

TOGAF form (name, statement, rationale, implications), written on 2026-12-03 from section 1 and the operating dogmas of the founder's vision text (kept outside git, read-only), and from earlier decisions of the founder. Where a source is a decision it is linked. A principle marked **[Inference]** is the writer's reading of the vision text, not a rule the founder stated as a principle; the founder confirms or strikes it.

Only principles are here: a principle decides between options and does not name a product. Technology choices (the database, the identity server, the runtime, the cluster platform, the registry, the tools) are not principles; they go to the technology catalog, a later step. Three principles of other records stay where they live and are only listed: the three principles of the shape at scale ([`operating-model.md`](operating-model.md), "Shape at scale"), "a security control lives with the owner of the resource", and "what stops working if known is secret; everything else is public" (both in `cocreiamo/.github`, `principles/`; see also [`public-is-what-works-better-when-known`](../decisions/2026-12-03-public-is-what-works-better-when-known.md)).

A departure from a principle is recorded in [`dispensations.md`](dispensations.md), with its reason, its approval, its end and the work that ends it.

The detailed data and database rules of the product (the sixteen data laws, the authorisation model) are the product's own architecture, in the anima repository; they are not repeated here.

## Platform and business principles

### P1. One opinionated path

- **Statement.** A vertical is built on one rigid, opinionated path. The platform owns the catalog of capabilities; a tenant may configure or turn off a capability, never replace it or demand an exception outside the standard.
- **Rationale.** Low entropy is what separates the platform from closed suites and from vibe coding without guardrails (business drivers in [`vision.md`](vision.md)). One person cannot run many variants.
- **Implications.** Verticals do not write infrastructure manifests; a new need becomes a capability of the platform or is refused; exceptions are decisions of the founder.

### P2. Customisation is configuration, never per-installation code

- **Statement.** All installations share the same software. A customer's differences are configuration and declared extension fields, not code.
- **Rationale.** Mass customisation across verticals is possible only if the code is one (vision text, section 4, operating dogmas).
- **Implications.** No branch or fork per customer or vertical; extension fields are validated and typed; branding lives in the profile, never in code (see P9).

### P3. The platform knows tenants; a tenant isolates its own subtenants

- **Statement.** The platform knows tenants only. How a tenant isolates its subtenants (a database, a schema, a column or infrastructure per customer) is the tenant's choice, made inside its own Anima instance or instances. The subtenants of a tenant are never public.
- **Rationale.** The founder decided the tenancy form: each brand chooses how it isolates its customers, and the customers of a brand are never public ([record](../decisions/2026-12-03-tenancy-form-organization-tenants-and-tenant-zero.md)). An instance per tenant remains the unit of data sovereignty ([record](../decisions/2026-12-03-the-four-levels-anima-is-the-instance-an-app-is-a-database.md)).
- **Implications.** The platform offers no feature that needs to know a tenant's subtenants and publishes none; a tenant's choice of isolation is recorded with the tenant, not decided by the platform; the isolation a tenant chose is enforced with checks of that tenant.

### P4. Contracts between components, and only contracts

- **Statement.** Each service or bounded context talks to others only through explicit, checked contracts. An external component without a contract enters as a managed capability used as it is, behind an adapter.
- **Rationale.** Silent breaking changes and hidden coupling are what make a platform fragile; contracts can be checked by machines (vision text, section 1).
- **Implications.** A contract change is detected before it merges; no component exposes a back door that bypasses the rules of the platform; an adopted component is wrapped, never exposed raw to the domain.

### P5. Security by design, not by obscurity

- **Statement.** Security is part of the design of every component and every path. Nothing relies on being unknown.
- **Rationale.** Vision text, section 1; the same test is the founder's rule of secrecy.
- **Implications.** Least privilege everywhere; secrets never in the repository; each component has an owner of its controls; see the two principles listed above.

### P6. People and agents are one kind of actor

- **Statement.** Persons and AI agents share one identity scope, one set of permissions and commands, and one audit trail.
- **Rationale.** The company is to run largely by agents under the founder's governance; a second, weaker control path for agents would be a gap (vision text, section 3; [`operating-model.md`](operating-model.md)).
- **Implications.** An agent has its own identity, never a person's; an agent acting for a person is recorded as doing so; the effective permission is the narrower of the two.

### P7. Open technology first

- **Statement.** Prefer open-source technology with compatible licences. Every dependency has a known licence checked against the licence of what it feeds.
- **Rationale.** Data sovereignty and independence of vendors are drivers; the vision text states an entirely open-source stack, reworded by the founder: an open source core under the AGPL, also offered under Elastic-2.0, with `ee/` and commercial licences on top, and every adopted component under an allowed open licence ([record](../decisions/2026-12-03-licence-wording-and-the-admission-of-components.md)). The providers that are admitted are on [`allowed-providers.md`](allowed-providers.md). The wording "prefer" is the writer's, approved by the founder ([record](../decisions/2026-12-03-the-six-inferences-and-six-additions-are-approved.md)): the text says "100%", and the licence decision on the product's own code (open core with commercial terms, see [`business-model.md`](business-model.md)) shows that open does not mean every output is free.
- **Implications.** A closed dependency needs a recorded reason and an exit; a component is added only with its licence read; tools are replaceable adapters of a neutral source (decision `2026-11-30-every-tool-is-an-adapter-of-a-neutral-source`).

### P8. Start lean, keep the growth path designed

- **Statement.** Start with the least that works for one person; design the growth (more capacity, more availability, more capabilities) so that it needs no rewrite, and turn it on when the need is shown.
- **Rationale.** The founder works alone and the cost must fit one person ([record](../decisions/2026-12-03-the-founder-works-alone-as-a-freelancer.md)); the vision text itself defers high availability and keeps heavy capabilities off by default.
- **Implications.** Capabilities are declared and may be off; a deferred feature is a recorded work item with its condition; no assumption of a team, a rota or a second paid seat.

## Operating principles

### P9. Names are functional

- **Statement.** Code and identifiers use functional names only. Commercial and brand names live in configuration and in documents.
- **Rationale.** A name in code makes a rebrand a code change and ties the product to a vertical (vision text, operating dogmas). Brand names in documents are allowed ([record](../decisions/2026-12-03-brand-names-may-be-written-rogita-is-the-first.md)).
- **Implications.** A check rejects a brand in an identifier; profiles carry the brand.

### P10. Prefer tools proven in use over custom glue

- **Statement.** Do not write a generator, parser or glue that a mature, maintained tool already provides.
- **Rationale.** One person cannot maintain what the world already maintains (vision text, operating dogmas).
- **Implications.** Writing custom tooling needs a recorded reason; a custom piece that a maintained tool replaces is retired.

### P11. The unit of release is the whole immutable build

- **Statement.** Only a complete immutable build is released and updated; a single package or library is never changed in a running environment. A build is made once and deployed many times, identified by its content, with its provenance.
- **Rationale.** What was verified is exactly what runs; rollback is the previous build (vision text, sections 4 and 9).
- **Implications.** No in-place patching; configuration and secrets stay outside the build; a build carries the link to its commit, its checks and its promotion.

### P12. The first installation is a special case of an upgrade

- **Statement.** Installing from nothing is an upgrade from an empty state; a restore is an installation from a bundle. Both run the same code as an upgrade.
- **Rationale.** One path is exercised constantly and so is trusted; the rare paths (install, restore) do not rot (vision text, operating dogmas).
- **Implications.** No separate installer; a restore drill uses the normal installation path.

### P13. Guardrails first: a rule is born as a failing check

- **Statement.** A new rule starts as a check or test that fails, then the work that makes it pass. A rule with no check is a wish.
- **Rationale.** Agents work at volume and a person cannot read every change; only machines enforce a rule at every change (vision text, operating dogmas; the shape at scale).
- **Implications.** Each rule names its check; a check that cannot fail is a defect; drift between a declaration and what is generated from it fails the build.

### P14. Verify fast on the way in, fully once on promotion

- **Statement.** Fast, focused checks guard every change toward the main line; the extended suite runs once, when a build is promoted to the verified line. The main line need not be green at every commit; what is promoted always is.
- **Rationale.** Short lead time keeps flow; heavy verification once per promotion keeps cost and time bounded (vision text, section 5; [record](../decisions/2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability.md)).
- **Implications.** The fast set stays fast (minutes, not hours); promotion to staging or production may choose any already verified build without rerunning the heavy suite.

### P15. Agents work in every capability, the founder governs

- **Statement.** At steady state agents do the work of every capability of the company (engineering, operations, support, then sales and marketing). The founder states what to do, decides what cannot be undone, reads the metrics and corrects the rules; engineering is first.
- **Rationale.** One person and a portfolio of businesses; the only way to scale is that machines do the work and a person supervises the system ([record](../decisions/2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability.md)).
- **Implications.** Autonomy is given by risk class and promoted on measured results; one-way doors always pass the founder; every capability gets its checks before it gets an agent.

### P16. Rebuild from declarations rather than repair by hand

- **Statement.** An environment is recreated from what is declared in git rather than restored from an old snapshot or repaired by hand.
- **Rationale.** The vision text states it for the cluster (rebuilding from the declarations is preferred to restoring old snapshots); it is generalised here because it agrees with P11 and P12 and with the founder's rule that records and state live in git. Approved by the founder ([record](../decisions/2026-12-03-the-six-inferences-and-six-additions-are-approved.md)).
- **Implications.** Only data that cannot be derived is backed up and restored; everything else is declared; a manual change that is not in git is a defect.
