# Cells: write the inputs, move a tenant, add a tenant

A cell is one tenant's state ([ADR-0022](../adr/0022-the-tenant-is-the-unit-of-infrastructure.md)). Nothing here is applied by hand: the pipeline applies, the founder approves.

## Write the inputs of the cells (once, after the merge request is open)

Before: signed in with `gcloud auth login`, able to decrypt the old encrypted files (the key of the maintainer), on the branch of the pull request, with the old files still on `origin/main`.

1. The inputs were written once, from the old encrypted files, by a command that is now deleted (the migration is the one-off ADR-0022 names); they are committed. Read them through `git log` of `cells/`, and rewrite one with `sops edit`.
2. Check `git status`: one `cells/**/inputs.enc.yaml` for each tenant, the rewritten inputs of `email` and `build-cache`, and `modules/platform-contract/contract.json` with its four values.
3. Commit and push. The check "every cell has its inputs" turns green; the plans of the pull request show, for each cell, imports and the creation of the new publish tokens.

## Move a tenant (one at a time, the company's own first)

1. Freeze the tenant: no other pull request changes it for the hours of the move.
2. Read the plan of the cell: only imports, plus for each site one new token and the update of the three secrets in the repository or Environment of the site. A create, update or destroy of anything else is a mistake of the inputs: stop.
3. Read the plan of the old units: only `forget` for what the cell holds, plus the delete of the old publish token of each site, which the founder approves for that plan (`approving-a-destroy`).
4. Apply the cell first, then the old units. A site publishes again after the apply of its cell.
5. Plan again: no difference in the cell and in the old units. The old unit's state lists fewer resources by the tenant's count.
6. When the last tenant has moved, delete the units `dns`, `edge` and `tenants/` and their state objects (the founder deletes the objects).

An import identifier that is wrong fails the plan of that cell and changes nothing on a platform: correct it in `cells/template.hcl` for every cell.

## Add a tenant

1. `mise run cells:generate-scaffold -- cells/<codename>` (`cells/clients/<codename>` for a client).
2. `sops edit cells/<codename>/inputs.enc.yaml` with the variables of `modules/cell/variables.tf`.
3. A site's repository must exist in `source-control` first; the cell only names it.

## Roll back

Before the old units forget: close the pull request; the old units still hold everything. After: restore the old code with `import` blocks for the tenant and `removed` blocks in the cell. A rotated token is not rolled back.
