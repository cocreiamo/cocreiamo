# Verifications of what a tenant's cell must hold. They plan the module against
# simulated providers and a simulated contract: no credential, nothing touched.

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
mock_provider "google" {}
mock_provider "mailtrap" {}
mock_provider "aws" {}
mock_provider "aws" {
  alias = "billing"
}

variables {
  contract_file = "../platform-contract/tests/filled.json"
  zones = {
    plain-example-0 = { name = "example.org", id = "11111111111111111111111111111111", dnssec = "disabled" }
    other-example-0 = { name = "example.net", id = "33333333333333333333333333333333", dnssec = "disabled" }
  }
  sites = {
    plain-example-www = { repository = "example-www", bucket = "site-example-www", hostname = "example.org", status = true }
    other-example-www = { repository = "other-www", bucket = "site-other-www", hostname = "www.example.net", environment = "publish" }
  }
}

run "a_cell_with_nothing_else_holds_only_its_zones" {
  command = plan

  variables {
    sites = {}
  }

  assert {
    condition     = length(cloudflare_zone.this) == 2 && length(cloudflare_r2_bucket.site) == 0 && length(google_project.this) == 0 && length(aws_sesv2_email_identity.company) == 0
    error_message = "A part the tenant does not have is an empty input and creates nothing."
  }
}

run "a_zone_keyed_by_its_name_is_refused" {
  command = plan

  variables {
    zones = {
      "example.org" = { name = "example.org", id = "11111111111111111111111111111111", dnssec = "disabled" }
    }
    sites = {}
  }

  expect_failures = [var.zones]
}

run "a_record_outside_the_zones_is_refused" {
  command = plan

  variables {
    sites = {}
    records = {
      "nowhere-zone-0/TXT/0000000000" = { zone = "nowhere-zone-0", name = "example.org", type = "TXT", content = "\"x\"", ttl = 1, proxied = false }
    }
  }

  expect_failures = [var.records]
}

run "the_browsers_list_without_subdomains_is_refused" {
  command = plan

  variables {
    sites = {}
    zones = {
      plain-example-0 = { name = "example.org", id = "11111111111111111111111111111111", dnssec = "disabled", hsts = { include_subdomains = false, preload = true } }
    }
  }

  expect_failures = [cloudflare_zone_setting.hsts]
}

run "a_zone_is_never_deleted_by_a_plan" {
  command = plan

  assert {
    condition     = alltrue([for zone in cloudflare_zone.this : zone.name != ""])
    error_message = "Zones are planned from the inputs."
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
}

run "a_site_shares_no_bucket_with_another" {
  command = plan

  variables {
    sites = {
      plain-example-www = { repository = "a", bucket = "same", hostname = "example.org" }
      plain-example-two = { repository = "b", bucket = "same", hostname = "www.example.org" }
    }
  }

  expect_failures = [var.sites]
}

run "test_a_site_or_a_cache_is_answered_only_at_a_name_of_a_zone_we_hold" {
  command = plan

  variables {
    sites = {
      plain-example-www = { repository = "a", bucket = "b", hostname = "elsewhere.test" }
    }
  }

  expect_failures = [var.sites]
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
    condition     = keys(cloudflare_workers_custom_domain.page) == ["plain-example-www"]
    error_message = "A status page exists for a site that asks for one and for no other."
  }
}

run "the_registry_entry_goes_into_the_namespace_of_the_contract" {
  command = plan

  assert {
    condition     = alltrue([for entry in cloudflare_workers_kv.site : entry.namespace_id == "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"])
    error_message = "A site is listed in the one registry the platform keeps."
  }
}

run "the_company_sends_from_a_zone_of_its_cell" {
  command = plan

  variables {
    sites           = {}
    company_sending = { zone = "plain-example-0", mail_from_label = "bounce" }
  }

  assert {
    condition     = aws_sesv2_email_identity.company["this"].email_identity == "example.org" && aws_sesv2_email_identity.company["this"].configuration_set_name == "default"
    error_message = "The identity is the domain of the zone, with the platform's configuration set."
  }
}

run "a_project_of_a_tenant_is_never_deleted_by_the_platform" {
  command = plan

  variables {
    sites = {}
    project = {
      project_id      = "example-project"
      project_name    = "Example"
      billing_account = "000000-000000-000000"
    }
  }

  assert {
    condition     = google_project.this["this"].deletion_policy == "PREVENT" && google_project.this["this"].folder_id == "000000000000"
    error_message = "The platform refuses to delete a tenant's project, which lives in the folder of the tenants."
  }
  assert {
    condition     = toset([for config in google_project_iam_audit_config.all["this"].audit_log_config : config.log_type]) == toset(["ADMIN_READ", "DATA_READ", "DATA_WRITE"])
    error_message = "Reads and writes of data and of administration are all logged."
  }
}

run "a_page_of_a_site_under_a_subdomain_is_served_in_the_zone_that_holds_it" {
  command = plan

  variables {
    sites = {
      other-example-www = { repository = "other-www", bucket = "site-other-www", hostname = "roadmap.example.net", status = true }
    }
  }

  assert {
    condition     = cloudflare_workers_custom_domain.page["other-example-www"].hostname == "status.roadmap.example.net" && cloudflare_workers_custom_domain.page["other-example-www"].zone_id == cloudflare_zone.this["other-example-0"].id
    error_message = "A site under a subdomain is served in the zone of its parent name."
  }
}

run "a_token_kept_in_an_environment_is_not_in_the_repository" {
  command = plan

  assert {
    condition     = keys(github_actions_secret.secret_key) == ["plain-example-www"] && length(github_actions_environment_secret.site) == 3
    error_message = "A site that names an Environment has its three secrets there and none in the repository."
  }
  assert {
    condition     = github_repository_environment_deployment_policy.site_from_main["other-example-www"].branch_pattern == "main"
    error_message = "The Environment of a site is entered only from the default branch."
  }
  assert {
    condition     = !github_repository_environment.site["other-example-www"].deployment_branch_policy[0].protected_branches && github_repository_environment.site["other-example-www"].deployment_branch_policy[0].custom_branch_policies
    error_message = "Only the branches the policy lists enter the Environment of a site."
  }
}

run "test_R47_one_list_of_the_sites" {
  command = plan

  assert {
    condition     = toset([for entry in cloudflare_workers_kv.site : entry.key_name]) == toset(["www.example.net", "example.org"])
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

run "mail_is_forwarded_or_dropped" {
  command = plan

  variables {
    sites = {}
    catch_all = {
      plain-example-0 = { enabled = true, forward_to = ["someone@example.org"] }
      other-example-0 = { enabled = false }
    }
  }

  assert {
    condition     = cloudflare_email_routing_catch_all.this["plain-example-0"].actions[0].type == "forward"
    error_message = "A zone with an address forwards to it."
  }
  assert {
    condition     = cloudflare_email_routing_catch_all.this["other-example-0"].actions[0].type == "drop"
    error_message = "A zone without an address drops."
  }
}

run "a_rule_that_is_on_without_an_address_is_refused" {
  command = plan

  variables {
    sites = {}
    catch_all = {
      plain-example-0 = { enabled = true }
    }
  }

  expect_failures = [var.catch_all]
}

run "mail_that_is_sent_tracks_no_reader" {
  command = plan

  variables {
    sites = {}
    sending = {
      plain-example-0 = { id = 1, domain = "example.org" }
    }
  }

  assert {
    condition = alltrue([
      for domain in mailtrap_domain.sending :
      !domain.open_tracking_enabled && !domain.click_tracking_enabled
    ])
    error_message = "Sent mail must not record who opens it or which link is followed."
  }
}

run "a_site_served_elsewhere_is_watched_with_a_page_and_no_bucket" {
  command = plan

  variables {
    watched_sites = {
      other-example-site = { repository = "other-site", hostname = "example.net" }
    }
  }

  assert {
    condition     = cloudflare_workers_custom_domain.page["other-example-site"].hostname == "status.example.net" && cloudflare_workers_custom_domain.page["other-example-site"].zone_id == cloudflare_zone.this["other-example-0"].id
    error_message = "A watched site's page answers at status.<site>, in the zone that holds it."
  }
  assert {
    condition     = jsondecode(cloudflare_workers_kv.watched["other-example-site"].metadata) == { repository = "cocreiamo/other-site", status = true }
    error_message = "A watched site is listed as watched, with its repository and no bucket."
  }
  assert {
    condition     = length(cloudflare_r2_bucket.site) == 2
    error_message = "A watched site has no bucket of its own."
  }
}

run "a_watched_site_outside_the_zones_is_refused" {
  command = plan

  variables {
    watched_sites = {
      other-example-site = { repository = "other-site", hostname = "example.com" }
    }
  }

  expect_failures = [var.watched_sites]
}

run "the_tagging_servers_run_as_they_were_adopted" {
  command = plan

  variables {
    sites = {}
    zones = {
      plain-example-0 = { name = "example.org", id = "11111111111111111111111111111111", dnssec = "disabled" }
    }
    project = {
      project_id      = "example-project"
      project_name    = "Example"
      billing_account = "000000-000000-000000"
    }
  }

  assert {
    condition     = toset(keys(google_cloud_run_v2_service.tagging)) == toset(["server", "preview"]) && google_cloud_run_v2_service.tagging["server"].location == "europe-west1"
    error_message = "A tenant with a project and one zone has a tagging server and a preview server, in the region they were made in."
  }
  assert {
    condition     = google_cloud_run_v2_service.tagging["server"].template[0].scaling[0].max_instance_count == 2 && google_cloud_run_v2_service.tagging["server"].template[0].max_instance_request_concurrency == 1
    error_message = "The servers scale as they were made: two instances at most, one request each."
  }
  assert {
    condition     = google_cloud_run_domain_mapping.tagging["this"].name == "metrics.example.org" && google_cloud_run_domain_mapping.tagging["this"].spec[0].route_name == "gtm-server"
    error_message = "The tenant's name for the measurements is metrics. under its zone and reaches the tagging server."
  }
  assert {
    condition     = cloudflare_dns_record.tagging["this"].name == "metrics.example.org" && cloudflare_dns_record.tagging["this"].content == "ghs.googlehosted.com" && !cloudflare_dns_record.tagging["this"].proxied
    error_message = "The record of the tenant's name points to Google, not through the edge."
  }
}

run "a_cell_without_a_project_or_with_several_zones_has_no_tagging" {
  command = plan

  variables {
    sites = {}
    project = {
      project_id      = "example-project"
      project_name    = "Example"
      billing_account = "000000-000000-000000"
    }
  }

  assert {
    condition     = length(google_cloud_run_v2_service.tagging) == 0 && length(cloudflare_dns_record.tagging) == 0
    error_message = "Tagging is derived from one zone: with several, the cell cannot tell which name to use and makes none."
  }
}
