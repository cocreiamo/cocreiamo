# Verifications of what the status pages have on the platforms. They plan
# the unit against simulated providers: no credential, nothing touched.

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
  hostnames = {
    plain-example-www = "example.org"
  }
  zones = {
    "example.org" = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
  }
}

run "test_R46_status_pages_without_a_repository_each" {
  command = plan

  assert {
    condition     = [for domain in cloudflare_workers_custom_domain.page : domain.hostname] == ["status.example.org"]
    error_message = "Each site's page answers at status.<site>."
  }
  assert {
    condition     = alltrue([for domain in cloudflare_workers_custom_domain.page : domain.service == "status"])
    error_message = "Every page is served by the one Worker of the status pages."
  }
  assert {
    condition     = alltrue([for secret in github_actions_environment_secret.worker : secret.repository == "cocreiamo" && secret.environment == "deploy-status"])
    error_message = "The credentials go to the Environment of the deploy in the monorepo alone: no site's repository holds one."
  }
  assert {
    condition     = github_repository_environment_deployment_policy.deploy_from_main.branch_pattern == "main"
    error_message = "Only the main branch enters the Environment of the deploy."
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

run "exactly_two_credentials_go_to_the_repository_of_the_worker" {
  command = plan

  assert {
    condition     = toset(keys(github_actions_environment_secret.worker)) == toset(["CLOUDFLARE_ACCOUNT_ID", "CLOUDFLARE_API_TOKEN"])
    error_message = "The Environment of the Worker holds the account and the deploy token, nothing else."
  }
  assert {
    condition     = github_repository_environment.deploy.deployment_branch_policy[0].custom_branch_policies && !github_repository_environment.deploy.deployment_branch_policy[0].protected_branches && github_repository_environment_deployment_policy.deploy_from_main.branch_pattern == "main"
    error_message = "Only the default branch enters the Environment that holds the deploy token."
  }
}

run "a_page_of_a_site_under_a_subdomain_is_served_in_the_zone_that_holds_it" {
  command = plan

  variables {
    hostnames = {
      plain-example-www = "example.org"
      roadmap           = "roadmap.example.org"
    }
  }

  assert {
    condition     = cloudflare_workers_custom_domain.page["roadmap"].zone_id == "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb" && cloudflare_workers_custom_domain.page["roadmap"].hostname == "status.roadmap.example.org"
    error_message = "A site under a subdomain is served in the zone of its parent name."
  }
}

run "a_site_that_is_in_no_zone_of_the_dns_unit_is_refused" {
  command = plan

  variables {
    hostnames = {
      stranger = "elsewhere.test"
    }
  }

  expect_failures = [var.zones]
}
