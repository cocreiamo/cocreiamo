# The status pages of the sites without a repository each (ADR-0017,
# requirement R46): the database and the queue of the one monitor, the
# token its repository `status` deploys with, and the name status.<site>
# of each site it serves a page for.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  # Which name a site answers at is not public (ADR-0008).
  sites = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/../sites/inputs.enc.yaml")).sites
  dns   = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/../dns/inputs.enc.yaml"))
}

# A name status.<site> held by a record of the DNS unit cannot be given to
# the Worker: that unit applies first. It also reads the zones and the
# account of that unit. `skip_outputs` keeps the values read as they are
# today (see the unit of the sites).
dependency "dns" {
  config_path  = "../dns"
  skip_outputs = true
}

# It also reads the list of the sites that the unit of the sites holds.
dependency "sites" {
  config_path  = "../sites"
  skip_outputs = true
}

inputs = {
  account_id = local.dns.account_id
  # The sites whose page is served: those the unit of the sites marks.
  hostnames = { for key, site in local.sites : key => site.hostname if try(site.status, false) }
  zones     = { for zone in values(local.dns.zones) : zone.name => zone.id }
  # Present only when the pipeline applies: a plan reads tokens with the
  # token that reads (docs/runbooks/secrets.md).
  token_that_changes_tokens = get_env("CLOUDFLARE_BOOTSTRAP_TOKEN", "")
}
