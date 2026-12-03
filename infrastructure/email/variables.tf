# Not public (ADR-0008): they come from the encrypted inputs.

variable "zones" {
  description = "The identifier of each zone, keyed like the zones of the DNS unit."
  type        = map(string)
}

variable "catch_all" {
  description = "For each zone, whether the mail no other rule takes is forwarded, and to which addresses."
  type = map(object({
    enabled    = bool
    forward_to = optional(list(string))
  }))

  validation {
    condition     = alltrue([for key in keys(var.catch_all) : contains(keys(var.zones), key)])
    error_message = "Every entry belongs to a zone of the DNS unit."
  }
  validation {
    condition     = alltrue([for rule in values(var.catch_all) : !rule.enabled || rule.forward_to != null])
    error_message = "A rule that is on forwards to an address."
  }
}

variable "sending" {
  description = "The domains mail is sent from through the sending service, keyed like the zone each belongs to."
  type = map(object({
    id     = number
    domain = string
  }))
  default = {}

  validation {
    condition     = alltrue([for key in keys(var.sending) : contains(keys(var.zones), key)])
    error_message = "Every sending domain belongs to a zone of the DNS unit."
  }
}
