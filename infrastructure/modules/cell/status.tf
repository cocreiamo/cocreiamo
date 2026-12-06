# The page of a site answers at status.<site>, served by the Worker of the
# status pages, which the platform deploys (ADR-0017).
# A site another host serves has a page too: the cell lists it for the Worker
# with no bucket, and the Worker only watches it.
locals {
  pages = merge(
    { for key, site in var.sites : key => site.hostname if site.status },
    { for key, site in var.watched_sites : key => site.hostname },
  )
}

resource "cloudflare_workers_custom_domain" "page" {
  for_each = local.pages

  account_id = module.contract.account_id
  zone_id    = one([for zone in cloudflare_zone.this : zone.id if each.value == zone.name || endswith(each.value, ".${zone.name}")])
  hostname   = "status.${each.value}"
  service    = module.contract.status_worker
}

resource "cloudflare_workers_kv" "watched" {
  for_each = var.watched_sites

  account_id   = module.contract.account_id
  namespace_id = module.contract.registry_namespace_id
  key_name     = each.value.hostname
  value = jsonencode({
    repository = "cocreiamo/${each.value.repository}"
    status     = true
  })
  metadata = jsonencode({
    repository = "cocreiamo/${each.value.repository}"
    status     = true
  })
}
