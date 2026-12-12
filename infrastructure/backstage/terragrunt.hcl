# The portal of the organization (services/backstage): the Access application and the name in front of
# its Worker, and the token its repository deploys it with. Backstage holds no right to change this: it
# is a window on git (decision 2026-12-12, services/backstage/docs/adr/).

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# The unit calls the contract module, which is outside its directory: the
# whole tree is copied, and the unit runs from its own folder.
terraform {
  source = "${get_parent_terragrunt_dir()}//backstage"

  exclude_from_copy = [".cache/**", "**/.terraform/**"]
}

inputs = {
  # Present only when the pipeline applies: a plan reads tokens with the
  # token that reads (docs/runbooks/secrets.md).
  token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
}
