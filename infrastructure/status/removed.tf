# What the cells took over (ADR-0023): the page of each site is the cell's.
# The block makes this state forget the custom domains without removing them.

removed {
  from = cloudflare_workers_custom_domain.page
  lifecycle {
    destroy = false
  }
}
