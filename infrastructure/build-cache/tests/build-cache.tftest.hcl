# Verifications of what the build cache holds on the platforms. They plan
# the unit against simulated providers: no credential, nothing touched.

mock_provider "cloudflare" {}
mock_provider "cloudflare" {
  alias = "tokens"

  mock_data "cloudflare_account_api_token_permission_groups_list" {
    defaults = {
      result = [
        { id = "11111111111111111111111111111111", name = "Workers R2 Storage Bucket Item Write", category = "", is_selectable = true, scopes = [] },
        { id = "22222222222222222222222222222222", name = "Workers Scripts Write", category = "", is_selectable = true, scopes = [] },
        { id = "44444444444444444444444444444444", name = "Account Settings Read", category = "", is_selectable = true, scopes = [] },
        { id = "55555555555555555555555555555555", name = "Workers R2 Storage Read", category = "", is_selectable = true, scopes = [] },
      ]
    }
  }
}
mock_provider "github" {}

variables {
  contract_file        = "../modules/platform-contract/tests/filled.json"
  hostname             = "cache.example.org"
  credentials_hostname = "cache-credentials.example.org"
  zones = {
    "example.org" = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
  }
}

run "test_R44_build_cache_written_only_with_short_credentials" {
  command = plan

  assert {
    condition     = length(cloudflare_account_token.parent.policies) == 1 && keys(jsondecode(cloudflare_account_token.parent.policies[0].resources)) == ["com.cloudflare.edge.r2.bucket.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa_default_build-cache"]
    error_message = "The token the Worker holds names the bucket of the cache and nothing else."
  }
  assert {
    condition     = [for group in cloudflare_account_token.parent.policies[0].permission_groups : group.id] == ["11111111111111111111111111111111"]
    error_message = "The token the Worker holds reads and writes objects and holds no other permission."
  }
  assert {
    condition = alltrue([
      for policy in cloudflare_account_token.deploy.policies :
      !contains([for group in policy.permission_groups : group.id], "11111111111111111111111111111111")
    ])
    error_message = "The token that deploys the Worker writes no object of a bucket."
  }
  assert {
    condition     = toset([for group in cloudflare_account_token.deploy.policies[0].permission_groups : group.id]) == toset(["22222222222222222222222222222222", "44444444444444444444444444444444", "55555555555555555555555555555555"])
    error_message = "The token that deploys the Worker holds the Worker, the account settings and the read of the bucket it binds, nothing else."
  }
  assert {
    condition     = alltrue([for secret in github_actions_environment_secret.worker : secret.repository == "cocreiamo" && secret.environment == "deploy-build-cache"])
    error_message = "Every credential goes to the Environment of the deploy in the monorepo, none to a product's."
  }
  assert {
    condition     = github_repository_environment_deployment_policy.deploy_from_main.branch_pattern == "main"
    error_message = "Only the main branch enters the Environment of the deploy."
  }
}

run "what_a_build_stored_is_removed_by_age_and_the_mirror_never" {
  command = plan

  assert {
    condition = {
      for rule in cloudflare_r2_bucket_lifecycle.cache.rules : rule.conditions.prefix => rule.delete_objects_transition.condition.max_age
      if rule.delete_objects_transition != null
    } == { "ac/" = 604800, "cas/" = 1209600 }
    error_message = "Records of actions are removed after seven days, files after fourteen, and nothing else is removed."
  }
}

run "a_rule_of_age_on_the_mirror_is_refused" {
  command = plan

  variables {
    days = { "mirror/" = 30 }
  }

  expect_failures = [var.days]
}

run "test_a_site_or_a_cache_is_answered_only_at_a_name_of_a_zone_we_hold" {
  command = plan

  variables {
    hostname = "cache.elsewhere.example"
  }

  expect_failures = [var.zones]
}

run "the_worker_answers_at_another_name_than_the_bucket" {
  command = plan

  assert {
    condition     = cloudflare_workers_custom_domain.credentials.hostname != cloudflare_r2_custom_domain.cache.domain && cloudflare_workers_custom_domain.credentials.service == "build-cache"
    error_message = "Reading the bucket never passes through the Worker."
  }
}
