# Sign-in to the dashboard of the edge platform through the Workspace
# (decision 2026-12-10-cloudflare-dashboard-sign-in-goes-through-the-workspace).

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# The unit calls the contract module, which is outside its directory: the
# whole tree is copied, and the unit runs from its own folder.
terraform {
  source = "${get_parent_terragrunt_dir()}//access"

  exclude_from_copy = [".cache/**", "**/.terraform/**"]
}

inputs = {
  # Present only when the pipeline applies: a plan reads tokens with the
  # token that reads (docs/runbooks/secrets.md).
  token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
}
