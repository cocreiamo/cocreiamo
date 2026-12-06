# The storage of the nightly backups: a bucket for the repositories of the
# organization and another for the client sites, each written with a token
# that holds that bucket alone, and the Environment of the workflow that
# writes it.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_parent_terragrunt_dir()}//backups"

  exclude_from_copy = [".cache/**", "**/.terraform/**"]
}

# The names of the buckets are not public (ADR-0008).
inputs = merge(
  yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml")),
  {
    # Present only when the pipeline applies: a plan reads tokens with the
    # token that reads (docs/runbooks/secrets.md).
    token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
  }
)
