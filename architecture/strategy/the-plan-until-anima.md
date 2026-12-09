# The plan until anima

The plan as it stands on 2026-12-09, written so it is not forgotten. The decisions it rests on are in `architecture/decisions/`; this file only orders them. It is the order of work, not a record: a change of the plan is a new decision.

## 0. Now, before everything else

Decided on 2026-12-09: stop and migrate everything to one shape, in macro pull requests, with no gradual migration.

The rule:

- YAML and HCL only wire, and never hold logic.
- Every CI workflow calls one command, the same one locally and in CI.
- Logic lives in typed code.
- Every fact has one typed source, and the rest is generated.
- Where generation cannot reach, a contract test checks the boundary.

Languages: CUE for configuration and wiring, strict TypeScript as the only language of logic. Python and shell go.

Order:

1. A foundation pull request: the toolchain, the typed core, the skills, the decision, `MIGRATION.md`, and a proof on the client-site workflows.
2. Then three parallel lanes:
   - `shared/`;
   - `infrastructure/`, `architecture/` and `releases/`;
   - CI, `services/`, `www/` and the private monorepo.
3. At the checkpoint after the lanes, the founder re-evaluates the whole plan.

The seven areas of possible mismatch to close:

1. CI flows.
2. Shell tasks that parse text.
3. Resource names repeated by hand, and untyped sops inputs.
4. Copybara, task and GitHub variables wired by environment names.
5. Links from requirement to test by function name, and record ids held as strings.
6. The D1 schema against SQL strings, and untyped reads of YAML and TOML.
7. Facts duplicated across the two monorepos.

## 1. The six phases already decided

Source: [the reorganisation runs in six phases in large batches](../decisions/2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches.md). Each phase starts only when the previous one is closed.

1. Close what is open.
2. The paved road for working with many agents.
3. The target shape, design only, approved by the founder.
4. The refactoring.
5. The controls, paved roads first, then almost complete, then partial, then missing.
6. The start of anima.

Rules that always hold:

- Large batches when verification is the bottleneck: one pull request carries a whole control.
- At most 3 controls in implementation at a time.
- A control is done when its requirement is written, its test was seen to fail and then pass, its implementation is merged, and the weekly readiness report shows the linked items met.
- On this machine: up to 40 agents that only read and write text, 3 implementing agents in lanes, at most 2 local Bazel builds through a slot queue, and full checks in CI with the remote cache.
- Sonnet executes, Opus reviews.
- Anima starts only after the founder's explicit approval. The weekly report at zero debt is evidence, not the trigger.

Other records of 2026-12-09 that frame the plan:

- [Anima stays frozen and what is learned becomes unsatisfied requirements](../decisions/2026-12-09-anima-stays-frozen-and-what-is-learned-becomes-unsatisfied-requirements.md)
- [Browser telemetry stays on by default behind a flag](../decisions/2026-12-09-browser-telemetry-stays-on-by-default-behind-a-flag.md)
- [Databases and appliances run on Hetzner Cloud in the EU](../decisions/2026-12-09-databases-and-appliances-run-on-hetzner-cloud-in-the-eu.md)
- [Every automatic block has a break-glass for the owners](../decisions/2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners.md)
- [Every readiness checklist is triaged with the founder and met before anima](../decisions/2026-12-09-every-readiness-checklist-is-triaged-with-the-founder-and-met-before-anima.md)
- [Frameworks map to one set of controls and anima starts at zero debt](../decisions/2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt.md)
- [Keep our own pipeline and a break-glass from existing tools](../decisions/2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools.md)
- [Read the documentation before writing glue](../decisions/2026-12-09-read-the-documentation-before-writing-glue.md)
- [Stabilise everything around the products before new features](../decisions/2026-12-09-stabilise-everything-around-the-products-before-new-features.md)
- [The copilot applies the units kept out of the pipeline](../decisions/2026-12-09-the-copilot-applies-the-units-kept-out-of-the-pipeline.md)
- [The database stays disposable with pgbackrest and no CNPG](../decisions/2026-12-09-the-database-stays-disposable-with-pgbackrest-and-no-cnpg.md)
- [The readiness triage is approved as recommended and the structure comes first](../decisions/2026-12-09-the-readiness-triage-is-approved-as-recommended-and-the-structure-comes-first.md)

## 2. Phase 1: where it stands

- Open pull requests are draining through the merge queues.
- Client sites:
  - the mirror has been live since 2026-12-05;
  - the deploy from the monorepo is being switched on, the first client site first;
  - fix pull request #22 in the private monorepo;
  - then the second client site;
  - then the old Hostinger key is removed.
- The forks are aligned on `main`.
- The personal site is renamed to its codename (#137).
- The `third_party` snapshots wait for the Copybara refresh task.

## 3. Phase 3 additions decided today

- The ISO 27001 management system (clauses 4 to 10) and the statement of applicability go inside the single mechanism (work record, #140).
- The structure audit now also includes the inventory of boundaries.

## 4. Open items for the founder

- The hand steps of #109.
- The Atlas token into CI.
- The NIS2 DNS point.
- The end of support for the two client sites stays open: they remain live, fed by Copybara.
