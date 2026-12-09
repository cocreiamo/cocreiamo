# Verifications of the storage of the nightly backups. They plan the unit
# against simulated providers: no credential, nothing touched.

mock_provider "cloudflare" {}
mock_provider "cloudflare" {
  alias = "tokens"

  mock_data "cloudflare_account_api_token_permission_groups_list" {
    defaults = {
      result = [
        { id = "11111111111111111111111111111111", name = "Workers R2 Storage Bucket Item Write", category = "", is_selectable = true, scopes = [] },
      ]
    }
  }
}
mock_provider "github" {}

variables {
  contract_file = "../modules/platform-contract/tests/filled.json"
  buckets = {
    github = "backup-github"
    sites  = "backup-sites"
  }
}

run "each_backup_token_reaches_its_own_bucket_alone" {
  command = plan

  assert {
    condition = alltrue([
      for key, name in { github = "backup-github", sites = "backup-sites" } :
      length(cloudflare_account_token.backup[key].policies) == 1 &&
      keys(jsondecode(cloudflare_account_token.backup[key].policies[0].resources)) == ["com.cloudflare.edge.r2.bucket.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa_default_${name}"]
    ])
    error_message = "Each token names the bucket of its own backup and nothing else."
  }
  assert {
    condition = alltrue([
      for token in cloudflare_account_token.backup :
      [for group in token.policies[0].permission_groups : group.id] == ["11111111111111111111111111111111"]
    ])
    error_message = "Each token writes objects and holds no other permission."
  }
}

run "every_credential_lands_in_the_environment_of_its_repository" {
  command = plan

  assert {
    condition = alltrue([
      for secret in github_actions_environment_secret.backup :
      (secret.repository == "cocreiamo" && secret.environment == "backup") ||
      (secret.repository == "cocreiamo-private" && secret.environment == "sites-backup")
    ]) && length(github_actions_environment_secret.backup) == 6
    error_message = "Three secrets go to each Environment, in the repository that writes the bucket."
  }
  assert {
    condition     = github_actions_environment_variable.bucket["github"].value == "backup-github" && github_actions_environment_variable.bucket["sites"].value == "backup-sites"
    error_message = "Each Environment names its own bucket."
  }
  assert {
    condition     = github_actions_environment_variable.app.repository == "cocreiamo" && github_actions_environment_variable.app.environment == "backup"
    error_message = "The App identifier goes to the Environment of the organization's backup only."
  }
  assert {
    condition = (
      length(github_actions_variable.age_recipient) == 2 &&
      alltrue([for v in github_actions_variable.age_recipient : v.variable_name == "BACKUP_AGE_RECIPIENT" && startswith(v.value, "age1")])
    )
    error_message = "Both repositories that write backups hold the public age recipient, and nothing else under that name."
  }
}

run "only_the_main_branch_enters_a_backup_environment" {
  command = plan

  assert {
    condition = alltrue([
      for policy in github_repository_environment_deployment_policy.main : policy.branch_pattern == "main"
      ]) && alltrue([
      for environment in github_repository_environment.backup :
      environment.deployment_branch_policy[0].custom_branch_policies && !environment.deployment_branch_policy[0].protected_branches
    ])
    error_message = "Only the main branch enters an Environment of a backup."
  }
}

run "a_backup_is_removed_by_age_and_an_abandoned_upload_after_a_day" {
  command = plan

  assert {
    condition = alltrue([
      for lifecycle in cloudflare_r2_bucket_lifecycle.backup :
      lifecycle.rules[0].delete_objects_transition.condition.max_age == 30 * 86400 &&
      lifecycle.rules[0].abort_multipart_uploads_transition.condition.max_age == 86400
    ])
    error_message = "A backup is removed after thirty days and an upload never completed after one."
  }
}

run "the_two_backups_never_share_a_bucket" {
  command = plan

  variables {
    buckets = {
      github = "same"
      sites  = "same"
    }
  }

  expect_failures = [var.buckets]
}
