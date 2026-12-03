<!--
SPDX-FileCopyrightText: 2026 Cocreiamo di Bilotta Francesco

SPDX-License-Identifier: AGPL-3.0-only
-->

# Tenants

A tenant is a brand of the platform; its customers are its subtenants (founder's decisions of 2026-12-03, recorded in the architecture repository). A unit lives at `tenants/<tenant>/<codename>/`, the codename of the subtenant being the only name of a client that appears here (ADR-0011).

| Tenant      | What it is                                                                    | Units today                                                      |
| ----------- | ----------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| `cocreiamo` | Tenant zero: Cocreiamo as a brand, holding its own things; the first customer | None: the company's own project is the bootstrap's, not a tenant |
| `freelance` | The founder's freelance work; its subtenants are the founder's clients        | `freelance/nimble-harbor`, `freelance/silver-falcon`             |

The state of a unit is kept under the path of its directory. Moving a unit therefore starts an empty state, filled by the import blocks of the unit (see the comment in each `terragrunt.hcl`).
