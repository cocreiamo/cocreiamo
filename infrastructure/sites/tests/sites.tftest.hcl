# Verifications of what a site has on the platforms. They plan the unit
# against simulated providers: no credential, nothing touched.

mock_provider "cloudflare" {}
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
  account_id = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  sites = {
    plain-example-www = { repository = "example-www", bucket = "site-example-www", hostname = "example.org" }
    other-example-www = { repository = "other-www", bucket = "site-other-www", hostname = "example.net" }
  }
  zones = {
    "example.org" = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
    "example.net" = "cccccccccccccccccccccccccccccccc"
  }
}

run "test_R43_site_token_reaches_its_bucket_alone" {
  command = plan

  assert {
    condition = alltrue([
      for key, token in cloudflare_account_token.publish :
      length(token.policies) == 1 &&
      keys(jsondecode(token.policies[0].resources)) == ["com.cloudflare.edge.r2.bucket.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa_default_${var.sites[key].bucket}"]
    ])
    error_message = "The token of a site names the bucket of that site and nothing else."
  }
  assert {
    condition = alltrue([
      for token in cloudflare_account_token.publish :
      [for group in token.policies[0].permission_groups : group.id] == ["11111111111111111111111111111111"]
    ])
    error_message = "The token of a site reads and writes the objects of a bucket and holds no other permission."
  }
  assert {
    condition     = alltrue([for key, secret in github_actions_secret.access_key : secret.repository == var.sites[key].repository])
    error_message = "The token of a site goes to the repository of that site."
  }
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
    error_message = "Only the main branch enters the Environment of the deploy."
  }
}

run "two_sites_never_share_a_bucket" {
  command = plan

  variables {
    sites = {
      plain-example-www = { repository = "example-www", bucket = "site-shared", hostname = "example.org" }
      other-example-www = { repository = "other-www", bucket = "site-shared", hostname = "example.net" }
    }
  }

  expect_failures = [var.sites]
}

run "a_site_is_never_keyed_by_a_real_name" {
  command = plan

  variables {
    sites = {
      Example = { repository = "example-www", bucket = "site-example-www", hostname = "example.org" }
    }
  }

  expect_failures = [var.sites]
}

run "a_site_answers_at_a_name_of_a_zone_we_hold" {
  command = plan

  assert {
    condition     = alltrue([for key, name in cloudflare_workers_custom_domain.site : name.service == "sites" && name.hostname == var.sites[key].hostname])
    error_message = "The name of a site is attached to the Worker of the sites."
  }
}

run "test_a_site_or_a_cache_is_answered_only_at_a_name_of_a_zone_we_hold" {
  command = plan

  variables {
    sites = {
      plain-example-www = { repository = "example-www", bucket = "site-example-www", hostname = "elsewhere.example" }
    }
  }

  expect_failures = [var.zones]
}

run "a_token_kept_in_an_environment_is_not_in_the_repository" {
  command = plan

  variables {
    sites = {
      plain-example-www = { repository = "example-www", bucket = "site-example-www", hostname = "example.org" }
      other-example-www = { repository = "other", bucket = "site-other-www", hostname = "plan.example.net", environment = "site" }
    }
  }

  assert {
    condition     = keys(github_actions_secret.secret_key) == ["plain-example-www"] && length(github_actions_environment_secret.site) == 3
    error_message = "A site that names an Environment has its three secrets there and none in the repository."
  }
  assert {
    condition     = github_repository_environment_deployment_policy.site_from_main["other-example-www"].branch_pattern == "main"
    error_message = "The Environment of a site is entered only from the default branch."
  }
}

run "test_R47_one_list_of_the_sites" {
  command = plan

  variables {
    sites = {
      plain-example-www = { repository = "example-www", bucket = "site-example-www", hostname = "example.org", status = true }
      other-example-www = { repository = "other-www", bucket = "site-other-www", hostname = "example.net" }
    }
  }

  assert {
    condition     = toset([for entry in cloudflare_workers_kv.site : entry.key_name]) == toset(["example.net", "example.org"])
    error_message = "Every site is in the list, by the name it answers at."
  }
  assert {
    condition     = jsondecode(cloudflare_workers_kv.site["plain-example-www"].value) == { repository = "cocreiamo/example-www", bucket = "site-example-www", binding = "SITE_EXAMPLE_WWW", status = true }
    error_message = "An entry holds the repository, the bucket, the binding the Worker reads it by, and whether the site has a status page."
  }
  assert {
    condition     = jsondecode(cloudflare_workers_kv.site["other-example-www"].value).status == false
    error_message = "A site has no status page unless its input says so."
  }
}
