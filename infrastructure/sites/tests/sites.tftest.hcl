# Verifications of what the platform of the sites holds. They plan the unit
# against simulated providers: no credential, nothing touched.

mock_provider "cloudflare" {
  mock_data "cloudflare_workers_kv_namespace" {
    defaults = {
      title = "sites"
    }
  }
}
mock_provider "cloudflare" {
  alias = "tokens"

  mock_data "cloudflare_account_api_token_permission_groups_list" {
    defaults = {
      result = [
        { id = "22222222222222222222222222222222", name = "Workers Scripts Write", category = "", is_selectable = true, scopes = [] },
        { id = "33333333333333333333333333333333", name = "Workers Routes Write", category = "", is_selectable = true, scopes = [] },
        { id = "44444444444444444444444444444444", name = "Account Settings Read", category = "", is_selectable = true, scopes = [] },
      ]
    }
  }
}
mock_provider "github" {}

variables {
  contract_file = "../modules/platform-contract/tests/filled.json"
}

run "the_token_that_deploys_reaches_no_bucket" {
  command = plan

  assert {
    condition = alltrue([
      for policy in cloudflare_account_token.deploy.policies :
      !contains([for group in policy.permission_groups : group.id], "11111111111111111111111111111111")
    ])
    error_message = "The token that deploys the Worker holds no permission on the objects of a bucket."
  }
  assert {
    condition     = github_actions_environment_secret.deploy_token.repository == "cocreiamo" && github_actions_environment_secret.deploy_token.environment == "deploy-sites"
    error_message = "The token that deploys goes to the Environment of the deploy in the monorepo."
  }
  assert {
    condition     = github_repository_environment_deployment_policy.deploy_from_main.branch_pattern == "main"
    error_message = "Only the default branch enters the Environment that holds the deploy token."
  }
}

run "the_registry_is_the_one_the_contract_names" {
  command = plan

  assert {
    condition     = cloudflare_workers_kv_namespace.registry.title == "sites"
    error_message = "The registry the platform keeps has the title the contract names."
  }
}

# The contract is checked against the platform: a registry that is not the one
# the contract names fails the plan (requirement R-C5).
run "a_registry_that_differs_from_the_contract_fails_the_plan" {
  command = plan

  override_data {
    target = data.cloudflare_workers_kv_namespace.contract
    values = {
      title = "another"
    }
  }

  expect_failures = [data.cloudflare_workers_kv_namespace.contract]
}
