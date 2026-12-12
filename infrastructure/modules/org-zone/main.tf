# The zone and the buckets hold what cannot be made again from git: a
# destroyed zone takes the organization's sites and mail off the network, a
# destroyed bucket loses every published version. A plan that would destroy
# either fails; a deliberate removal is a decision, taken by editing this file.

resource "cloudflare_zone" "this" {
  account = {
    id = var.account_id
  }
  name = var.zone.name
  type = "full"

  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_dns_record" "this" {
  for_each = var.hostnames

  zone_id = cloudflare_zone.this.id
  name    = each.value.name
  type    = each.value.type
  content = each.value.content
  ttl     = each.value.ttl
  proxied = each.value.proxied
  comment = each.value.comment
  tags    = []
}

resource "cloudflare_r2_bucket" "site" {
  for_each = var.site_buckets

  account_id = var.account_id
  name       = each.value.name
  location   = each.value.location

  lifecycle {
    prevent_destroy = true
  }
}

output "zone_id" {
  description = "The identifier of the zone."
  value       = cloudflare_zone.this.id
}

output "buckets" {
  description = "The bucket name of each project."
  value       = { for key, bucket in cloudflare_r2_bucket.site : key => bucket.name }
}
