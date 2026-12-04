---
id: "2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request"
date: "2026-12-04"
decided: "The tenant is the unit of state, plan and apply of the infrastructure: one cell is one Terragrunt unit with one state, built from one template module, and the layers (zone, redirects, mail, site, status page, project) are code inside it. The platform keeps a few units of its own and gives the cells one contract, a module of constants. The migration of every tenant, with the platform units cut down and the pipeline, tests and requirements changed, is built in one pull request; the imports and the forgetting of each tenant are applied by the pipeline with the founder's approval of each plan."
words: "si ok ... migriamo tutto insieme onestamente tutto in una pr. si ok tutto resto"
supersedes: "2026-12-04-layered-units-stay-unwired-and-a-tenant-as-the-unit-study-is-prepared"
alternatives:
  - "Keep the layers as units and wire them with dependency outputs: not chosen, a layer apply still touches every tenant and the clients' pipeline would need to read the platform's state."
  - "One tenant after another in separate pull requests: not chosen by the founder, who asked for everything in one pull request."
  - "Zones kept in a platform unit: second choice of the study, not chosen: it brings back the shared read the study removes."
authorises: []
scope: ""
class: ""
applied_in:
  - "infrastructure/docs/adr/0022-the-tenant-is-the-unit-of-infrastructure.md"
recorded_by: copilot
---

The founder answered «si ok» to the study of the tenant as the unit and then asked to migrate everything together in one pull request: «migriamo tutto insieme onestamente tutto in una pr. si ok tutto resto». The words field joins the two answers with an ellipsis.

Defaults taken by the session while the founder may still override them, each easy to change in the code: the platform units keep their folder names (`sites`, `status`, `email`, `build-cache`), so no state moves and the two deploy tokens keep their values; the billing account of a tenant's project stays in the encrypted inputs of its cell and not in the public contract (the number of the folder is in it, as ADR-0008 allows); the clients' cells are under `cells/clients/<codename>/`; the check that every cell has its inputs stays strict, so the pipeline stays red until the inputs are written.

undo: a later decision returns to layered units; nothing here is applied by this record.
