# Cells

A cell is one tenant's complete presence: its zones, what they serve, its sites and its project, in one state, one plan and one apply (ADR-0022). Every directory under `cells/` and `cells/clients/` holds the same `terragrunt.hcl`, which names `modules/cell`, and the tenant's own `inputs.enc.yaml`. A tenant's difference is an input, never a variant of the code.

The directory is the tenant's codename (ADR-0011) and never moves: the state is kept under its path, so a moved directory starts an empty state. Cells share nothing and read nothing from each other; what the platform gives is `modules/platform-contract`.

`mise run cells:generate-scaffold -- <codename>` writes a new cell, and `mise run cells:generate-inputs` writes the inputs of the cells from the encrypted files of the layers they replace.
