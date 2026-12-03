# Where the mail of a zone goes when no other rule takes it, adopted as
# found: forwarded to a mailbox, or dropped where the zone receives no mail
# this way. The addresses are in the encrypted inputs.

resource "cloudflare_email_routing_catch_all" "this" {
  for_each = var.catch_all

  zone_id = var.zones[each.key]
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
