# What one organization has: its zone, its hostnames and the storage its sites
# publish to. The repository of the organization passes them; the platform's
# own values (the account) are the caller's.

variable "account_id" {
  description = "The Cloudflare account that holds the zone and the buckets."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{32}$", var.account_id))
    error_message = "An account is named by its 32-character identifier."
  }
}

variable "zone" {
  description = "The domain of the organization."
  type = object({
    name = string
  })

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$", var.zone.name))
    error_message = "The zone is a domain name in lower case."
  }
}

variable "hostnames" {
  description = "The names the zone answers, each keyed by a short label and pointing at the target that serves it."
  type = map(object({
    name    = string
    type    = string
    content = string
    ttl     = optional(number, 1)
    proxied = optional(bool, true)
    comment = optional(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for h in values(var.hostnames) : contains(["A", "AAAA", "CNAME", "TXT", "MX"], h.type)])
    error_message = "A hostname is an A, AAAA, CNAME, TXT or MX record."
  }
  validation {
    condition     = alltrue([for h in values(var.hostnames) : h.name == var.zone.name || endswith(h.name, ".${var.zone.name}")])
    error_message = "Every hostname is the zone itself or a name under it."
  }
}

variable "site_buckets" {
  description = "The storage of each static site, keyed by the project that publishes to it. A bucket holds the published versions of a site."
  type = map(object({
    name     = string
    location = optional(string, "weur")
  }))
  default = {}
}
