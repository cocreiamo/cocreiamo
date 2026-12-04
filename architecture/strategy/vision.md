# Architecture vision of Cocreiamo

Phase A of TOGAF (Architecture Vision), written on 2026-12-03 from the founder's vision text (kept outside git, read-only) and the founder's decisions of the night of that day. It is distilled, not copied. A statement marked **[Inference]** is the writer's, not a source; the founder confirms or strikes it. Statements marked with a decision link are the founder's.

Read next: [`principles.md`](principles.md), [`business-model.md`](business-model.md). The operating model of agentic work is [`operating-model.md`](operating-model.md); the contradictions between the vision text and today's state are a work item: [`work/2026-12-03-contradictions-between-the-vision-text-and-todays-state.md`](../../work/2026-12-03-contradictions-between-the-vision-text-and-todays-state.md).

## Mission

To let a small business run all its operations on one system it owns, instead of on a patchwork of tools it rents per seat. The founder's text states the thesis (a rigid, opinionated, code-first application platform, "the WordPress of business management systems") and the problem it answers; the sentence above is a plain restatement and is not the founder's wording. Approved by the founder ([record](../decisions/2026-12-03-the-six-inferences-and-six-additions-are-approved.md)).

## Vision

Cocreiamo is a portfolio of vertical businesses on one horizontal technology platform, and at steady state an autonomous company: the founder's words are «cocreiamo punta a essere una house of brands (scegli nomi piu sobri) verticali su una piattaforma tecnologica orizzontale. una azienda autonoma, a regime» ([record](../decisions/2026-12-03-cocreiamo-is-a-portfolio-of-vertical-businesses-on-one-platform.md)).

- The platform is horizontal: the same product (Anima, a database-centred application runtime) and the same capabilities serve every vertical.
- A vertical is a business line of Cocreiamo, not a separate company; it may become one later. Each is a tenant of the platform ([record](../decisions/2026-12-03-verticals-are-business-lines-each-an-organization.md)).
- Verticals are always built by Cocreiamo, possibly in collaboration with others ([record](../decisions/2026-12-03-verticals-are-built-by-cocreiamo-in-collaboration-with-others.md)).
- The first named vertical is Rogita, for real estate. Nothing more is said of it here ([record](../decisions/2026-12-03-brand-names-may-be-written-rogita-is-the-first.md)).
- The tenancy form: the Organization is Cocreiamo as a company; tenant zero is `cocreiamo`, the company's own tenant; `freelance` is the founder's freelance activity, a brand like the others whose clients are its subtenants; `rogita` is the real-estate brand. Each brand chooses how it isolates its subtenants, and the subtenants of a brand are never public ([record](../decisions/2026-12-03-tenancy-form-organization-tenants-and-tenant-zero.md)).
- The other sectors the vision text lists (manufacturing, e-commerce, services, agencies) are examples of what the platform could serve, not planned verticals ([record](../decisions/2026-12-03-the-six-inferences-and-six-additions-are-approved.md)).

## Business drivers

From the vision text, section 1: the platform exists to overcome

1. fragmentation: many disconnected tools for one business;
2. per-seat costs and the constraints that come with them;
3. lack of sovereignty over one's own data, in traditional suites;
4. closed models on one side and "vibe coding" without guardrails on the other: the platform is the low-entropy alternative to both.

A fifth driver follows from the founder's situation rather than the market: one person cannot staff a portfolio of businesses, so the platform and the company must be run largely by agents (see steady state; [record](../decisions/2026-12-03-the-fifth-driver-and-decisions-18-and-24-are-confirmed.md)).

## Goals

Derived from the vision and the decisions; none is a measured target. Approved by the founder ([record](../decisions/2026-12-03-the-six-inferences-and-six-additions-are-approved.md)).

1. One platform on which a new vertical is a configuration and some domain work, not a new system.
2. Each vertical's customer data stays under the control of that vertical's tenant, in an Anima instance it owns, and the tenant chooses how its customers are isolated in it.
3. A company whose engineering, operations, support, sales and marketing are done by agents, with the founder governing.
4. A lean start whose cost fits one person.

## Steady state

"Autonomous at steady state" means agents work in every capability of the company, in this order: engineering, operations, support, then sales and marketing. The founder governs: states what to do, decides what cannot be undone, reads the metrics, corrects the rules. Engineering comes first ([record](../decisions/2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability.md)). The scale and the five gates that make this hold for engineering are in [`operating-model.md`](operating-model.md), section "Shape at scale".

Not steady state: today. Today the founder works with a copilot session and subagents; autonomous agents in GitHub Actions are designed, not active.

## Constraints

- One founder, working alone as a freelancer: cost, legal form and effort assumptions must fit one person ([record](../decisions/2026-12-03-the-founder-works-alone-as-a-freelancer.md)). The founder does not want to pay for a second seat.
- Lean start. A single small server of about ten euro a month, with the cluster platform that the vision text describes coming later: Cozystack is the target and comes after ([record](../decisions/2026-12-03-cozystack-is-the-target-and-comes-later.md)).
- The vision text is the target platform where the verticals run; today's infrastructure is the control plane of the company itself. Where they conflict, the decision record of the contradiction says which holds; the list and the resolutions are in [`gap-analysis.md`](gap-analysis.md).
- Everything written is in English; Italian only in chat with the founder. The repository is public: no credential, no name of a person, no name of a client of the founder.

## Out of scope here

Technology choices (a database, an identity server, a runtime, a cluster platform) are not part of the vision and are not principles. They go to the technology catalog, which is a later step. The vision text lists many; this document names none as decided.
