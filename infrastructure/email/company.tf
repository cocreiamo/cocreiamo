# What the sending account holds, whoever sends through it: the configuration
# set, bounces and complaints kept, and a limit on what the account may spend.
# The domain a tenant sends from is in its cell (ADR-0022).

locals {
  feedback_topic = "arn:aws:sns:eu-central-1:${module.contract.sending_account}:ses-feedback"
}

resource "aws_sesv2_configuration_set" "default" {
  configuration_set_name = "default"

  # A message that cannot be delivered is given up after fourteen hours.
  delivery_options {
    max_delivery_seconds = 50400
    # As found: a receiver that offers no encryption still gets the message.
    tls_policy = "OPTIONAL"
  }
  reputation_options {
    reputation_metrics_enabled = true
  }
  sending_options {
    sending_enabled = true
  }
}

# Bounces and complaints are published to a topic only the sending service
# may write to. Who receives them is configured by hand: it is a person's
# address, confirmed from that person's mailbox.
#
# The scanner asks for the topic to be encrypted. The sending service cannot
# publish to a topic encrypted with the platform's own key, and a key of
# ours would be one more thing to pay for and keep; a topic stores nothing,
# it passes each message on.
# trivy:ignore:AWS-0095
resource "aws_sns_topic" "feedback" {
  name = "ses-feedback"
}

resource "aws_sns_topic_policy" "feedback" {
  # The name the topic has, built from what is known before it is read.
  arn = local.feedback_topic

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "SesPublishes"
      Effect    = "Allow"
      Principal = { Service = "ses.amazonaws.com" }
      Action    = "sns:Publish"
      Resource  = local.feedback_topic
      Condition = { StringEquals = { "AWS:SourceAccount" = module.contract.sending_account } }
    }]
  })

  depends_on = [aws_sns_topic.feedback]
}

resource "aws_sesv2_configuration_set_event_destination" "feedback" {
  configuration_set_name = aws_sesv2_configuration_set.default.configuration_set_name
  event_destination_name = "bounces-and-complaints"

  event_destination {
    enabled              = true
    matching_event_types = ["BOUNCE", "COMPLAINT"]

    sns_destination {
      topic_arn = local.feedback_topic
    }
  }

  depends_on = [aws_sns_topic_policy.feedback]
}

# What the sending account may spend in a month, and who is told before and
# when it is passed (requirement R9).
resource "aws_budgets_budget" "monthly" {
  provider = aws.billing

  name              = var.budget_name
  budget_type       = "COST"
  limit_amount      = "2.0"
  limit_unit        = "USD"
  time_unit         = "MONTHLY"
  time_period_start = "2026-10-01_00:00"
  time_period_end   = "2087-06-15_00:00"
  billing_view_arn  = "arn:aws:billing::${module.contract.sending_account}:billingview/primary"
  metrics           = ["UnblendedCost"]

  filter_expression {
    not {
      dimensions {
        key    = "RECORD_TYPE"
        values = ["Credit", "Refund"]
      }
    }
  }

  dynamic "notification" {
    for_each = [
      { type = "ACTUAL", threshold = 85 },
      { type = "ACTUAL", threshold = 100 },
      { type = "FORECASTED", threshold = 100 },
    ]

    content {
      notification_type          = notification.value.type
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value.threshold
      threshold_type             = "PERCENTAGE"
      subscriber_email_addresses = var.contacts
    }
  }
}

# What the contract says is read back from the platform: the account the
# role of the job holds must be the sending account the cells are told of,
# or the plan fails.
# tflint-ignore: terraform_unused_declarations
data "aws_caller_identity" "contract" {
  lifecycle {
    postcondition {
      condition     = self.account_id == module.contract.sending_account
      error_message = "The sending account of the platform contract is not the account this plan runs in."
    }
  }
}
