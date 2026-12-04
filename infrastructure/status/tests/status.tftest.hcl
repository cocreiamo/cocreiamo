# Verifications of what the status monitor holds. They plan the unit against
# simulated providers: no credential, nothing touched.

mock_provider "cloudflare" {}
mock_provider "cloudflare" {
  alias = "tokens"

  mock_data "cloudflare_account_api_token_permission_groups_list" {
    defaults = {
      result = [
        { id = "22222222222222222222222222222222", name = "Workers Scripts Write", category = "", is_selectable = true, scopes = [] },
        { id = "44444444444444444444444444444444", name = "Account Settings Read", category = "", is_selectable = true, scopes = [] },
        { id = "55555555555555555555555555555555", name = "D1 Write", category = "", is_selectable = true, scopes = [] },
        { id = "66666666666666666666666666666666", name = "Queues Write", category = "", is_selectable = true, scopes = [] },
      ]
    }
  }
}
mock_provider "github" {}

variables {
  contract_file = "../modules/platform-contract/tests/filled.json"
}

run "the_deploy_credentials_go_to_the_environment_of_the_worker_alone" {
  command = plan

  assert {
    condition     = alltrue([for secret in github_actions_environment_secret.worker : secret.repository == "cocreiamo" && secret.environment == "deploy-status"])
    error_message = "The credentials go to the Environment of the deploy in the monorepo alone: no site's repository holds one."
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
    condition     = keys(jsondecode(cloudflare_account_token.deploy.policies[0].resources)) == ["com.cloudflare.api.account.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"] && length(cloudflare_account_token.deploy.policies[0].permission_groups) == 4
    error_message = "The deploy token is scoped to the account and holds the Worker, its database and its queue."
  }
}

run "the_database_and_the_queue_are_the_ones_the_worker_is_deployed_against" {
  command = plan

  assert {
    condition     = cloudflare_d1_database.status.name == "status" && cloudflare_d1_database.status.read_replication.mode == "disabled"
    error_message = "The database is said to have no replication, or every plan shows it changing."
  }
  assert {
    condition     = cloudflare_queue.checks.queue_name == "status-checks"
    error_message = "The Worker's queue has the name its configuration binds."
  }
}
