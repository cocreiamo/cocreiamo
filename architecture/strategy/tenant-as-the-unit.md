# The tenant as the unit: a design study

Status: a study for a yes or no of the founder, written on 2026-12-04. Nothing in `infrastructure/` changes with this document. Where a link of a cause or a claim is not read in a source, it says ASSUMED and what would decide it (`shared/skills/designing/SKILL.md`, rule 15 of the first order).

The founder found the units of `infrastructure/` fragile and asked whether the transactional unit is the single tenant ([decision](../decisions/2026-12-04-layered-units-stay-unwired-and-a-tenant-as-the-unit-study-is-prepared.md)). This study answers with one recommendation, the migration it would take and what is still open.

## 1. Problem in one sentence

A change to one tenant (a domain, a site, a mailbox rule, a status page) is spread across four or five units that read each other's input files, so no single plan or apply is the change, and one bad edit of a shared file stops every tenant.

## 2. Current state

### 2.1 What each unit holds: per tenant or platform

Read on 2026-12-04 from `infrastructure/` at the commit this study branches from. "Tenant" means the resource exists because a tenant has a zone, a site or a domain; "platform" means one exists whatever the number of tenants.

| Unit             | Resource (file:line)                                                                                                                                                                                                                                                | Tenant or platform                                                     |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| `dns`            | zone `zones.tf:5`, DNSSEC `:22`, HSTS setting `:32`, records `:55`                                                                                                                                                                                                  | tenant (each keyed by codename and number); the account id is platform |
| `sites`          | bucket `sites.tf:29`, publish token `:37`, GitHub variable and secrets of the site repository `:70` to `:94`, Environment, its branch policy, its variable and secrets `:105` to `:134`, custom domain of the site `:146`, entry of the site in the registry `:223` | tenant                                                                 |
| `sites`          | permission-group lookups `:21`, deploy token of the Worker `:157`, its Environment and secrets `:184` to `:207`, the registry namespace `:218`                                                                                                                      | platform (the Worker of the sites)                                     |
| `status`         | custom domain `status.<site>` `status.tf:98`                                                                                                                                                                                                                        | tenant                                                                 |
| `status`         | database `:27`, queue `:36`, deploy token `:43`, Environment and secret `:72` to `:88`                                                                                                                                                                              | platform (the one monitor)                                             |
| `email`          | catch-all routing of a zone `receiving.tf:5`, sending domain `sending.tf:5`                                                                                                                                                                                         | tenant                                                                 |
| `email`          | identity and mail-from of the company's domain `company.tf:40`, `:51`                                                                                                                                                                                               | tenant (the company is a tenant, ADR-0011 rule 3)                      |
| `email`          | configuration set `company.tf:21`, notification topic and policy `:66`, `:70`, event destination `:89`, monthly budget `:107`                                                                                                                                       | platform (the sending account)                                         |
| `edge`           | redirect ruleset of a zone `redirects.tf:5`                                                                                                                                                                                                                         | tenant                                                                 |
| `tenants/*/*`    | cloud project `modules/tenant/project.tf:4`, audit configuration `:26`                                                                                                                                                                                              | tenant, and already a cell: one unit and one state for each subtenant  |
| `build-cache`    | bucket `cache.tf:26`, lifecycle `:34`, bucket domain `:56`, credentials domain `:67`, tokens `:78`, `:95`, Environment and secret `:127` to `:143`                                                                                                                  | platform                                                               |
| `organization`   | policies `policies.tf:35`, administrators `administration.tf:24`, contacts `:39`, folders `:47`                                                                                                                                                                     | platform                                                               |
| `source-control` | teams, repositories, rules, Environments (`teams.tf`, `repositories.tf:43`, `rules.tf`, `environments.tf`)                                                                                                                                                          | platform                                                               |
| `bootstrap`      | state bucket `state.tf:10`, key ring and key `keys.tf:29`, `:43`, pipeline identities `identity.tf:5`, organisation access `organization-access.tf:37`                                                                                                              | platform, a one-way door                                               |
| `monitoring`     | heartbeat of the drift check `heartbeat.tf:14`                                                                                                                                                                                                                      | platform                                                               |

Reading the table: the tenant part of four units (`dns`, `sites`, `status`, `email` and `edge`, five in all) is one tenant's complete presence on the edge and in the mail, and no unit holds all of it. The platform part is small, stable and already mixed into the same files (the Worker's token and the registry namespace sit in `sites.tf` between the per-site resources).

### 2.2 What each unit reads from the others

READ in the `terragrunt.hcl` of each unit. None is a Terragrunt `dependency`: each is a decryption of another unit's input file, so Terragrunt does not know of it.

| Reader        | Reads                                                   | Where                             | For                                         |
| ------------- | ------------------------------------------------------- | --------------------------------- | ------------------------------------------- |
| `sites`       | `../dns/inputs.enc.yaml` (account, zone identifiers)    | `sites/terragrunt.hcl:12`         | account id, zone of each hostname           |
| `email`       | `../dns/inputs.enc.yaml` (zones)                        | `email/terragrunt.hcl:11`         | zone of each catch-all, company domain name |
| `email`       | `../bootstrap/inputs.enc.yaml`                          | `email/terragrunt.hcl:15`         | the sending account, the contacts           |
| `edge`        | `../dns/inputs.enc.yaml` (zones)                        | `edge/terragrunt.hcl:12`          | zone of each redirect                       |
| `build-cache` | `../dns/inputs.enc.yaml`                                | `build-cache/terragrunt.hcl:12`   | account id, zone of its two hostnames       |
| `status`      | `../sites/inputs.enc.yaml` and `../dns/inputs.enc.yaml` | `status/terragrunt.hcl:12`, `:13` | which sites have a page, zones, account     |
| `status`      | a `dependencies` block on `../dns`                      | `status/terragrunt.hcl:18`        | the only declared order                     |

Five units depend on the shape of one file of `dns`, one on the file of `sites` and one on that of `bootstrap`. The fragility has four mechanisms:

1. **No contract.** The reader assumes the keys of another unit's file (`zones`, `account_id`, `sites`). A rename in `dns` breaks the plan of `sites`, `email`, `edge`, `build-cache` and `status` without the plan of `dns` noticing. READ: the five reads above.
2. **No order, except one.** Only `status` declares that `dns` applies first. A new zone and a new site in one pull request work only if the units apply in the right order, and `sites`, `email` and `edge` do not say so. READ: the one `dependencies` block.
3. **A change is not one thing.** Adding a tenant is a change to the inputs of `dns`, `sites`, `email`, `edge` and `status`, in five encrypted files, planned as five units. A pull request that fails in the fourth leaves the first three applied. READ: five input files, five units; the half-applied case is ASSUMED, to be shown by a trial in which the plan of the last unit fails after the first applies.
4. **Affected detection may miss a read.** The plan of a pull request takes `--filter '[origin/main...HEAD]'` (`infrastructure/tools/src/pipeline/plan.ts`), which selects units by changed files. A change to `dns/inputs.enc.yaml` changes `dns`; whether it also selects `sites` that decrypts that file from outside its directory is ASSUMED not, to be decided by one trial. The plan after a merge covers every unit (ADR-0007, rule 5), so the gap is in the review, not in the apply.

The blast radius is wide on the other side too. One apply of `dns` touches the zones of every tenant; one failed apply of `sites` leaves every site's token in whatever state it reached; the state of a layer holds every tenant's resource, so a lock or a corruption stops all of them.

## 3. The canonical patterns, read at their sources

### 3.1 Cells and blast radius

The AWS whitepaper on cell-based architecture ([What is a cell-based architecture?](https://docs.aws.amazon.com/wellarchitected/latest/reducing-scope-of-impact-with-cell-based-architecture/what-is-a-cell-based-architecture.html)) defines the terms this study uses:

- A cell is "a complete workload, with everything needed to operate independently"; each cell "is independent, does not share state with other cells, and handles a subset of the overall workload". A failure such as "a bad software update" is then limited "to an individual cell".
- The workload "is partitioned by a partition key" that "needs to align with the grain of the service". Here the grain is the tenant, the key is the codename.
- Three components: the cell, a thin cell router, and a control plane that provisions and de-provisions cells. A change is applied "gradually, compartment by compartment".

Our mapping: the cell is the tenant's complete presence (zone, site, mail, status entry); the router is Cloudflare's own routing by hostname, which already exists (the registry of the sites Worker is the router table); the control plane is this repository and its pipeline. What the pattern asks and we do not yet have: a cell that shares no state with another, and a rollout of a change cell by cell.

### 3.2 Silo, pool and bridge

AWS defines ([Silo, pool, and bridge models](https://docs.aws.amazon.com/wellarchitected/latest/saas-lens/silo-pool-and-bridge-models.html)): silo, "tenants are provided dedicated resources"; pool, "tenants share resources"; bridge, "some of the system is implemented in a silo model and some is in a pooled model". The silo "still relies on a shared identity, onboarding, and operational experience where all tenants are managed and deployed via a shared construct". Microsoft's [Deployment Stamps](https://learn.microsoft.com/en-us/azure/architecture/guide/multitenant/approaches/overview) gives the cost side: a stamp per tenant "provides the highest level of isolation", "single-tenant stamps often work well with a few tenants", and "as your number of tenants grows, managing a fleet of single-tenant stamps becomes more difficult", so stamps are deployed "by using declarative infrastructure as code".

Ours is a bridge: the cells are silos of the tenant's own resources; the Workers, the cache, the monitor and the organization are pooled. The warning applies to us at scale: a fleet of cells must be generated, not written by hand.

### 3.3 Terragrunt: stacks and dependencies

Read in the [explicit stacks page](https://docs.terragrunt.com/features/stacks/explicit) and the [`dependency` block page](https://docs.terragrunt.com/reference/hcl/blocks/dependency):

- A `terragrunt.stack.hcl` is "a blueprint" from which Terragrunt "generates unit configurations at runtime": `unit "name" { source, path, values }`; `terragrunt stack generate` writes them into `.terragrunt-stack/`, which the page suggests ignoring in git.
- Between units of a stack, a dependency is declared in an `autoinclude` block; "stacks cannot declare dependencies".
- `dependency` reads the outputs "from that backend", needs the dependency applied ("before `vpc` is applied, it has no outputs"), and orders the run; `mock_outputs` lets a plan run before that, and "`apply` can't run with mock values" when so limited. `dependencies` orders without reading outputs.

Consequences for us, each READ in the pages unless marked: the generated units are not in git, so the `[origin/main...HEAD]` filter cannot see them (ASSUMED, one trial decides); the page does not say whether the explicit stacks are stable in the version we pin (not stated there; to check in the release notes before any use).

### 3.4 OpenTofu: moving objects between states

READ in the [refactoring page](https://opentofu.org/docs/language/modules/develop/refactoring/): `moved` blocks rename and re-address "its own objects" in a configuration; the page does not describe a move between two states. So this study does not rely on `moved` for the migration: a resource goes from one state to another by an `import` in the target and a `removed` with `destroy = false` in the source. That `removed` is not on the page read; it is in `shared/skills/using-opentofu-terragrunt/SKILL.md`, rule 16, observed. The name of the action in a plan JSON of a `removed` block is ASSUMED (it decides what `pipeline:classify` does with it, section 5).

## 4. Target design

### 4.1 One recommendation

The tenant is the unit of state, plan, apply and review: **one cell is one Terragrunt unit with one state**. The layers stay as modules (code), not as units (state). Only the platform is shared, in a few units, and no cell reads the file or the state of another unit. This is a bridge: silo for what a tenant owns, pool for what the platform serves.

Rejected: keeping the layers and wiring them with `dependency` outputs (the founder said not to today, and it keeps the blast radius of a layer: one apply still touches every tenant); one unit for everything (the blast radius of the whole); a stack per tenant of several units (more states, more order, and the generated units are outside git, section 3.3).

### 4.2 The platform units and what they give

Seven units stay, as today, with their resources (table 2.1): `bootstrap`, `organization`, `source-control`, `monitoring`, `build-cache`, and two that are cut out of today's layers:

- **`sites-worker`**: the registry namespace (`sites.tf:218`), the Worker's deploy token and its Environment (`:157` to `:207`), the permission lookups. What remains of `sites` once the per-site parts move to the cells.
- **`status-monitor`**: the database, the queue, the deploy token and its Environment (`status.tf:27` to `:88`).
- **`mail-sending`**: the configuration set, the notification topic and its policy, the event destination and the budget (`company.tf:21`, `:66` to `:107`).

(The first release of the platform may keep `sites-worker`, `status-monitor` and `mail-sending` inside one `platform-edge` unit; the split follows what changes together. Open question, section 7.)

The platform gives the cells **one contract**, a handful of values that change rarely:

| Value                                                               | Used by the cell for                          |
| ------------------------------------------------------------------- | --------------------------------------------- |
| the Cloudflare account id                                           | every Cloudflare resource                     |
| the name of the sites Worker and of the status Worker               | custom domains `sites.tf:146`, `status.tf:98` |
| the registry namespace id                                           | the entry of the site `sites.tf:223`          |
| the sending account and configuration set                           | the mail identity `company.tf:40`             |
| the folder, billing account and labels for a tenant's cloud project | `modules/tenant/project.tf:4`                 |

Five lines, each already a constant of the platform. A value of a cell that the platform needs (the zone of the company, for the hostnames of the cache) is not part of the contract: see 4.4.

### 4.3 How the contract reaches a cell: a module, not a dependency

Two ways, one recommended.

- **A. A module of constants** (recommended). `infrastructure/modules/platform-contract` holds only `output` blocks with the values above, written as code, public (ADR-0008 allows the identifier of a platform that grants nothing). Every cell and every platform unit takes it from the same module, pinned by commit. A check inside the platform units reads each value from the real platform (a data source and a `check` block) and fails their plan when a constant no longer matches reality: positive evidence, not a list of failures.
  - Good: no state is read, so there is no order to get wrong, no `mock_outputs` and no first-plan failure. A client cell in the private monorepo reads it through the Bazel module the private monorepo already declares ([decision](../decisions/2026-12-04-the-private-monorepo-depends-on-the-public-one-as-a-bazel-module.md)), with no permission on the platform's state, which the private pipeline must not have ([decision](../decisions/2026-12-04-client-tenants-live-in-the-private-monorepo-by-client.md)).
  - Bad: a value created by the platform (the registry namespace) is known only after its first apply and is then copied once into the module; a value that moves is two changes, platform first, then the new pin.
- **B. `dependency` blocks to a unit `platform-contract`** that has only outputs. Terragrunt orders the run and the values are never copied. Bad: the cell's plan needs read on the platform's state and its key, which the client pipeline's identity is not to have; and `mock_outputs` is a known fragility.

A cell may also never use a `dependency` on another cell, and no unit reads another unit's `inputs.enc.yaml` (requirement R-C2 below).

### 4.4 The cell template

One module, `infrastructure/modules/cell`, takes the existing resources of the tenant parts of table 2.1 as sub-modules (`zone`, `site`, `mail`, `edge`, `status-entry`, `project`). Each sub-module is the current code of a layer, reused; the state is what changes. A feature absent for a tenant is an absent input (no site, no status page), never a variant of the template, as principle P2 asks (customisation is configuration, never per-installation code, [`principles.md`](principles.md)).

Inputs of a cell, one structure: its zones with their records, redirects, catch-all, sending domains, its sites (repository, bucket, hostname, status), its project. The keys keep the codename rules: zone `<codename>-<number>`, site `<codename>-<name>`, bucket unique per site. The existing validations (`dns/variables.tf`, `sites/variables.tf`) move with the sub-modules.

**The zone is in the cell** (recommended). It is the fact five units read today, and in the cell it becomes a local reference: custom domains, records, redirects, catch-all, HSTS and the status name all find the zone without leaving the state. The zone keeps `prevent_destroy` (`zones.tf:5`), so removing a cell is a deliberate act. The one reader outside is the platform: `build-cache` and the platform hostnames live in the company's zone, which is in the company's cell. The platform looks it up by name with the provider's data source, reading reality and not a peer's file; the order (the company's cell exists first) is true since the cell predates the cache. The alternative, zones as platform, keeps one zone unit that every cell and the platform read: it restores the shared read this study removes, so it is the second choice.

**What the cell does not create**: the repository of a site. The repository belongs to `source-control` (platform). The cell takes the repository name as input and fails loudly at plan if it does not exist. Onboarding a site is therefore two pull requests in order (repository, then cell) or one pull request in which the platform part is merged first. Open question, section 7.

### 4.5 Where a cell's inputs live

| Kind of tenant                                      | Cell lives in                                                                         | Names                                          | Inputs file                                    |
| --------------------------------------------------- | ------------------------------------------------------------------------------------- | ---------------------------------------------- | ---------------------------------------------- |
| Cocreiamo's own tenants (the company, own ventures) | `infrastructure/cells/<codename>/` of the public monorepo                             | codenames, ADR-0011 stays for them             | `inputs.enc.yaml` in the cell, SOPS, per cell  |
| A client                                            | `freelance/<client>/infrastructure/` of the private monorepo (decision of 2026-12-04) | real names in clear, the repository is private | `inputs.yaml` in clear, in the client's folder |

A client cell is the same `terragrunt.hcl` as any other: it includes the same template module from the public monorepo, pinned by commit through the Bazel module. The map of tenants and the clients' codenames leave the public repository, as decided. Today's `tenants/freelance/<codename>` units are the first cells of the second kind and already follow the shape: one directory, a `terragrunt.hcl` of ten lines, an `inputs.enc.yaml`, an `imports` block.

Each cell has its own inputs file next to it. This removes the shared encrypted files (`dns/inputs.enc.yaml` and the others) and with them the read of 2.2: the file of a tenant changes only that tenant's plan.

### 4.6 State and encryption

- **Prefix**: `path_relative_to_include()` of `root.hcl`, as today. A public cell is `cells/<codename>`; a client cell is under a prefix of its own in the clients' part of the bucket. A cell directory never moves: moving starts an empty state (`tenants/README.md`).
- **Encryption**: as ADR-0004 (client-side, `enforced = true`). One key per trust domain, not per cell: the platform key as today, and one key for the clients, which the private pipeline's identity may use and the platform key it may not. The public pipeline's `plan` and `apply` identities keep the platform key. A key of its own for one client only with an account of its own, as the decision already says for the identity.
- **Access**: the client identity reads and writes the clients' prefix only (an IAM condition on the object name), so a bad client cell cannot reach the platform's or another domain's state. ASSUMED: that the condition on the object name works with the bucket's uniform access; to be checked in the first client cell.
- **Cost**: one state object per cell, a few kilobytes each plus versions; nothing else.

### 4.7 The pipeline with cells

- **Plan** on a pull request: `terragrunt run --all --filter '[origin/main...HEAD]'` as today. The cell's inputs are in its own directory, so a change to one tenant selects exactly that cell (mechanism 4 of 2.2 disappears). A change to the template module or to the contract selects every cell, as it should; the plan shows each.
- **Parallelism**: cells share nothing and have no order among themselves, so `terragrunt run --all` runs them in parallel (limit with `--parallelism`). ASSUMED: that a failed cell does not stop the others in a run; to be read in the Terragrunt options before the pipeline task relies on it.
- **Apply** after a merge: one plan artifact per cell, as today (ADR-0007); an apply of one cell fails alone. The classification (ADR-0021) is per cell and now has a better grain: a plan that touches only one tenant's cell can be shown to the founder as one tenant.
- **Rollout of a change of the template**: the template module is a versioned directory; a client cell takes it by its own pin, so a change reaches clients when the pin is moved, cell by cell. The public cells share a checkout: a change reaches them together. Mitigation to be built only if needed: a canary list (the company's own cell first), a second run for the rest.
- **Offboarding** is one deliberate pull request that removes a cell with `removed` blocks and, by the founder's approval of that plan, the destroy of what is not protected (`shared/skills/approving-a-destroy/SKILL.md`).
- **Drift** is per cell: an issue names the cell, not the layer.

### 4.8 Codenames kept

A cell is named by the tenant's codename and nothing else. The directory, the state prefix and the keys of every `for_each` carry the codename (ADR-0011, rule 1; `using-opentofu-terragrunt`, rule 8). A client's codename is visible only in the private monorepo after the decision of 2026-12-04, but the shape of the key is kept, so the same tools check both.

### 4.9 What the design costs and gives, in short

- Gives: a tenant change is one plan, one apply, one review; a failure stops one tenant; no unit reads another's files; a new tenant is a scaffold of one directory.
- Costs: more states (one per tenant, now a handful); a template change is a wide change, with the blast radius of all cells that the layers had by tenant; every cell holds every provider's credentials during its run; a migration (section 5).

## 5. Migration

The code of the layers is kept as sub-modules, so the work is moving state, not rewriting resources. The rule of `using-opentofu-terragrunt` applies throughout: imports and removals are code, reviewed and applied by the pipeline; none by hand against the real state (rule 22).

### 5.1 Per resource: how it moves

| Resource (table 2.1)                                                               | Into the cell                                                                                                  | Out of the old unit              | Note                                                                                          |
| ---------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- | -------------------------------- | --------------------------------------------------------------------------------------------- |
| zone, DNSSEC, HSTS, records (`dns`)                                                | `import` with the identifiers the unit already generates (`dns/terragrunt.hcl`, imports)                       | `removed` with `destroy = false` | zone has `prevent_destroy`; a plan that proposes a destroy is a mistake of the draft          |
| catch-all, sending domain (`email`)                                                | `import`, ids as in `email/terragrunt.hcl`                                                                     | `removed`, `destroy = false`     |                                                                                               |
| identity and mail-from of the company domain (`email`)                             | `import`, ids as in `email/terragrunt.hcl`                                                                     | `removed`, `destroy = false`     | the configuration set and the rest stay in the platform unit; its imports stay where they are |
| redirects (`edge`)                                                                 | `import`                                                                                                       | `removed`, `destroy = false`     | the `edge` unit is then empty and is deleted                                                  |
| bucket, custom domain, registry entry, GitHub variables and Environments (`sites`) | `import`                                                                                                       | `removed`, `destroy = false`     | GitHub secrets: see the next row                                                              |
| publish token and the secrets derived from it (`sites.tf:37`, `:56` to `:100`)     | not imported: see 5.3                                                                                          | see 5.3                          | the key of the secret is a digest of the token's value (`sites.tf:60`)                        |
| `status.<site>` domain (`status`)                                                  | `import`                                                                                                       | `removed`, `destroy = false`     |                                                                                               |
| cloud project and audit configuration (`tenants/*/*`)                              | none: the unit already is a cell; it takes the template by a changed `source` and a `moved` of the module path | none                             | a rename of a module path inside one state is what `moved` is for                             |
| platform parts of `sites`, `status`, `email`                                       | stay in their state as a new smaller unit: the unit keeps its path and loses the per-tenant `for_each` entries | `removed` of the tenant entries  | no state moves for the platform part, so no risk for it                                       |

### 5.2 Order, for each tenant, one at a time

The first tenant is the company's own (the lowest cost of a mistake that is not a client's, and the one the platform reads). Then the founder's ventures, then each client's cell, last in the private monorepo.

1. **Contract**: add `modules/platform-contract` and its `check` blocks; plan shows no change (no resource).
2. **Template**: add `modules/cell` and its sub-modules from the code of the layers, with their tests (`tofu test`, mocked providers), no cell yet; no plan change.
3. **Cell with imports** (one pull request per tenant): the cell directory with its inputs and the `import` blocks. The plan must show: imports of every resource of the tenant, zero create, zero update, zero destroy, and, for the secrets of 5.3, the stated exception. This is the adoption of rule 22; requirements R22 and R24 apply as they are. The apply goes to the founder: ADR-0021 treats an import as not clear.
4. **Old unit forgets** (the same pull request or the next, but before anyone changes the tenant): `removed` blocks with `destroy = false` for each resource of the tenant. The plan must show the same count of resources leaving the state and none destroyed. Between steps 3 and 4 both states hold the object: nothing may be applied to that tenant by another pull request (a freeze of the tenant, hours).
5. **Check**: a plan of the cell and of the old unit, both with no difference. The count of resources in the old unit's state falls by the tenant's count.
6. **When the last tenant has moved**, delete the empty `dns`, `email`, `edge` and per-tenant parts of `sites` and `status` and their old state objects (the founder deletes the objects, as `tenants/README.md` says for a moved unit).
7. **Private monorepo**: move each client's cell with the decision's work item ([work](../../work/2026-12-04-move-the-client-tenants-to-the-private-monorepo.md)); the cell is built first in the public one only if the client's real name is not needed, otherwise built directly in the private one. This study's migration and that move compose: cells first, then the move of a cell is a change of repository and of state prefix, again by import and `removed`.

### 5.3 The tokens: the one resource that cannot simply be imported

READ (`sites.tf:60`): the secret written into a site's repository is a digest of the value of the publish token. ASSUMED: that the provider returns no `value` for an imported account token (the platform shows a token's value once); a trial on one site decides. If so, an imported token has no value, the secret would be recomputed from nothing, and the site's publishing breaks. Two ways:

- **Rotate**: the cell creates a new token and sets the secrets, the old token is destroyed by the old unit on a destroy plan approved by the founder for that plan (`approving-a-destroy`). Cost: one destroy per site, one short window in which the old secret is replaced; a site publishes after the apply.
- **Move the state object** by a maintainer's `tofu state` operation on the plan identity's copy: keeps the value, but is a by-hand state operation the rules forbid for the pipeline.

Recommended: rotate, tested first on the company's own site. It also rotates the token, which is no loss.

### 5.4 What a plan must show, at each step

- Step 3: only `import` actions; no create, update, destroy or replace, except the rotation in 5.3, which shows as a create of the token and an update of three secrets.
- Step 4: a resource leaves the state, with the action the `removed` block yields (ASSUMED: shown as `forget`; one trial decides, and `pipeline:classify` and `infrastructure/tools/src/pipeline/summary.ts` must know it before the first apply, or the plan goes to the founder as an unknown action, which is the safe default of ADR-0021).
- Always: no `delete` in the JSON of any plan, checked by the existing destroy guard; the public summary shows addresses and actions only (ADR-0008), and the keys of the cells are codenames.

### 5.5 Rollback

- Before step 4: delete the cell's pull request; the old unit still holds the objects; nothing is lost. The cell's state, if applied, is removed by the founder from the bucket (it holds only imports).
- After step 4: restore the old unit's code with `import` blocks for the tenant (the identifiers are in the repository's history and the old encrypted file) and `removed` blocks in the cell: the same procedure in the other direction. The old state objects are kept, unused, until the last tenant has moved and the founder has confirmed (as the move of `tenants/*` does today), so a rollback can also restore a state object from the bucket's versions (ADR-0004: versioning).
- A token rotated in 5.3 is not rolled back: the new one stays.

### 5.6 Effort

In steps, not days; each is a pull request or a trial.

1. The trial that decides the three ASSUMED points of the migration (the `forget` action of `removed`, the value of an imported token, the affected filter with a cell): one throwaway unit and one throwaway token, planned on the maintainer's machine. 1 step.
2. The contract module and its checks. 1 step.
3. The cell template with sub-modules and their tests, built by moving the code of the layers. 3 steps (the zone and edge part, the site and status part, the mail and project part).
4. The scaffold task for a new cell, the requirements and their checks (section 6), the update of `architecture.toml` and `docs/architecture.md` (units become cells). 2 steps.
5. The first cell, the company's own, with its imports and removals, and the approval by the founder. 1 step, repeated for each of the other tenants: 1 step each, a handful.
6. Cleanup of the empty units and the old state objects. 1 step.
7. The change to `pipeline:classify` and `infrastructure/tools/src/pipeline/summary.ts` if the trial shows an unknown action. 1 step.

About 11 steps plus one per tenant. The longest wait is the founder's approval of each import and of the token destroys.

## 6. Proposed SysML requirements (in this document only)

Not yet in `infrastructure/requirements/`, and not run through the SysML pilot (`shared/skills/using-sysml-pilot/SKILL.md`). If the founder says yes, each becomes a file there, with its verification and a number. Each is written as a positive property with the evidence that shows it.

```sysml
package TenantAsTheUnit {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aTenantsResourcesAreInExactlyOneCell {
        @FitnessFunction { trigger = Trigger::review; }
        doc /* Every resource of a tenant shall be in the state of exactly
             * one cell, the cell named by the tenant's codename. */
        subject sys : System;
    }

    requirement aCellReadsOnlyThePlatformContract {
        @FitnessFunction { trigger = Trigger::review; }
        doc /* A cell shall take what it needs from outside itself only from
             * the platform contract module, and shall neither decrypt
             * the input file of another unit nor read the state of
             * another unit. */
        subject sys : System;
    }

    requirement noCellDependsOnAnotherCell {
        @FitnessFunction { trigger = Trigger::review; }
        doc /* No cell shall declare a dependency or a dependencies entry
             * on another cell. */
        subject sys : System;
    }

    requirement aCellIsTheTemplatePlusItsInputs {
        @FitnessFunction { trigger = Trigger::review; }
        doc /* Every cell directory shall consist of the same terragrunt.hcl
             * as the template, naming the template module, and of its own
             * inputs file; a tenant's difference shall be an input. */
        subject sys : System;
    }

    requirement thePlatformContractMatchesThePlatform {
        @FitnessFunction { trigger = Trigger::runtime; }
        doc /* Each value of the platform contract shall be read from the
             * platform in the plan of the platform unit that creates it,
             * and a difference shall fail that plan. */
        subject sys : System;
    }

    requirement aChangeToOneTenantPlansOnlyItsCell {
        @FitnessFunction { trigger = Trigger::runtime; }
        doc /* A pull request that changes only one tenant's inputs shall
             * select the plan of that cell and of no other unit. */
        subject sys : System;
    }

    requirement aMigrationStepDestroysNothing {
        @FitnessFunction { trigger = Trigger::runtime; }
        doc /* The plan of a step that moves a tenant to its cell shall hold
             * no destroy and no replace, except the rotation of the
             * publish token that the founder approved for that plan. */
        subject sys : System;
    }

    requirement aClientCellHoldsNoPlatformPermission {
        @FitnessFunction { trigger = Trigger::runtime; }
        doc /* The identity that applies a client's cell shall have no
             * permission on the platform's state, its key or its resources. */
        subject sys : System;
    }
}
```

Verifications, one for each:

| Requirement                                | Verification                                                                                                                                                                                                                      |
| ------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| in exactly one cell                        | A test lists the resource addresses of every cell's plan from the plan JSON and the keys of the inputs, and fails when a codename's zone, site or domain is in two cells' inputs or in a platform unit.                           |
| reads only the platform contract           | A test scans every `terragrunt.hcl` of a cell and fails on `sops_decrypt_file` of a path outside the cell, on `dependency`, `dependencies` and `terraform_remote_state`; the contract module is the only external source allowed. |
| no cell depends on another                 | The same scan; it also fails on a `config_path` that names a sibling cell.                                                                                                                                                        |
| the template plus its inputs               | A test compares each cell's `terragrunt.hcl` with the scaffold output for its codename, byte for byte.                                                                                                                            |
| the contract matches the platform          | The `check` blocks of the platform units; seen failing by a test with a mocked provider that returns another value.                                                                                                               |
| a change plans only its cell               | A test makes a change to one cell's inputs on a scratch branch and reads the list of selected units from the filter; fails when it is not that cell alone.                                                                        |
| a migration step destroys nothing          | The destroy guard of the pipeline on the plan JSON of each step; R24 applies, and the exception names the token's address.                                                                                                        |
| a client cell holds no platform permission | A test of the bootstrap's IAM bindings (R15 to R21 style): the clients' identity is bound to the clients' prefix and key and to no platform role.                                                                                 |

## 7. Risks, and what stays unresolved

Risks:

- **A template change is a wide change.** The layers' blast radius (every tenant) comes back for a change of the module, not of an input. Mitigation: the pin of client cells, a canary, plans of every cell in the pull request. Residual: public cells move together.
- **Every cell run holds every provider's credentials.** A bug in a cell's code could in principle use any. Today a layer holds one or two providers. Mitigation: the template is one reviewed module; ADR-0006 identities unchanged. Residual, accepted by the size of the team.
- **A double-owned object during the migration** (steps 3 and 4): an apply of another change in between could fight. Mitigation: a freeze of the tenant for hours; a tenant at a time.
- **The migration is a one-way door for the platform's bookkeeping**: the old state objects are kept until the end, so it is reversible in code but costs a founder's approval for each import.
- **Provider quirks** (GAP-006: import blocks crash the module tests; the imports are generated by Terragrunt into a file the tests do not read, as today).
- **A thin evidence base**: the whole design rests on one maintainer's reading of five `terragrunt.hcl`; the three ASSUMED points have not been run.

Unresolved:

1. Whether the zone is in the cell (recommended) or in the platform (second choice).
2. Whether the contract is a module of constants (recommended) or `dependency` outputs, which the client pipeline's identity cannot read.
3. Whether the site repository is created by the cell or stays in `source-control` (recommended: stays; two ordered pull requests to onboard a site).
4. Whether `sites-worker`, `status-monitor` and `mail-sending` are three units or one at the start.
5. The token rotation: confirmed only by the trial.
6. When a cell of a client moves to the private monorepo relative to this migration (the work item of that move says after the open fronts close).
7. Whether `terragrunt.stack.hcl` ever replaces the scaffold: only when cells number in the dozens, and only if the pipeline can see generated units (section 3.3).
8. A second key, for the clients, and the IAM condition on object names: to be tried in the first client cell.

### What the founder is asked to decide

Short, each a yes or no on one sentence:

1. The tenant is the unit: one state, one plan and one apply for each tenant, instead of one for each layer.
2. The layers become modules of the cell template; only the platform keeps units of its own.
3. The cells read the platform through one module of constants, and never through each other's files or states.
4. The zone of a tenant is in its cell.
5. The site repository stays in `source-control`; a cell only names it.
6. The migration goes tenant by tenant, the company's own first, each import and the token rotations approved by the founder for that plan.
7. The three open points of section 5.6 are tried first on a throwaway unit before any real tenant moves.

If the answer to 1 is no, nothing changes: the layers stay unwired, as decided today, and the cross-reads of 2.2 stay a known weakness, with `work/` to hold them.

## 8. Completeness pass

What mature projects of this kind have, adopted or skipped (`designing`, first order, rule 16):

- A cell router and a control plane: adopted as Cloudflare's routing by hostname (the registry) and this repository with its pipeline; no router of our own.
- Cell-by-cell rollout with a canary: skipped for now, built when a template change first hurts.
- A cell size and a placement policy (many tenants in a cell): skipped; one tenant a cell, as the founder suggests; a pooled cell would be a decision of its own.
- Per-cell cost and quota accounting: skipped; the cost of a tenant is already in its project.
- A deployment catalogue (Backstage, a `catalog-info.yaml` for each client): already decided for the clients' folders; a cell is the natural object to describe in it.
- Generated cells from a stack: skipped, see section 3.3.

## 9. Sources

- AWS, [What is a cell-based architecture?](https://docs.aws.amazon.com/wellarchitected/latest/reducing-scope-of-impact-with-cell-based-architecture/what-is-a-cell-based-architecture.html), read 2026-12-04.
- AWS, [Silo, pool, and bridge models](https://docs.aws.amazon.com/wellarchitected/latest/saas-lens/silo-pool-and-bridge-models.html), read 2026-12-04.
- Microsoft, [Architectural approaches for a multitenant solution, Deployment Stamps](https://learn.microsoft.com/en-us/azure/architecture/guide/multitenant/approaches/overview), read 2026-12-04.
- Terragrunt, [Explicit stacks](https://docs.terragrunt.com/features/stacks/explicit) and [the `dependency` block](https://docs.terragrunt.com/reference/hcl/blocks/dependency), read 2026-12-04.
- OpenTofu, [Refactoring](https://opentofu.org/docs/language/modules/develop/refactoring/), read 2026-12-04.
- Of this repository: ADR-0004, 0005, 0006, 0007, 0008, 0011, 0021 of `infrastructure/docs/adr/`; `infrastructure/root.hcl`; the `terragrunt.hcl` of each unit; `shared/skills/using-opentofu-terragrunt/SKILL.md`; the two decisions of 2026-12-04 on the private monorepo.
