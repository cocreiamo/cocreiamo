# Every sign-in of the company domain to the dashboard of the edge platform
# goes through the Workspace (decision
# 2026-12-10-cloudflare-dashboard-sign-in-goes-through-the-workspace). The
# way back in when the Workspace is down is a token kept offline that turns
# the connector off (docs/runbooks/dashboard-sign-in.md).

locals {
  account_id   = module.contract.account_id
  email_domain = "cocreiamo.com"

  # The file the console of Google gives for an OAuth client of a web
  # application: its id and its secret under "web".
  client = jsondecode(data.google_secret_manager_secret_version.sign_in_client.secret_data).web
}

# Plan and apply both read it: the secret of the identity provider is not a
# write-only attribute of the provider, so the plan needs the value the apply
# will send. Both identities already decrypt the state, which holds it anyway.
data "google_secret_manager_secret_version" "sign_in_client" {
  secret = "cloudflare-sign-in-client"
}

resource "cloudflare_zero_trust_access_identity_provider" "workspace" {
  account_id = local.account_id
  name       = "Google Workspace"
  type       = "google-apps"

  config = {
    client_id     = local.client.client_id
    client_secret = local.client.client_secret
    apps_domain   = local.email_domain
    pkce_enabled  = true
  }
}

# While `enforced` is false the connector exists and the domain is verified,
# but password sign-in still works: it is turned on only after the sign-in
# through the Workspace was tried.
resource "cloudflare_sso_connector" "workspace" {
  account_id         = local.account_id
  email_domain       = local.email_domain
  begin_verification = true
  enabled            = var.enforced

  depends_on = [cloudflare_zero_trust_access_identity_provider.workspace]
}

data "cloudflare_zone" "company" {
  filter = {
    name = local.email_domain
  }
}

# The platform polls this record for two days after verification begins.
resource "cloudflare_dns_record" "sso_verification" {
  zone_id = data.cloudflare_zone.company.zone_id
  name    = local.email_domain
  type    = "TXT"
  ttl     = 1
  content = "\"${cloudflare_sso_connector.workspace.verification.code}\""
  comment = "Verifies the domain for single sign-on to the dashboard (infrastructure/access)"
}
