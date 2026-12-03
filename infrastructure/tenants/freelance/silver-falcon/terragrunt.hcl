# What this subtenant has on the cloud platform (ADR-0011). It is a client of
# the tenant `freelance` (the founder's own work): the directory is the
# subtenant's codename, under the tenant's. What the code describes is in
# modules/tenant, the same for every subtenant.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_parent_terragrunt_dir()}/modules/tenant//."
}

# The tenant's real names and identifiers, which are not public (ADR-0008).
inputs = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml"))

# What is adopted, declared as code and applied by the pipeline (R23).
#
# GAP-006: this declaration is generated here, and not written next to the
# resource, because the tests of the module crash on an import block.
#
# The state of a unit is kept under the path of its directory, so a unit moved
# to another directory starts with an empty state. Both resources the module
# describes are imported into it: the project and the audit configuration
# already exist on the platform, so the plan of a move is made of imports and
# changes nothing there. The state kept under the old path stays, unused,
# until the founder deletes that object.
generate "imports" {
  path      = "imports.tf"
  if_exists = "overwrite"
  contents  = <<-IMPORTS
    import {
      to = google_project.this
      id = var.project_id
    }

    import {
      to = google_project_iam_audit_config.all
      id = "$${var.project_id} allServices"
    }
  IMPORTS
}
