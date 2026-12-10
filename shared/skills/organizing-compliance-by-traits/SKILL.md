---
name: organizing-compliance-by-traits
description: "Use when starting a client project, a product or an internal tool, declaring or changing its facts and traits, adding a trait, a layer or a tracked regulation, or handing a client its statement of applicability."
metadata:
  family: organization
  paths: "shared/obligations/**, shared/tools/src/lib/obligations.ts, shared/tools/src/bin/obligations.ts"
---

# Organizing compliance by traits

Different things we deliver carry different compliance, and as a software house finding what applies is our job. What applies is computed from what a thing is and does, never picked by hand. The model is `shared/obligations/` (CUE); the logic is `shared/tools/src/lib/obligations.ts`; the controls and their evidence are the engine's (the readiness checklists and the control set of decision `2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt`).

## Use this when

- A new client project, product or internal tool starts: it declares its facts and traits before work starts.
- A thing starts or stops doing something that a trait names (taking payments, storing uploads, using AI).
- Adding a trait, changing what a layer or trait selects, or adding a regulation to the watch.
- A client asks what we are responsible for: hand them the statement of applicability.

## Rules

1. **Obligations attach to traits, never to a kind of delivery.** A trait is a capability or a fact: serves the public in the EU, collects personal data, has user accounts, takes payments, sells to consumers, stores uploads, uses cookies or analytics, runs third-party plugins, is distributed as software, holds the data of business customers, uses AI, handles health data, the client's sector, country and size. Each trait is an OSCAL profile: the catalog items it selects, with their parameters (`traits.cue`).
2. **Two layers apply to everything, once**: the organization (ISO 27001 management system, GDPR as processor, NIS2 as voluntary reference and as a supplier, CRA as manufacturer, invoicing) and the platform (SLSA, Scorecard, Best Practices badge, OSPS Baseline). A thing inherits them; its statement lists them apart.
3. **A thing declares facts and traits; facts bring traits.** `countries`, `data_categories`, `payments`, `size_class` and `sector` derive traits (personal data, payments, health data, sector overlays, Italy, the European Accessibility Act for a consumer service whose provider is not a microenterprise). A derived trait cannot be removed: change the fact.
4. **A preset is only a starting set of traits** (`static-site`, `wordpress-site`, `e-commerce`, `saas`, `internal-tool`). A thing adds to it with `traits` and takes away with `removes`; a preset never forces or hides an obligation. Two static sites can differ.
5. **The union of the traits applies, the strictest parameter winning.** Each parameter says which way is stricter (`lower` or `higher`); the same item brought by two traits keeps one value, and an owner that differs becomes `shared`.
6. **Removing a trait that brought obligations needs a decision of the founder**: a `removes` entry naming the decision record, quoted in the founder's words. A trait dropped without one fails the check against the base revision (`aDroppedTraitNeedsADecisionOfTheFounder`).
7. **Every selected item maps to a catalog item**: a catalog of the compliance engine (`shared/compliance`) or the `legal` catalog of `catalog.cue` for the law no checklist holds yet. An item that maps to nothing fails.
8. **A trait with nothing mapped yet carries `review_by`** and fails after that day; one with no date fails at once.
9. **Client projects declare their facts in the private monorepo, by codename only**, against `#Thing`; the public repository holds only the model. The private monorepo exports its things to JSON and runs `obligations check --things <file> --decisions <dir>`.
10. **The responsibility split is declared per thing**: controller and processor of personal data, what the client owns, what we own, what the providers own; each item carries a default owner, `owners` overrides it, and on a thing of ours the client's share is ours. `mise run obligations:generate-statement -- --thing <id> --out <file>` writes the statement of applicability, which is also a deliverable for the client.
11. **The regulatory watch is part of the model** (`watch.cue`): per regulation its official sources, the layers and traits it feeds, its key dates and the next review. A review or a key date within 30 days, or a source whose text changed, opens a work record (the weekly workflow `regulatory-watch`). Every date and obligation is verified at the source with the day read, or marked `on: "no"` with the reason; nothing unverified is stated as fact. A regulation past its review fails the check.
12. **Before work starts, the founder reads the obligations of a new thing in plain words**: `mise run obligations:check` prints them for each thing new since the base, from the `plain` sentence of each trait.

## Questions to answer before proposing

- Which traits does this thing have today, and which fact would bring a trait it does not declare?
- Is the obligation attached to a trait, or did it slip into a preset or a kind of delivery?
- Which catalog item answers it, and which parameter is stricter?
- Was the date or the duty read at the source, on which day?

## Where the result goes

The model to `shared/obligations/`; a client's facts to the private monorepo; the controls and evidence to the engine; a decision that removes a trait to `architecture/decisions/`.
