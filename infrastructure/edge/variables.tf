# Not public (ADR-0008): they come from the encrypted inputs.

variable "zones" {
  description = "The identifier of each zone, keyed like the zones of the DNS unit."
  type        = map(string)
}

variable "redirects" {
  description = "For each zone that redirects requests, its rules in the order they are tried."
  type = map(object({
    id   = string
    name = string
    rules = list(object({
      ref                   = string
      description           = string
      enabled               = bool
      expression            = string
      target                = string
      status_code           = number
      preserve_query_string = bool
    }))
  }))

  validation {
    condition     = alltrue([for key in keys(var.redirects) : contains(keys(var.zones), key)])
    error_message = "Every entry belongs to a zone of the DNS unit."
  }
  validation {
    condition = alltrue(flatten([
      for redirect in var.redirects : [for rule in redirect.rules : contains([301, 302, 307, 308], rule.status_code)]
    ]))
    error_message = "A redirect answers with a redirect status."
  }
}
