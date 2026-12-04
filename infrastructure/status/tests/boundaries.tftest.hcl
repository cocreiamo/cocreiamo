# The boundary between this unit and the repository of the Worker: a
# credential enters the Environment of the deploy only when the Environment
# admits the main branch alone (the preconditions, the postcondition and the
# check of status.tf). They plan the unit against simulated providers.

mock_provider "cloudflare" {}
mock_provider "cloudflare" {
  alias = "tokens"

  mock_data "cloudflare_account_api_token_permission_groups_list" {
    defaults = {
      result = [
        { id = "11111111111111111111111111111111", name = "D1 Write", category = "", is_selectable = true, scopes = [] },
        { id = "22222222222222222222222222222222", name = "Workers Scripts Write", category = "", is_selectable = true, scopes = [] },
        { id = "33333333333333333333333333333333", name = "Queues Write", category = "", is_selectable = true, scopes = [] },
        { id = "44444444444444444444444444444444", name = "Account Settings Read", category = "", is_selectable = true, scopes = [] },
      ]
    }
  }
}
mock_provider "github" {}

variables {
  account_id = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  zones      = {}
}

run "the_credentials_enter_an_environment_that_admits_main_only" {
  command = plan

  assert {
    condition     = github_repository_environment_deployment_policy.deploy_from_main.branch_pattern == "main"
    error_message = "The deploy Environment admits the main branch."
  }
  assert {
    condition     = !github_repository_environment.deploy.deployment_branch_policy[0].protected_branches && github_repository_environment.deploy.deployment_branch_policy[0].custom_branch_policies
    error_message = "Only the branches the policy lists enter the deploy Environment."
  }
}
