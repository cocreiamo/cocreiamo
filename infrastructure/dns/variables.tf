# Not public (ADR-0008): they come from inputs.enc.yaml.

variable "account_id" {
  description = "The account that holds the zones."
  type        = string
}

variable "zones" {
  description = "The zones, each keyed by its tenant's codename and the position of the domain in the map of tenants."
  type = map(object({
    name   = string
    id     = string
    dnssec = string
    # Only for a zone whose site we serve: whether browsers are told to use
    # HTTPS for its subdomains too, and whether the zone asks to be in the
    # browsers' own list, which is not undone in less than months.
    hsts = optional(object({
      include_subdomains = bool
      preload            = bool
    }))
  }))

  validation {
    condition     = alltrue([for key, zone in var.zones : can(regex("^[a-z]+-[a-z]+-[0-9]+$", key))])
    error_message = "A zone is keyed by a codename and a number, never by its name."
  }
}

variable "records" {
  description = "The records, each keyed by its zone, its type and a digest of its name."
  type = map(object({
    zone    = string
    name    = string
    type    = string
    content = string
    ttl     = number
    proxied = bool
    # The identifier of a record that existed before the code, which adopts
    # it; a record the code creates has none.
    id            = optional(string)
    priority      = optional(number)
    comment       = optional(string)
    flatten_cname = optional(bool)
  }))

  validation {
    condition     = alltrue([for record in var.records : contains(keys(var.zones), record.zone)])
    error_message = "Every record belongs to a zone of this unit."
  }
  validation {
    condition     = alltrue([for key, record in var.records : startswith(key, "${record.zone}/${record.type}/")])
    error_message = "The key of a record begins with its zone and its type."
  }
}
