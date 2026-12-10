---
number: 22
title: "The tenant is the unit of infrastructure, one cell is one state, built from one template"
status: proposed
date: 2026-12-04
decision-makers:
  - founder
---

# The tenant is the unit of infrastructure: one cell is one state, built from one template

## Context and Problem Statement

The layers of the platform (`dns`, `edge`, `email`, `sites`, `status`, the cloud projects of the tenants) each hold every tenant's resources in one state, and five of them read the encrypted input file of another. A change to one tenant is five plans in five units; one bad edit of a shared file stops every tenant; a unit that reads another's file is not seen by the filter that selects the units a branch changes. The founder asked whether the transactional unit is the tenant, and decided it is (decision of 2026-12-04, «si ok» and «migriamo tutto insieme onestamente tutto in una pr. si ok tutto resto»).

## Decision Drivers

- A change to one tenant is one plan, one apply and one review, and a failure stops that tenant alone.
- No unit reads another unit's file or state; the pipeline of a client needs no permission on the platform.
- The code of the layers is kept: what changes is the state, not the resources.
- Adopt before building: moves of objects between states are `import` and `removed` blocks, applied by the pipeline (rule 22 of `using-opentofu-terragrunt`).
- Fail closed: what the contract does not say yet refuses the plan.

## Considered Options

- Layers wired with dependency outputs
- One unit for everything
- One cell per tenant, from one template module, with a contract module of constants (chosen)

## Decision Outcome

Chosen: one cell per tenant.

- **A cell** is a directory `cells/<codename>/` (a client's: `cells/clients/<codename>/`) with the one `terragrunt.hcl` of `cells/template.hcl`, byte for byte, and its own `inputs.enc.yaml`. It names `modules/cell`, whose files are the code of the layers (zone, redirects, mail, site, status page, project); a part a tenant lacks is an empty input.
- **The platform contract** is `modules/platform-contract`: the names of the Workers, Environments and configuration set as constants, and the values only the platform knows (account, registry namespace, sending account, folder) in `contract.json`. An empty value refuses the plan. The platform units that create a part read each value back from the real platform (`data` source with a `postcondition`) and fail their plan on a difference.
- **The platform units** keep their paths: `sites` (the deploy token of the Worker and the registry), `status` (database, queue, deploy token), `email` (the configuration set, the bounce topic, the budget), `build-cache`, plus the units that were never layers. Copying the whole tree into the cache is how they reach the contract module (`source = <root>//<unit>`).
- **The old units** `dns`, `edge` and `tenants/*` keep only a lock file, their providers and `removed` blocks with `destroy = false`; the per-tenant parts of `sites`, `status` and `email` are forgotten the same way. The per-site publish token is forgotten with `destroy = true`: the cell makes a new one, so the pipeline's plan shows a delete and the founder approves it (`approving-a-destroy`). A `removed` block without a `lifecycle` forgets in OpenTofu 1.13.11 (`tools/tests/tree/cells-trial.test.ts`), so every block says what it does.
- **The pipeline**: a plan whose action is `forget` is never approved by the pipeline (`pipeline:classify`, reason `forget`). A change to a cell's inputs selects that cell alone; a change to the template selects every cell; a failed cell does not stop the others (all read in the trial).
- **The inputs** are written once by `mise run cells:generate-inputs` from the old encrypted files, read from a commit, with the maintainer's own sign-in for what only the old states hold.

### Consequences

- Good: a tenant is one plan; no unit reads another's file; adding a tenant is `mise run cells:generate-scaffold` and one inputs file.
- Bad: a change to the template is a wide change (every cell is planned); every cell holds the credentials of every provider during its run; until the founder has run the inputs task and approved each tenant's plan, the pipeline is red on the check that every cell has its inputs.
- Not tried: the import identifiers of the GitHub and Cloudflare resources and the condition on an object name of a key for the clients' state need a real provider; a wrong identifier fails the plan of that cell and changes nothing on a platform.

### Confirmation

The requirements `a-tenants-resources-are-in-exactly-one-cell`, `a-cell-reads-only-the-platform-contract`, `no-cell-depends-on-another-cell`, `a-cell-is-the-template-plus-its-inputs`, `the-platform-contract-matches-the-platform`, `a-change-to-one-tenant-plans-only-its-cell`, `a-migration-step-destroys-nothing` and `a-client-cell-holds-no-platform-permission` (not yet tested: the clients' identity does not exist yet).

## Pros and Cons of the Options

### Layers wired with dependency outputs

Good: no move. Bad: an apply of a layer still touches every tenant, `mock_outputs` is fragile, and a client's pipeline needs the platform's state.

### One unit for everything

Good: no wiring. Bad: the blast radius of the whole.

### One cell per tenant

Good: the blast radius of one tenant. Bad: more states (a handful) and a wide template change.

## More Information

[Runbook: move a tenant into its cell](../runbooks/cells.md). Records: the decision of 2026-12-04 «the tenant is the unit of infrastructure and the migration is one pull request».
