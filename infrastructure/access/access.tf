# Every sign-in of the company domain to the dashboard of the edge platform
# goes through the Workspace (decision
# 2026-12-10-cloudflare-dashboard-sign-in-goes-through-the-workspace). The
# way back in when the Workspace is down is a token kept offline that turns
# the connector off (docs/runbooks/dashboard-sign-in.md).

locals {
  account_id   = module.contract.account_id
  email_domain = "cocreiamo.com"
}

# The identity provider existed before the code: the founder made it in the
# dashboard with the OAuth client of the Google sign-in (configured-by-hand.yaml),
# so the code adopts it. Once the plan has imported it the block does nothing;
# a simulated provider cannot import, so the tests set the list empty.
import {
  for_each = var.adopted_identity_providers
  to       = cloudflare_zero_trust_access_identity_provider.workspace
  id       = "accounts/${local.account_id}/${each.value}"
}

# Type google, not google-apps: the OAuth client's consent screen is Internal,
# so only members of the Workspace can sign in, and the dashboard's single
# sign-on accepts any identity provider of Zero Trust. google-apps adds only
# the groups of the Workspace, read through the Admin SDK, which nothing here
# uses.
resource "cloudflare_zero_trust_access_identity_provider" "workspace" {
  account_id = local.account_id
  name       = "Google (${local.email_domain})"
  type       = "google"

  config = {
    pkce_enabled = true
  }

  # The client of the Google sign-in is the founder's, entered in the
  # dashboard: the code never holds or reads its id or its secret, so no plan
  # needs a credential, and a client rotated in the console is not undone.
  lifecycle {
    ignore_changes = [config.client_id, config.client_secret]
  }
}

# While `enabled` is false the connector exists and the domain is verified,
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
