# The redirects of a zone, adopted as found: which requests are sent
# elsewhere, and where. What matches and where it goes name the tenant's
# hosts, so both are in the encrypted inputs.

resource "cloudflare_ruleset" "redirects" {
  for_each = var.redirects

  zone_id = var.zones[each.key]
  name    = each.value.name
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [
    for rule in each.value.rules : {
      ref         = rule.ref
      description = rule.description
      enabled     = rule.enabled
      expression  = rule.expression
      action      = "redirect"

      action_parameters = {
        from_value = {
          status_code           = rule.status_code
          preserve_query_string = rule.preserve_query_string

          target_url = {
            expression = rule.target
          }
        }
      }
    }
  ]
}
