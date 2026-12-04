# The store a product's builds share (ADR-0015, requirement R44): a bucket
# anyone reads at a name of ours, and the token with which the Worker of
# the repository `build-cache` gives a job credentials that last minutes.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_parent_terragrunt_dir()}//build-cache"

  exclude_from_copy = [".cache/**", "**/.terraform/**"]
}

# The names and the zones they are under are not public (ADR-0008). The zones
# are the company's cell's; here the identifier of the one the names are under
# is copied by `mise run cells:generate-inputs`, and read from no other unit.
inputs = merge(
  yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml")),
  {
    # Present only when the pipeline applies: a plan reads tokens with the
    # token that reads (docs/runbooks/secrets.md).
    token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
  }
)
