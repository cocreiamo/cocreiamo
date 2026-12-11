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

mock_provider "google" {
  mock_data "google_secret_manager_secret_version" {
    defaults = {
      secret_data = "{\"web\":{\"client_id\":\"an-id.apps.googleusercontent.com\",\"client_secret\":\"built-at-run-time\"}}"
    }
  }
}

variables {
  contract_file = "../modules/platform-contract/tests/filled.json"
}

run "the_identity_provider_is_the_workspace_of_the_company_domain" {
  command = plan

  assert {
    condition     = cloudflare_zero_trust_access_identity_provider.workspace.type == "google-apps" && cloudflare_zero_trust_access_identity_provider.workspace.config.apps_domain == "cocreiamo.com"
    error_message = "The identity provider of the dashboard is the Google Workspace of the company domain."
  }
  assert {
    condition     = cloudflare_zero_trust_access_identity_provider.workspace.config.client_id == "an-id.apps.googleusercontent.com"
    error_message = "The client of the Google sign-in comes from the secret the pipeline reads, never from the code."
  }
}

run "the_connector_covers_the_company_domain_and_is_off_until_turned_on" {
  command = plan

  assert {
    condition     = cloudflare_sso_connector.workspace.email_domain == cloudflare_zero_trust_access_identity_provider.workspace.config.apps_domain
    error_message = "The connector covers the domain of the Workspace, and no other."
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
