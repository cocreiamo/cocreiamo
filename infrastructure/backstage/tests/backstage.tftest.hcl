# Verifications of what the portal has on the platform. They plan the unit against simulated providers: no
# credential, nothing touched.

mock_provider "cloudflare" {
  mock_data "cloudflare_zero_trust_access_identity_providers" {
    defaults = {
      result = [{ id = "99999999-9999-9999-9999-999999999999", name = "Google", type = "google", config = null, read_only = false, saml_certificate_set = null, saml_certificate_set_id = null, scim_config = null }]
    }
  }
  mock_data "cloudflare_zones" {
    defaults = {
      result = [{ id = "88888888888888888888888888888888", name = "cocreiamo.com", account = null, activated_on = null, cname_suffix = null, created_on = null, development_mode = null, meta = null, modified_on = null, name_servers = null, original_dnshost = null, original_name_servers = null, original_registrar = null, owner = null, paused = null, permissions = null, plan = null, status = null, tenant = null, tenant_unit = null, type = null, vanity_name_servers = null, verification_key = null }]
    }
  }
}
mock_provider "cloudflare" {
  alias = "tokens"

  mock_data "cloudflare_account_api_token_permission_groups_list" {
    defaults = {
      result = [
        { id = "22222222222222222222222222222222", name = "Workers Scripts Write", category = "", is_selectable = true, scopes = [] },
        { id = "44444444444444444444444444444444", name = "Account Settings Read", category = "", is_selectable = true, scopes = [] },
        { id = "77777777777777777777777777777777", name = "Cloudchamber Write", category = "", is_selectable = true, scopes = [] },
      ]
    }
  }
}
mock_provider "github" {}

variables {
  contract_file = "../modules/platform-contract/tests/filled.json"
}

run "the_application_reuses_the_google_sign_in_and_admits_the_company_alone" {
  command = plan

  assert {
    condition     = cloudflare_zero_trust_access_application.backstage.allowed_idps == toset(["99999999-9999-9999-9999-999999999999"]) && cloudflare_zero_trust_access_application.backstage.domain == "backstage.cocreiamo.com"
    error_message = "The application of Backstage admits the existing Google sign-in alone, at the name of the portal."
  }
  assert {
    condition     = cloudflare_zero_trust_access_policy.members.decision == "allow" && one([for rule in cloudflare_zero_trust_access_policy.members.include : rule.email_domain.domain]) == "cocreiamo.com"
    error_message = "The policy admits the members of the company's domain and nobody else."
  }
}

run "the_name_is_the_one_of_the_worker_in_the_zone_of_the_company" {
  command = plan

  assert {
    condition     = cloudflare_workers_custom_domain.backstage.service == "backstage" && cloudflare_workers_custom_domain.backstage.zone_id == "88888888888888888888888888888888"
    error_message = "The name is attached to the Worker of Backstage in the zone of the company."
  }
}

run "the_application_is_refused_when_the_account_has_two_google_sign_ins_detects_violation" {
  command = plan

  override_data {
    target = data.cloudflare_zero_trust_access_identity_providers.this
    values = {
      result = [
        { id = "99999999-9999-9999-9999-999999999999", name = "Google", type = "google", config = null, read_only = false, saml_certificate_set = null, saml_certificate_set_id = null, scim_config = null },
        { id = "99999999-9999-9999-9999-999999999998", name = "Google again", type = "google", config = null, read_only = false, saml_certificate_set = null, saml_certificate_set_id = null, scim_config = null },
      ]
    }
  }

  expect_failures = [cloudflare_zero_trust_access_application.backstage]
}

run "the_deploy_credentials_go_to_the_environment_of_the_worker_alone" {
  command = plan

  assert {
    condition     = alltrue([for secret in github_actions_environment_secret.worker : secret.repository == "cocreiamo" && secret.environment == "deploy-backstage"])
    error_message = "The credentials go to the Environment of the deploy in the monorepo alone."
  }
  assert {
    condition     = toset(keys(github_actions_environment_secret.worker)) == toset(["CLOUDFLARE_ACCOUNT_ID", "CLOUDFLARE_API_TOKEN"])
    error_message = "The Environment of the Worker holds the account and the deploy token, nothing else."
  }
  assert {
    condition     = github_repository_environment.deploy.deployment_branch_policy[0].custom_branch_policies && !github_repository_environment.deploy.deployment_branch_policy[0].protected_branches && github_repository_environment_deployment_policy.deploy_from_main.branch_pattern == "main"
    error_message = "Only the default branch enters the Environment that holds the deploy token."
  }
  assert {
    condition     = keys(jsondecode(cloudflare_account_token.deploy.policies[0].resources)) == ["com.cloudflare.api.account.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"] && length(cloudflare_account_token.deploy.policies[0].permission_groups) == 3
    error_message = "The deploy token is scoped to the account and holds the Worker and its container: no zone, no Access."
  }
}
