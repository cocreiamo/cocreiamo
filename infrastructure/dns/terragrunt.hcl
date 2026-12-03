# The zones and their records (ADR-0003). Every zone belongs to a tenant and
# is named by its codename (ADR-0011); the company is a tenant like the
# others. Everything here existed before the code and is adopted.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# The names of the zones, their records and every identifier: none is public
# (ADR-0008). The keys of the file are: a zone is its tenant's codename and
# the position of the domain in the map of tenants; a record is its zone,
# its type and a digest of its name.
inputs = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml"))

# What is adopted, declared as code and applied by the pipeline (R23).
#
# GAP-006: these declarations are generated here, and not written next to the
# resources, because the tests of the unit crash on an import block.
generate "imports" {
  path      = "imports.tf"
  if_exists = "overwrite"
  contents  = <<-IMPORTS
    import {
      for_each = var.zones
      to       = cloudflare_zone.this[each.key]
      id       = each.value.id
    }

    import {
      for_each = var.zones
      to       = cloudflare_zone_dnssec.this[each.key]
      id       = each.value.id
    }

    import {
      for_each = { for key, record in var.records : key => record if record.id != null }
      to       = cloudflare_dns_record.this[each.key]
      id       = "$${var.zones[each.value.zone].id}/$${each.value.id}"
    }
  IMPORTS
}
