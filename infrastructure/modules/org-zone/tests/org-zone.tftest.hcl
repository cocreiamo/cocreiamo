# What the module of an organization must hold, planned against a simulated
# provider: no credential, nothing touched.

mock_provider "cloudflare" {}

variables {
  account_id = "11111111111111111111111111111111"
  zone       = { name = "example.org" }
  hostnames = {
    apex = { name = "example.org", type = "CNAME", content = "sites.example.net" }
    www  = { name = "www.example.org", type = "CNAME", content = "sites.example.net" }
  }
  site_buckets = {
    main = { name = "site-example-main" }
  }
}

run "an_organization_holds_its_zone_its_hostnames_and_its_buckets" {
  command = plan

  assert {
    condition     = length(cloudflare_dns_record.this) == 2 && length(cloudflare_r2_bucket.site) == 1
    error_message = "Each hostname is a record and each project a bucket."
  }
}

run "a_hostname_outside_the_zone_is_refused" {
  command = plan

  variables {
    hostnames = {
      other = { name = "example.net", type = "CNAME", content = "sites.example.net" }
    }
  }

  expect_failures = [var.hostnames]
}

run "an_account_that_is_not_an_identifier_is_refused" {
  command = plan

  variables {
    account_id = "not-an-account"
  }

  expect_failures = [var.account_id]
}
