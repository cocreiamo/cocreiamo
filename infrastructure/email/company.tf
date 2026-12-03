# The mail the company itself sends, adopted as found: a domain that is
# allowed to send, signed, with its own return address; bounces and
# complaints kept; and a limit on what the sending account may spend.

variable "company_sending" {
  description = "How the company sends its own mail: the zone it sends from, the account that sends, and who is told about what it spends."
  type = object({
    zone            = string
    domain          = string
    mail_from_label = string
    account         = string
    budget_name     = string
    contacts        = list(string)
  })
}

locals {
  feedback_topic = "arn:aws:sns:eu-central-1:${var.company_sending.account}:ses-feedback"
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

# The domain mail is sent from. The platform signs every message; the
# records that publish the keys are with the zone.
resource "aws_sesv2_email_identity" "company" {
  email_identity         = var.company_sending.domain
  configuration_set_name = aws_sesv2_configuration_set.default.configuration_set_name

  dkim_signing_attributes {
    next_signing_key_length = "RSA_2048_BIT"
  }
}

# The return address is a name of the same domain, so that a receiver sees
# sender and return address agree.
resource "aws_sesv2_email_identity_mail_from_attributes" "company" {
  email_identity         = aws_sesv2_email_identity.company.email_identity
  mail_from_domain       = "${var.company_sending.mail_from_label}.${var.company_sending.domain}"
  behavior_on_mx_failure = "USE_DEFAULT_VALUE"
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
      Condition = { StringEquals = { "AWS:SourceAccount" = var.company_sending.account } }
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

  name              = var.company_sending.budget_name
  budget_type       = "COST"
  limit_amount      = "2.0"
  limit_unit        = "USD"
  time_unit         = "MONTHLY"
  time_period_start = "2026-10-01_00:00"
  time_period_end   = "2087-06-15_00:00"
  billing_view_arn  = "arn:aws:billing::${var.company_sending.account}:billingview/primary"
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
      subscriber_email_addresses = var.company_sending.contacts
    }
  }
}
