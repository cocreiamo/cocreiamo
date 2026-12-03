# Verifications of what the routing of mail must hold. They plan the unit
# against a simulated provider: no credential, nothing touched.

mock_provider "cloudflare" {}
mock_provider "mailtrap" {}
mock_provider "aws" {}
mock_provider "aws" {
  alias = "billing"
}

variables {
  zones = {
    plain-example-0 = "11111111111111111111111111111111"
    other-example-0 = "22222222222222222222222222222222"
  }
  catch_all = {
    plain-example-0 = { enabled = true, forward_to = ["someone@example.org"] }
    other-example-0 = { enabled = false }
  }
  company_sending = {
    zone            = "plain-example-0"
    domain          = "example.org"
    mail_from_label = "bounce"
    account         = "000000000000"
    budget_name     = "monthly"
    contacts        = ["someone@example.org"]
  }
}

run "bounces_and_complaints_are_kept" {
  command = plan

  assert {
    condition     = toset(aws_sesv2_configuration_set_event_destination.feedback.event_destination[0].matching_event_types) == toset(["BOUNCE", "COMPLAINT"])
    error_message = "Bounces and complaints of sent mail must be published."
  }
}

run "spending_of_the_sending_account_is_reported" {
  command = plan

  assert {
    condition = alltrue([
      for notification in aws_budgets_budget.monthly.notification :
      length(notification.subscriber_email_addresses) == length(var.company_sending.contacts)
    ])
    error_message = "Every contact is told about the spending of the sending account."
  }
}

run "mail_is_forwarded_or_dropped" {
  command = plan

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
    catch_all = {
      plain-example-0 = { enabled = true }
    }
  }

  expect_failures = [var.catch_all]
}

run "mail_that_is_sent_tracks_no_reader" {
  command = plan

  variables {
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
