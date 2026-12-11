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

variables {
  contract_file              = "../modules/platform-contract/tests/filled.json"
  adopted_identity_providers = []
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
  command = apply

  assert {
    condition     = cloudflare_dns_record.sso_verification.type == "TXT" && cloudflare_dns_record.sso_verification.name == "cocreiamo.com" && cloudflare_dns_record.sso_verification.content == "\"cloudflare_dashboard_sso=111111111\""
    error_message = "The record at the apex of the domain holds the whole verification code, prefix included."
  }
}
