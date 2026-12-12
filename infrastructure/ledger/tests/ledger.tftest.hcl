# Verifications of the metering ledger. They plan the unit against simulated
# providers: no credential, nothing touched.

mock_provider "cloudflare" {}
mock_provider "cloudflare" {
  alias = "tokens"

  mock_data "cloudflare_account_api_token_permission_groups_list" {
    defaults = {
      result = [
        { id = "11111111111111111111111111111111", name = "Workers R2 Storage Bucket Item Write", category = "", is_selectable = true, scopes = [] },
        { id = "22222222222222222222222222222222", name = "Account Analytics Read", category = "", is_selectable = true, scopes = [] },
      ]
    }
  }
}
mock_provider "github" {}

variables {
  contract_file = "../modules/platform-contract/tests/filled.json"
}

run "every_object_of_the_ledger_is_locked_without_end" {
  command = plan

  assert {
    condition = (
      length(cloudflare_r2_bucket_lock.ledger.rules) == 1 &&
      cloudflare_r2_bucket_lock.ledger.rules[0].enabled &&
      cloudflare_r2_bucket_lock.ledger.rules[0].prefix == "" &&
      cloudflare_r2_bucket_lock.ledger.rules[0].condition.type == "Indefinite"
    )
    error_message = "One enabled rule, on every object, without end, keeps every record of the ledger from being replaced or deleted."
  }
}

run "the_token_of_the_workflow_holds_the_objects_of_the_ledger_alone" {
  command = plan

  assert {
    condition = (
      length(cloudflare_account_token.ledger.policies) == 1 &&
      keys(jsondecode(cloudflare_account_token.ledger.policies[0].resources)) == ["com.cloudflare.edge.r2.bucket.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa_default_cocreiamo-ledger"] &&
      [for group in cloudflare_account_token.ledger.policies[0].permission_groups : group.id] == ["11111111111111111111111111111111"]
    )
    error_message = "The token of the workflow writes the objects of the ledger and holds no other permission, so it cannot change the lock."
  }
  assert {
    condition     = [for group in cloudflare_account_token.analytics.policies[0].permission_groups : group.id] == ["22222222222222222222222222222222"]
    error_message = "The token of the sources only reads the analytics."
  }
}

run "the_credentials_land_in_an_environment_only_main_enters" {
  command = plan

  assert {
    condition     = github_repository_environment_deployment_policy.main.branch_pattern == "main"
    error_message = "The Environment of the ledger admits the main branch alone."
  }
  assert {
    condition     = toset(keys(github_actions_environment_secret.ledger)) == toset(["R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY", "CLOUDFLARE_ANALYTICS_TOKEN"])
    error_message = "The Environment holds the four secrets the workflow reads, by the names of the facts."
  }
}
