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

# The way back in when the Workspace cannot sign anyone in: the token of the
# account that turns the connector off (docs/runbooks/dashboard-sign-in.md).
# The founder made it in the dashboard, so the code adopts it; its value is
# kept offline and is never read, written or stored here. It holds the one
# permission and nothing else, no end date and no address filter, because the
# day it is needed nobody knows from where.
locals {
  break_glass_permission = "SSO Connector Write"
  break_glass_groups     = [for group in data.cloudflare_account_api_token_permission_groups_list.break_glass.result : group.id if group.name == local.break_glass_permission]
}

data "cloudflare_account_api_token_permission_groups_list" "break_glass" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = urlencode(local.break_glass_permission)
}

# The block does nothing once the plan has imported the token; a simulated
# provider cannot import, so the tests set the list empty.
import {
  for_each = var.adopted_tokens
  to       = cloudflare_account_token.break_glass
  id       = "${local.account_id}/${each.value}"
}

resource "cloudflare_account_token" "break_glass" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = "sso-break-glass"

  policies = [{
    effect            = "allow"
    permission_groups = [for id in local.break_glass_groups : { id = id }]
    resources         = jsonencode({ "com.cloudflare.api.account.${local.account_id}" = "*" })
  }]

  # The value is computed and shown once, when a token is made: no read
  # returns it, so the code never holds it, and it is not declared, so nothing
  # is left to ignore. A token that is gone is not remade by the code: that
  # would print a value into a state, which the way back must never do; the
  # founder makes a new one (docs/runbooks/dashboard-sign-in.md).
  lifecycle {
    prevent_destroy = true

    # The token holds the one permission: a name the platform no longer lists
    # would declare a token that cannot turn the connector off.
    precondition {
      condition     = length(local.break_glass_groups) == 1
      error_message = "The platform lists no single permission named \"${local.break_glass_permission}\": the way back into the dashboard would hold nothing."
    }
  }
}
