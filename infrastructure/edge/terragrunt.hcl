# What happens to a request before it reaches a site (ADR-0003): today, the
# redirects of the zones. Everything here existed before the code and is
# adopted.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# This unit reads the zones, and the account, that the unit of the DNS
# describes (from its inputs file): the edge is written, so the graph orders
# the DNS first. `skip_outputs` keeps the values read as they are today; a
# change to read them from the outputs of the DNS unit needs a real plan
# (`architecture/runbooks/declaring-and-testing-boundaries.md`).
dependency "dns" {
  config_path  = "../dns"
  skip_outputs = true
}

locals {
  # The zones are described once, in the unit of the DNS; here only their
  # identifiers are read. None is public (ADR-0008).
  zones   = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/../dns/inputs.enc.yaml")).zones
  private = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml"))
}

inputs = {
  zones     = { for key, zone in local.zones : key => zone.id }
  redirects = local.private.redirects
}

# What is adopted, declared as code and applied by the pipeline (R23).
#
# GAP-006: these declarations are generated here, and not written next to the
# resources, because the tests of the unit crash on an import block.
generate "imports" {
  path      = "imports.tf"
  if_exists = "overwrite"
  contents  = <<-IMPORTS
    import {
      for_each = var.redirects
      to       = cloudflare_ruleset.redirects[each.key]
      id       = "zones/$${var.zones[each.key]}/$${each.value.id}"
    }
  IMPORTS
}
