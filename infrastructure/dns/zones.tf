# The zones and their records, adopted as found. What a zone is called
# and what its records hold is in the encrypted inputs; here is only what
# every zone and every record share.

resource "cloudflare_zone" "this" {
  for_each = var.zones

  account = {
    id = var.account_id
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

# A zone whose site we serve tells browsers to come back over HTTPS only,
# for a year. The edge sends this header itself and replaces the one a site
# sends, so it is set here and not by what serves the site.
resource "cloudflare_zone_setting" "hsts" {
  for_each = { for key, zone in var.zones : key => zone.hsts if zone.hsts != null }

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
  }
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
