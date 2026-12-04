# Verifications of what the sending account holds. They plan the unit against
# a simulated provider: no credential, nothing touched.

mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "000000000000"
    }
  }
}
mock_provider "aws" {
  alias = "billing"
}

variables {
  contract_file = "../modules/platform-contract/tests/filled.json"
  budget_name   = "monthly"
  contacts      = ["someone@example.org"]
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
      length(notification.subscriber_email_addresses) == length(var.contacts)
    ])
    error_message = "Every contact is told about the spending of the sending account."
  }
}

run "a_sending_account_that_is_not_the_contracts_fails_the_plan" {
  command = plan

  override_data {
    target = data.aws_caller_identity.contract
    values = {
      account_id = "999999999999"
    }
  }

  expect_failures = [data.aws_caller_identity.contract]
}
