# The status monitor of the platform (ADR-0017, requirement R46): the database
# and the queue of the one monitor and the token its Worker deploys with. The
# page of a site is in its tenant's cell (ADR-0022).

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# The unit calls the contract module, which is outside its directory: the
# whole tree is copied, and the unit runs from its own folder.
terraform {
  source = "${get_parent_terragrunt_dir()}//status"

  exclude_from_copy = [".cache/**", "**/.terraform/**"]
}

inputs = {
  # Present only when the pipeline applies: a plan reads tokens with the
  # token that reads (docs/runbooks/secrets.md).
  token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
}
