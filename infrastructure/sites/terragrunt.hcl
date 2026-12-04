# What a site served by the organization's Worker has on the platforms: its
# bucket, the token its repository publishes with, and that token in the
# repository (requirement R43). The Worker itself is the repository `sites`.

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
  # Which repository and bucket a key stands for is not public (ADR-0008).
  private = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml"))
  dns     = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/../dns/inputs.enc.yaml"))
}

inputs = {
  account_id = local.dns.account_id
  sites      = local.private.sites
  # The zones are described once, in the unit of the DNS; here a name is
  # matched to the identifier of its zone.
  zones = { for zone in values(local.dns.zones) : zone.name => zone.id }
  # Present only when the pipeline applies: a plan reads tokens with the
  # token that reads (docs/runbooks/secrets.md).
  token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
}
