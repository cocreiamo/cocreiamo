# Verifications of what the redirects must hold. They plan the unit against
# a simulated provider: no credential, nothing touched.

mock_provider "cloudflare" {}

variables {
  zones = {
    plain-example-0 = "11111111111111111111111111111111"
  }
  redirects = {
    plain-example-0 = {
      id   = "22222222222222222222222222222222"
      name = "default"
      rules = [{
        ref                   = "www"
        description           = "www to the bare name"
        enabled               = true
        expression            = "(http.host eq \"www.example.org\")"
        target                = "concat(\"https://example.org\", http.request.uri.path)"
        status_code           = 301
        preserve_query_string = true
      }]
    }
  }
}

run "every_rule_is_a_redirect" {
  command = plan

  assert {
    condition     = alltrue([for rule in cloudflare_ruleset.redirects["plain-example-0"].rules : rule.action == "redirect"])
    error_message = "This unit describes redirects and nothing else."
  }
}

run "a_status_that_is_not_a_redirect_is_refused" {
  command = plan

  variables {
    redirects = {
      plain-example-0 = {
        id   = "22222222222222222222222222222222"
        name = "default"
        rules = [{
          ref                   = "www"
          description           = "wrong"
          enabled               = true
          expression            = "true"
          target                = "\"https://example.org\""
          status_code           = 200
          preserve_query_string = false
        }]
      }
    }
  }

  expect_failures = [var.redirects]
}
