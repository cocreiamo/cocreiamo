# What the platform of the sites has: the token and the Environment the
# repository of the Worker deploys with, and the one list of the sites
# (requirement R43, R47). What a site has is in its tenant's cell (ADR-0023).

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# The unit calls the contract module, which is outside its directory: the
# whole tree is copied, and the unit runs from its own folder.
terraform {
  source = "${get_parent_terragrunt_dir()}//sites"

  exclude_from_copy = [".cache/**", "**/.terraform/**"]
}

inputs = {
  # Present only when the pipeline applies: a plan reads tokens with the
  # token that reads (docs/runbooks/secrets.md).
  token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
}
