# How compliance is organized

This page is for a reader from outside the organization, an auditor too. It says what a checklist is, what it applies to, what counts as evidence and which report each part of the organization gets. Nothing on it is a status: every applicability and every status is computed from the facts by `mise run compliance:check`, and the lists of things are generated. The rules for whoever changes the model are in [the compliance skill](../../shared/skills/keeping-compliance/SKILL.md); the exact shape of every record is the [schema](../../shared/compliance/schema.cue).

## A checklist is a catalogue, owned by no one

A checklist is the catalogue of one standard's items (ISO/IEC 27001 Annex A, the OpenSSF OSPS Baseline, OWASP ASVS, the GDPR and the others in [`shared/compliance/`](../../shared/compliance/), one `catalog_<framework>.cue` each). It keeps the standard's own ids and levels, titles in our words, the version and the day it was read. A catalogue belongs to no component and to no team: it only says what the standard asks.

Each item points to one control of the organization's single set of controls (`controls_<domain>.cue`). Many items of many standards can point to the same control, so one piece of work answers all of them. A control says when it applies (a condition over the facts) and what proves it (its evidence).

## Items apply to components

A component is a kind of thing the organization has. There are three levels:

1. **The organization**, one: its duties as a company, its policies, its people and its devices.
2. **The platform**: the two monorepos, the CI, the pipeline and the hosting (the Workers, the sites, the workflows, the images, the secrets).
3. **Each project**: every product the organization places on the market, and every site delivered to a client. A client site lives in the private monorepo and is named in public only by a codename.

A control attaches to the components its condition names, so a new Worker, a new client site or a new product brings its controls with it from the next run. The same item can apply to several components, and then each has its own evidence: a control that holds for the organization and for the client sites splits its evidence into parts, and the client sites' part is marked apart.

The list of components, the level of each, how its instances are found and how many controls name it, is generated from the model where it is read: `mise run compliance:generate` writes it to `architecture/compliance/components.md`, which is never committed.

## One report per component

Each component gets its own report: the items that apply to it, with their status. The report of a client project is its statement of applicability. It is handed to the client and is never counted in the organization's record: an item that is unmet for the client sites does not lower the organization's count, and the reverse (decision [`2026-12-10-client-sites-never-count-against-the-organization`](../decisions/2026-12-10-client-sites-never-count-against-the-organization.md)).

Today the weekly run (`mise run compliance:report`) writes two statements of applicability: `shared/readiness/statement-of-applicability.md` for the organization, the platform and the products together, and `shared/readiness/client-sites/statement-of-applicability.md` for the client sites' part. A report for each component on its own, and the statement of each client project by codename in the private monorepo, are not generated yet: until they are, the client sites' statement covers every client project together. The same run writes the OSCAL assessment results, and `mise run compliance:generate` writes the OSCAL component definition, in `shared/readiness/oscal/`; none of them is written by hand.

## What counts as evidence

An item is met only while its evidence holds. The kinds, each with its own shape in the [schema](../../shared/compliance/schema.cue):

- **test**: a requirement of the model with an automated test and a companion test that must fail on a violation; a test that cannot fail is not evidence.
- **attestation**: a human act (an approval, a training, a contract, a review) recorded with the role, the day, the founder's own words and an end date; met only until that date.
- **provider**: a control the provider carries (buildings, hardware, its own platform), with its certificate and the split between what is theirs and what is ours; reviewed every year.
- **by-hand**: a setting no API can read, listed in `infrastructure/configured-by-hand.yaml`, with a dated verification by a person.
- **periodic**: a drill, a review or a rotation: the last successful run of a workflow, within its cadence.
- **expiry**: a certificate read from its host at each weekly run.
- **private**: evidence that cannot be public, kept in the private monorepo and referenced here by its digest.
- **scorecard**: a check of the OpenSSF Scorecard at its top score.
- **parts**: an item split in two or more parts, met only when every part is.
- **pending**: no evidence yet, with what is planned. It is always unmet: unmet is the truthful state.

How many controls use each kind is generated, at the end of the same page (`mise run compliance:generate`).

## The edge cases

- **A fact not yet answered.** Some applicability depends on a fact only the founder can answer (does the organization take payments?). While it is unanswered, or past its review date, the item is assumed to apply, and the report shows it apart.
- **A fact that the code contradicts.** A fact answered "no" names the detectors that would find the opposite in the code (a payment library, a column of personal data); a hit fails the check.
- **An exception.** An item the organization chooses not to meet for now is recorded with its reason, a compensating control, the founder's words and an end date. It is counted apart, never as met.
- **An item that starts to apply.** A new component, fact or catalogue version that makes an item apply blocks the change until the item is met or excepted.
- **A weakening.** An item that stops applying or loses its evidence blocks the change unless a decision of the founder names it.
- **A parameter several standards set** (a review period, a key length): the strictest value applies.
