# Verifications of what the zones must hold. They plan the unit against a
# simulated provider: no credential, nothing touched.

mock_provider "cloudflare" {}

variables {
  account_id = "00000000000000000000000000000000"
  zones = {
    plain-example-0 = { name = "example.org", id = "11111111111111111111111111111111", dnssec = "disabled" }
  }
  records = {
    "plain-example-0/TXT/0000000000" = {
      zone    = "plain-example-0"
      name    = "example.org"
      type    = "TXT"
      content = "\"v=spf1 -all\""
      ttl     = 1
      proxied = false
      id      = "22222222222222222222222222222222"
    }
  }
}

run "every_record_is_in_a_zone_of_the_unit" {
  command = plan

  assert {
    condition     = length(cloudflare_dns_record.this) == length(var.records)
    error_message = "Every record of the inputs must be described."
  }
}

# Part of R34: a zone is never keyed by the name of a tenant.
run "a_zone_keyed_by_its_name_is_refused" {
  command = plan

  variables {
    zones = {
      "example.org" = { name = "example.org", id = "11111111111111111111111111111111", dnssec = "disabled" }
    }
    records = {}
  }

  expect_failures = [var.zones]
}

run "a_record_outside_the_zones_is_refused" {
  command = plan

  variables {
    records = {
      "other-zone-0/TXT/0000000000" = {
        zone    = "other-zone-0"
        name    = "example.net"
        type    = "TXT"
        content = "\"x\""
        ttl     = 1
        proxied = false
        id      = "22222222222222222222222222222222"
      }
    }
  }

  expect_failures = [var.records]
}

run "a_zone_with_a_site_tells_browsers_to_use_https" {
  command = plan

  variables {
    zones = {
      plain-example-0 = { name = "example.org", id = "11111111111111111111111111111111", dnssec = "disabled", hsts = { include_subdomains = true, preload = false } }
      other-example-0 = { name = "example.net", id = "33333333333333333333333333333333", dnssec = "disabled" }
    }
  }

  assert {
    condition     = keys(cloudflare_zone_setting.hsts) == ["plain-example-0"]
    error_message = "Only a zone that declares it gets the setting."
  }
  assert {
    condition     = cloudflare_zone_setting.hsts["plain-example-0"].value.strict_transport_security.enabled
    error_message = "The setting turns the header on."
  }
}

run "the_browsers_list_without_subdomains_is_refused" {
  command = plan

  variables {
    zones = {
      plain-example-0 = { name = "example.org", id = "11111111111111111111111111111111", dnssec = "disabled", hsts = { include_subdomains = false, preload = true } }
    }
  }

  expect_failures = [cloudflare_zone_setting.hsts]
}

run "a_record_the_code_creates_needs_no_identifier" {
  command = plan

  variables {
    records = {
      "plain-example-0/CNAME/0000000000" = {
        zone    = "plain-example-0"
        name    = "status.example.org"
        type    = "CNAME"
        content = "example.github.io"
        ttl     = 1
        proxied = false
      }
    }
  }

  assert {
    condition     = cloudflare_dns_record.this["plain-example-0/CNAME/0000000000"].content == "example.github.io"
    error_message = "A record with no identifier is described like any other."
  }
}
