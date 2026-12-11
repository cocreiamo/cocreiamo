---
name: keeping-compliance
description: "Use when adding or changing a control, its evidence or an attestation, a catalog of a framework, a component, a detector, a fact the founder answers, an exception or a weakening: how applicability and status are computed from facts, and the typed kind of every evidence."
metadata:
  family: organization
  paths: "compliance/**, readiness/compliance.json, readiness/oscal/**, readiness/statement-of-applicability.md, tools/src/lib/compliance*.ts, tools/src/bin/compliance.ts"
---

# Keeping compliance

No status and no applicability is written by hand. Each item of a catalog points to one control of the organization's single set; a control carries a typed condition over the facts and a typed evidence; `mise run compliance:check` computes, for every item, whether it applies and whether it is met. The model is the CUE package `compliance/`; the engine is `tools/src/lib/compliance.ts`. Source: decision `2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt` (catalogs, one control set, components, OSCAL).

## Use this when

- Adding a framework or a new version of one, or an item of a catalog.
- Adding or changing a control, its condition or its evidence.
- Recording an attestation, a provider's certificate, a private record, an exception, a weakening or the founder's answer to a fact.
- `compliance:check` fails, or the weekly report says an item now applies or a record is about to lapse.

## Rules

1. **The shape.** A catalog (`catalog_<framework>.cue`) keeps its framework's ids, titles in our words, levels, `version` and the day `read`; each item names one `control` and may `narrow` its condition. A control (`controls_<domain>.cue`, by the Secure Controls Framework domain of its first id, `own` for none) has `title`, `scf` (ids cited as published: the SCF is Creative Commons Attribution-NoDerivatives 4.0, so no SCF text or mapping table is copied), `applies`, `evidence` and `params`. A field the schema does not declare, such as `status`, is an error of `cue export`; the contract test (`complianceItemsAreComputedFromFacts`) says the same at the boundary.
2. **Applicability is a condition over facts, three-valued.** Leaves: `component` (an instance of a component exists), `detected` (a detector finds a file), `fact` (a fact the founder answered); joined by `all`, `any`, `not`. A fact still asked, or past its `review_by`, is unknown, and an item whose condition is unknown is **assumed applicable**: the conservative side, shown apart in the report. Never write a condition that is constantly false to make an item not apply; the condition must read the fact that makes it not apply.
3. **Components bring their controls (edge K).** A component (`components.cue`) has a `scope` (organization, public monorepo, private monorepo, client sites, products) and how it is observed: a repository of `facts/`, a set of the facts (sites, clients, secrets of an Environment, in-house commands) or tracked files by glob. A control attaches to a component by naming it in its condition, so a new Worker, secret, client or image makes its controls apply from the next run. The OSCAL component definition is generated from these links.
4. **Status: met only when the evidence holds.** The kinds, each in its own shape:
   - `test` (edges H and G): a requirement of the models with a test **and** its failing `_detects_violation` companion; a test that cannot fail is not evidence. Main holds only what CI passed, so existing on main is passing.
   - `attestation` (edge A): a human act (management review, risk acceptance, policy approval, training, a supplier contract or DPA, a tabletop exercise, a background check) recorded in `attestations` with the role, the act, the day, the founder's own words quoted from the chat and `valid_until`. Met only while fresh. **An agent never writes an attestation without the founder's quoted words.**
   - `provider` (edge B): a control the provider carries (physical security, hardware, the platform's own controls): its SOC 2 or ISO/IEC 27001 certificate address, the split of `theirs` and `ours`, and `review_by`. Stale is unmet.
   - `by-hand` (edge C): state no API reads (a hosting panel, a console): the entry of `infrastructure/configured-by-hand.yaml` plus a fresh attestation of a person's verification. Where an API exists, write a drift check and use `test`.
   - `periodic` (edge D): a restore drill, a pentest, an access review, a key rotation: the last successful run of a workflow, no older than `cadence_days`.
   - `expiry` (edge O): a certificate read from its host at each weekly run, met above `min_days`.
   - `private` (edge L): evidence that cannot be public, kept in the private monorepo or as an encrypted CI artefact of a pipeline-only identity, signed, referenced here by its sha256 and the day it ends. Client-site evidence lives there and is named here by codename or digest only.
   - `scorecard`: a Scorecard check at 10 or not applicable.
   - `parts` (edge G): an item only partly automatable, split into two or more parts; met only when every part is.
   - `pending`: no evidence yet; always unmet, with the kind `planned`, the target `requirement` and the `todo`. Unmet is the truthful state, not a failure.
5. **Facts no code can derive (edge E)** are in `facts` of `components.cue`: a question, `state: "asked"` until the founder answers; then `value`, the `decision` record that holds the founder's words, and `review_by`. Only the founder's decision answers one.
6. **Negative facts (edge F)** name their detectors in `contradicted_by`: a fact answered false while a detector finds what it denies (a payment SDK, a personal-data column) fails the check. Prefer a detector over a fact wherever the code can show it; the eight items once declared not applicable by hand now read detectors.
7. **Exceptions (edge I)** are records with the item, the owner role, the reason, a compensating control, the founder's quoted words, the decision that holds them and `expires`. An excepted item is counted apart, never as met, and only while it is otherwise unmet and before it expires. An exception of one part (`part_exceptions`, named by a part `{kind: "excepted", part_exception: <slug>}`) records the control it belongs to instead of an item; the item is excepted only while every other part is met, so one open part keeps it unmet.
8. **Parameters (edge J).** A control that several frameworks parameterise lists `by_framework` and `strictest` (`min` or `max`); CUE computes `value`, which the component definition writes as OSCAL `set-parameters`.
9. **The gate of a pull request (edge M and point 3).** `compliance:check` compares the item structure with the committed snapshot (`readiness/compliance.json`, written by `mise run compliance:generate`) and with the base: an item that starts to apply (a new fact, a new component, a new item of a new catalog version, edge N) and is not met or excepted fails the change, naming the item and what to do; an item that stops applying, loses a real evidence or leaves its catalog fails unless a record of `weakenings` names it and a decision of the founder that names it too. The paths are owned by the founder in `CODEOWNERS`.
10. **The client sites are worlds apart.** Their controls belong to each client project's own statement of applicability and never count against the organization: a control that applies to both marks its client-site part `client-sites`, which the organization's count leaves out (decision `2026-12-10-client-sites-never-count-against-the-organization`).
11. **The weekly run** (`mise run compliance:report`, from the readiness workflow) reads the platform (the last successful runs, the certificates, the Scorecard), writes the OSCAL assessment results and the statement of applicability (edge P: generated, never written by hand), and the readiness record names what lapses within 30 days (attestations, provider reviews, private records, exceptions, fact reviews).

## Questions to answer before proposing

- Which component does the item belong to: the organization, the platform (the monorepos, the CI, the pipeline, the hosting) or a project (a product, a client site)? An item that belongs to several has evidence for each, and a client site's part is marked `client-sites` (the levels: `architecture/compliance/how-compliance-is-organized.md`, the list: `architecture/compliance/components.md`).
- Which fact makes this item apply, and can a detector or a component show it instead of a question to the founder?
- Which kind of evidence proves it, and can it fail?
- Does the change make an item stop applying or lose evidence, and is there a decision of the founder that names it?
- Is anything here a client's name or a secret? It belongs in the private monorepo, referenced by digest.

## Where the result goes

The model to `compliance/`; the engine and its tests to `tools/`; the requirements to `requirements/` (`complianceItemsAreComputedFromFacts`, `complianceEvidenceCountsOnlyWhileItHolds`, `aNegativeFactIsCheckedByItsDetectors`, `anItemThatStartsToApplyHoldsTheChange`, `weakeningAComplianceItemNeedsAFounderDecision`, `anExceptionIsCountedApartAndNeverMet`, `theAuditorOutputIsGeneratedFromTheAssessment`, `theOrganizationNeverCountsAClientSitePart`); the founder's answers and approvals to decision records of `architecture/decisions/`.

## Sources

- https://pages.nist.gov/OSCAL-Reference/models/v1.2.3/: the catalog, profile (`set-parameters`), component definition (`implemented-requirements`) and assessment results (`satisfied`, `not-satisfied`) models. Read 2026-12-10, OSCAL version 1.2.3.
- https://github.com/usnistgov/OSCAL/releases: the JSON schemas of the models, draft-07. Read 2026-12-10, OSCAL version 1.2.3.
- https://github.com/oscal-compass/compliance-trestle: authoring and validation of OSCAL in Python; not adopted, new logic is TypeScript. Read 2026-12-10, trestle version 5.2.2.
- https://securecontrolsframework.com/terms-conditions/: Creative Commons Attribution-NoDerivatives 4.0; ids cited as published, with attribution; no derivative mapping redistributed. Read 2026-12-10, SCF version 2026.4.
