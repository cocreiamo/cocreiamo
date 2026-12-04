# The page of a site answers at status.<site>, served by the Worker of the
# status pages, which the platform deploys (ADR-0017).
resource "cloudflare_workers_custom_domain" "page" {
  for_each = { for key, site in var.sites : key => site if site.status }

  account_id = module.contract.account_id
  zone_id    = one([for zone in cloudflare_zone.this : zone.id if each.value.hostname == zone.name || endswith(each.value.hostname, ".${zone.name}")])
  hostname   = "status.${each.value.hostname}"
  service    = module.contract.status_worker
}
