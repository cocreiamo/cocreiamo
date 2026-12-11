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

# For each zone, the keys (never the names, ADR 0008) of the web names that a
# browser told to use HTTPS for every subdomain could not reach. Only a name
# that serves web pages counts: one the edge answers, the apex, www, or a site
# of the cell; a mail host or any other name a browser never visits does not
# (decision 2026-12-11-hsts-for-subdomains-counts-only-the-names-that-serve-web-pages).
locals {
  site_names = toset(concat(
    [for site in var.sites : site.hostname],
    [for site in var.watched_sites : site.hostname],
  ))
  web_names_without_https = {
    for key, zone in var.zones : key => sort([
      for record_key, record in var.records : record_key
      if(
        record.zone == key && contains(["A", "AAAA", "CNAME"], record.type) && !strcontains(record.name, "_") &&
        (record.proxied || record.name == zone.name || record.name == "www.${zone.name}" || contains(local.site_names, record.name)) &&
        record.https_served_by == null && !(
          record.proxied && (
            record.name == zone.name ||
            (endswith(record.name, ".${zone.name}") && !strcontains(trimsuffix(record.name, ".${zone.name}"), "."))
          )
        )
      )
    ])
  }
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
    # A browser told to use HTTPS for every subdomain fails on a web name that
    # does not serve it: the edge serves a name under its own certificate,
    # which covers the zone and one level below it. A web name served by
    # another host under its own certificate is admitted only when its record
    # names that host: the exception is written, never assumed.
    precondition {
      condition     = !each.value.include_subdomains || length(local.web_names_without_https[each.key]) == 0
      error_message = "Zone ${each.key} covers its subdomains, but these names that serve web pages (proxied, the apex, www or a site) are neither served by the edge (one level below the zone at most) nor named as served over HTTPS by their own host: ${join(", ", local.web_names_without_https[each.key])}. Proxy each name, or set https_served_by on its record after seeing it answer over HTTPS, or stop covering the subdomains."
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
