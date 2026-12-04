# What the cells took over (ADR-0022): each block makes this state forget an
# object without removing it. The zone keeps prevent_destroy in its cell.

removed {
  from = cloudflare_zone.this
  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_zone_dnssec.this
  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_zone_setting.hsts
  lifecycle {
    destroy = false
  }
}

removed {
  from = cloudflare_dns_record.this
  lifecycle {
    destroy = false
  }
}
