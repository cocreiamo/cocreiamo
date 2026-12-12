# Verifications of the sign-in to the dashboard of the edge platform. They plan
# the unit against simulated providers: no credential, nothing touched.

mock_provider "cloudflare" {
  mock_resource "cloudflare_sso_connector" {
    defaults = {
      verification = {
        code   = "cloudflare_dashboard_sso=111111111"
        status = "pending"
      }
    }
  }
  mock_data "cloudflare_zone" {
    defaults = {
      zone_id = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
    }
  }
}
mock_provider "cloudflare" {
  alias = "tokens"

  mock_data "cloudflare_account_api_token_permission_groups_list" {
    defaults = {
      result = [
        { id = "55555555555555555555555555555555", name = "SSO Connector Write", category = "", is_selectable = true, scopes = [] },
      ]
    }
  }
}

variables {
  contract_file              = "../modules/platform-contract/tests/filled.json"
  adopted_identity_providers = []
  adopted_tokens             = []
}

run "the_identity_provider_is_the_google_sign_in_and_holds_no_credential" {
  command = plan

  assert {
    condition     = cloudflare_zero_trust_access_identity_provider.workspace.type == "google" && cloudflare_zero_trust_access_identity_provider.workspace.name == "Google (cocreiamo.com)" && cloudflare_zero_trust_access_identity_provider.workspace.config.pkce_enabled
    error_message = "The identity provider is the Google sign-in the dashboard already has, with PKCE."
  }
  assert {
    condition     = cloudflare_zero_trust_access_identity_provider.workspace.config.client_id == null && cloudflare_zero_trust_access_identity_provider.workspace.config.client_secret == null
    error_message = "The code holds no client of the Google sign-in: the plan reads no credential."
  }
}

run "the_connector_covers_the_company_domain_and_is_off_until_turned_on" {
  command = plan

  assert {
    condition     = cloudflare_sso_connector.workspace.email_domain == "cocreiamo.com"
    error_message = "The connector covers the company domain, and no other."
  }
  assert {
    condition     = cloudflare_sso_connector.workspace.enabled == false && cloudflare_sso_connector.workspace.begin_verification
    error_message = "The connector begins the verification of the domain and refuses no sign-in until it is turned on."
  }
}

run "the_connector_turned_on_refuses_password_sign_in" {
  command = plan

  variables {
    enforced = true
  }

  assert {
    condition     = cloudflare_sso_connector.workspace.enabled
    error_message = "Turned on, the connector is enabled."
  }
}

run "the_domain_is_verified_by_the_code_the_connector_gives" {
  command = plan

  override_resource {
    target = cloudflare_sso_connector.workspace
    values = {
      verification = {
        code   = "cloudflare_dashboard_sso=111111111"
        status = "pending"
      }
    }
  }

  assert {
    condition     = cloudflare_dns_record.sso_verification.type == "TXT" && cloudflare_dns_record.sso_verification.name == "cocreiamo.com" && cloudflare_dns_record.sso_verification.content == "\"cloudflare_dashboard_sso=111111111\""
    error_message = "The record at the apex of the domain holds the whole verification code, prefix included."
  }
}

run "test_the_way_back_into_the_dashboard_exists_and_is_declared" {
  command = plan

  assert {
    condition     = cloudflare_account_token.break_glass.name == "sso-break-glass" && length(cloudflare_account_token.break_glass.policies) == 1 && cloudflare_account_token.break_glass.policies[0].effect == "allow"
    error_message = "The token that turns the single sign-on off is declared by the name it was made with."
  }
  assert {
    condition     = [for group in cloudflare_account_token.break_glass.policies[0].permission_groups : group.id] == ["55555555555555555555555555555555"] && jsondecode(cloudflare_account_token.break_glass.policies[0].resources) == { "com.cloudflare.api.account.${module.contract.account_id}" = "*" }
    error_message = "The token holds the one permission SSO Connector Write, on the account and nothing else."
  }
  assert {
    condition     = cloudflare_account_token.break_glass.expires_on == null && cloudflare_account_token.break_glass.condition == null
    error_message = "The token has no end date and no address filter."
  }
}

run "test_the_way_back_into_the_dashboard_exists_and_is_declared_detects_violation" {
  command = plan

  override_data {
    target = data.cloudflare_account_api_token_permission_groups_list.break_glass
    values = {
      result = []
    }
  }

  expect_failures = [cloudflare_account_token.break_glass]
}
