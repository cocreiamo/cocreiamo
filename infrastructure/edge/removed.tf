# What the cells took over (ADR-0022): the redirects of each zone.

removed {
  from = cloudflare_ruleset.redirects
  lifecycle {
    destroy = false
  }
}
