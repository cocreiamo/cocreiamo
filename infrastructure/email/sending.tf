# The domains mail is sent from, adopted as found. Nothing a reader
# does is tracked: no record of opened mail or of followed links, and no
# link added to the mail.

resource "mailtrap_domain" "sending" {
  for_each = var.sending

  domain_name                   = each.value.domain
  open_tracking_enabled         = false
  click_tracking_enabled        = false
  auto_unsubscribe_link_enabled = false
}
