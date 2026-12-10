# The metering ledger: a bucket under a lock without end, the token that can
# only add to it, the token that reads the analytics of the account, and the
# Environment of the workflow that appends.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_parent_terragrunt_dir()}//ledger"

  exclude_from_copy = [".cache/**", "**/.terraform/**"]
}

inputs = {
  # Present only when the pipeline applies: a plan reads tokens with the
  # token that reads (docs/runbooks/secrets.md).
  token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
}
