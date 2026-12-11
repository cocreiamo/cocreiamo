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
        { id = "11111111111111111111111111111111", name = "Workers R2 Storage Bucket Item Write", category = "", is_selectable = true, scopes = [] },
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
run "test_the_platform_contract_matches_the_platform" {
  command = plan

  override_data {
    target = data.cloudflare_workers_kv_namespace.contract
    values = {
      title = "another"
    }
  }

  expect_failures = [data.cloudflare_workers_kv_namespace.contract]
}

# The previews of pull requests (ADR 0002 of services/sites), from the facts
# generated into previews.generated.json.
run "the_preview_token_reaches_the_preview_bucket_alone" {
  command = plan

  assert {
    condition = (
      length(cloudflare_account_token.preview["cocreiamo-www"].policies) == 1 &&
      [for group in cloudflare_account_token.preview["cocreiamo-www"].policies[0].permission_groups : group.id] == ["11111111111111111111111111111111"] &&
      keys(jsondecode(cloudflare_account_token.preview["cocreiamo-www"].policies[0].resources)) == ["com.cloudflare.edge.r2.bucket.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa_default_site-cocreiamo-www-preview"]
    )
    error_message = "The token of the previews writes the objects of the preview bucket and nothing else."
  }
  assert {
    condition = (
      toset([for secret in github_actions_environment_secret.preview : secret.secret_name]) == toset(["R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"]) &&
      alltrue([for secret in github_actions_environment_secret.preview : secret.repository == "cocreiamo" && secret.environment == "preview-cocreiamo-www"]) &&
      github_actions_environment_variable.preview_bucket["cocreiamo-www"].value == "site-cocreiamo-www-preview" &&
      github_repository_environment_deployment_policy.preview_from_main["cocreiamo-www"].branch_pattern == "main" &&
      github_repository_environment.preview["cocreiamo-www"].deployment_branch_policy[0].custom_branch_policies
    )
    error_message = "The preview token and its bucket go to the Environment of the previews, which only the main branch enters."
  }
  assert {
    condition     = jsondecode(cloudflare_workers_kv.preview["cocreiamo-www"].value) == { binding = "SITE_COCREIAMO_WWW_PREVIEW", preview = true, days = 14 }
    error_message = "The entry of the preview host names the preview binding, marks it a preview and states its days."
  }
}

# The companion: previews whose bucket is the live one are refused before a token is made.
run "the_preview_token_reaches_the_preview_bucket_alone_detects_violation" {
  command = plan

  variables {
    previews_file = "tests/previews-on-the-live-bucket.json"
  }

  expect_failures = [cloudflare_account_token.preview]
}

run "a_preview_is_removed_after_fourteen_days" {
  command = plan

  assert {
    condition = (
      cloudflare_r2_bucket_lifecycle.preview["cocreiamo-www"].rules[0].delete_objects_transition.condition.max_age == 14 * 86400 &&
      cloudflare_r2_bucket_lifecycle.preview["cocreiamo-www"].rules[0].abort_multipart_uploads_transition.condition.max_age == 86400
    )
    error_message = "A preview is removed after fourteen days and an upload never completed after one."
  }
}

# The companion: previews kept longer than fourteen days are refused.
run "a_preview_is_removed_after_fourteen_days_detects_violation" {
  command = plan

  variables {
    previews_file = "tests/previews-kept-thirty-days.json"
  }

  expect_failures = [cloudflare_r2_bucket_lifecycle.preview]
}
