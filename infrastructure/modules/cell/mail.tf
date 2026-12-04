# Where the mail of a zone goes and how mail is sent from it (ADR-0003). What
# the sending account as a whole holds (the configuration set, the topic of
# bounces, the budget) is the platform's, in the unit `email`.

# Where the mail of a zone goes when no other rule takes it: forwarded to a
# mailbox, or dropped where the zone receives no mail this way. The addresses
# are in the encrypted inputs.
resource "cloudflare_email_routing_catch_all" "this" {
  for_each = var.catch_all

  zone_id = cloudflare_zone.this[each.key].id
  enabled = each.value.enabled
  name    = ""

  matchers = [{
    type = "all"
  }]

  actions = [{
    type  = each.value.forward_to == null ? "drop" : "forward"
    value = each.value.forward_to
  }]
}

# The domains mail is sent from through the sending service. Nothing a reader
# does is tracked: no record of opened mail or of followed links, and no link
# added to the mail.
resource "mailtrap_domain" "sending" {
  for_each = var.sending

  domain_name                   = each.value.domain
  open_tracking_enabled         = false
  click_tracking_enabled        = false
  auto_unsubscribe_link_enabled = false
}

locals {
  company_sending = var.company_sending == null ? {} : { this = var.company_sending }
}

# The domain the company's mail is sent from. The platform signs every
# message; the records that publish the keys are with the zone.
resource "aws_sesv2_email_identity" "company" {
  for_each = local.company_sending

  email_identity         = cloudflare_zone.this[each.value.zone].name
  configuration_set_name = module.contract.mail_configuration_set

  dkim_signing_attributes {
    next_signing_key_length = "RSA_2048_BIT"
  }
}

# The return address is a name of the same domain, so that a receiver sees
# sender and return address agree.
resource "aws_sesv2_email_identity_mail_from_attributes" "company" {
  for_each = local.company_sending

  email_identity         = aws_sesv2_email_identity.company[each.key].email_identity
  mail_from_domain       = "${each.value.mail_from_label}.${aws_sesv2_email_identity.company[each.key].email_identity}"
  behavior_on_mx_failure = "USE_DEFAULT_VALUE"
}
