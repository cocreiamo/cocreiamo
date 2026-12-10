# The zones and their records. What a zone is called and what its records
# hold is in the encrypted inputs; here is only what every zone and every
# record share.

resource "cloudflare_zone" "this" {
  for_each = var.zones

  account = {
    id = module.contract.account_id
  }
  name = each.value.name
  type = "full"

  # Deleting a zone takes the tenant's site and mail off the network.
  lifecycle {
    prevent_destroy = true
  }
}

# Whether the answers of a zone are signed. A zone is signed only when its
# registrar also publishes the key, which is done by hand at the registrar.
resource "cloudflare_zone_dnssec" "this" {
  for_each = var.zones

  zone_id = cloudflare_zone.this[each.key].id
  status  = each.value.dnssec
}

# Every zone tells browsers to come back over HTTPS only, for a year. The edge sends this header itself and replaces the one a site
# sends, so it is set here and not by what serves the site.
resource "cloudflare_zone_setting" "hsts" {
  for_each = { for key, zone in var.zones : key => zone.hsts }

  zone_id    = cloudflare_zone.this[each.key].id
  setting_id = "security_header"
  value = {
    strict_transport_security = {
      enabled            = true
      max_age            = 31536000
      include_subdomains = each.value.include_subdomains
      preload            = each.value.preload
      nosniff            = true
    }
  }

  lifecycle {
    precondition {
      condition     = !each.value.preload || each.value.include_subdomains
      error_message = "The browsers' list takes only a zone that covers its subdomains."
    }
    # A browser told to use HTTPS for every subdomain fails on one that does
    # not serve it: only names the edge answers, under the edge's certificate,
    # which covers the zone and one level below it.
    precondition {
      condition = !each.value.include_subdomains || alltrue([
        for record in values(var.records) :
        record.proxied && (
          record.name == var.zones[each.key].name ||
          (endswith(record.name, ".${var.zones[each.key].name}") && !strcontains(trimsuffix(record.name, ".${var.zones[each.key].name}"), "."))
        )
        if record.zone == each.key && contains(["A", "AAAA", "CNAME"], record.type)
      ])
      error_message = "A zone covers its subdomains only when every name it answers on the web is served by the edge, one level below the zone at most."
    }
  }
}

# Every zone answers the web over HTTPS only, with TLS 1.2 at least and 1.3
# offered: on the names the edge serves, a request in clear is redirected.
resource "cloudflare_zone_setting" "always_use_https" {
  for_each = var.zones

  zone_id    = cloudflare_zone.this[each.key].id
  setting_id = "always_use_https"
  value      = "on"
}

resource "cloudflare_zone_setting" "min_tls_version" {
  for_each = var.zones

  zone_id    = cloudflare_zone.this[each.key].id
  setting_id = "min_tls_version"
  value      = "1.2"
}

resource "cloudflare_zone_setting" "tls_1_3" {
  for_each = var.zones

  zone_id    = cloudflare_zone.this[each.key].id
  setting_id = "tls_1_3"
  value      = "on"
}

resource "cloudflare_dns_record" "this" {
  for_each = var.records

  zone_id  = cloudflare_zone.this[each.value.zone].id
  name     = each.value.name
  type     = each.value.type
  content  = each.value.content
  ttl      = each.value.ttl
  proxied  = each.value.proxied
  priority = each.value.priority
  comment  = each.value.comment
  tags     = []

  settings = each.value.flatten_cname == null ? {} : {
    flatten_cname = each.value.flatten_cname
  }
}

# Every zone that serves one of the sites sends Early Hints: the edge answers
# a page with 103 and the Link headers it saw on that page, so the browser
# fetches them while the page is on its way. A zone without a site has nothing
# to hint.
resource "cloudflare_zone_setting" "early_hints" {
  for_each = toset(values(local.site_zones))

  zone_id    = cloudflare_zone.this[each.key].id
  setting_id = "early_hints"
  value      = "on"
}
