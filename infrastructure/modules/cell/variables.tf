# Everything a tenant is: its zones, what the zones serve, its sites and its
# project. Not public (ADR-0008): they come from the cell's inputs.enc.yaml.
# A part a tenant does not have is an empty input, never a variant of the
# template. What the platform gives is not here: it is the contract.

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
  default = {}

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
  default = {}

  validation {
    condition     = alltrue([for record in var.records : contains(keys(var.zones), record.zone)])
    error_message = "Every record belongs to a zone of this cell."
  }
  validation {
    condition     = alltrue([for key, record in var.records : startswith(key, "${record.zone}/${record.type}/")])
    error_message = "The key of a record begins with its zone and its type."
  }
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
  default = {}

  validation {
    condition     = alltrue([for key in keys(var.redirects) : contains(keys(var.zones), key)])
    error_message = "Every redirect belongs to a zone of this cell."
  }
  validation {
    condition = alltrue(flatten([
      for redirect in var.redirects : [for rule in redirect.rules : contains([301, 302, 307, 308], rule.status_code)]
    ]))
    error_message = "A redirect answers with a redirect status."
  }
}

variable "catch_all" {
  description = "For each zone, whether the mail no other rule takes is forwarded, and to which addresses."
  type = map(object({
    enabled    = bool
    forward_to = optional(list(string))
  }))
  default = {}

  validation {
    condition     = alltrue([for key in keys(var.catch_all) : contains(keys(var.zones), key)])
    error_message = "Every catch-all belongs to a zone of this cell."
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
    error_message = "Every sending domain belongs to a zone of this cell."
  }
}

variable "company_sending" {
  description = "The domain this tenant sends its own mail from, through the cloud platform: the zone it belongs to and the label of its return address. Only the company has it."
  type = object({
    zone            = string
    mail_from_label = string
  })
  default = null

  validation {
    condition     = var.company_sending == null || contains(keys(var.zones), try(var.company_sending.zone, ""))
    error_message = "The sending domain belongs to a zone of this cell."
  }
}

variable "watched_sites" {
  description = "The sites another host serves, which the cell only watches: each keyed by its tenant's codename and the name of the site, with the name it answers at and the repository it is published from. Each has a status page at status.<name> (ADR-0017)."
  type = map(object({
    repository = string
    hostname   = string
  }))
  default = {}

  validation {
    condition     = alltrue([for site in var.watched_sites : anytrue([for zone in var.zones : site.hostname == zone.name || endswith(site.hostname, ".${zone.name}")])])
    error_message = "A watched site answers at a name of a zone of this cell."
  }
  validation {
    condition     = length(setintersection(keys(var.watched_sites), keys(var.sites))) == 0
    error_message = "A site is either served by the platform or only watched, not both."
  }
}

variable "sites" {
  description = "The sites, each keyed by its tenant's codename and the name of the site: the repository that builds it, the bucket it is served from and the name it answers at."
  type = map(object({
    repository = string
    bucket     = string
    hostname   = string
    # Where the token of the site is kept in its repository: an Environment
    # that only the default branch enters. Without it the token is a secret
    # of the whole repository, which a workflow of any branch reads.
    environment = optional(string)
    # Whether the site has a status page at status.<name> (ADR-0017).
    status = optional(bool, false)
    # What the platforms hold for a site that existed before the cell and
    # that only they can say: the identifiers the cell adopts it by.
    custom_domain_id     = optional(string)
    status_domain_id     = optional(string)
    deployment_policy_id = optional(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for key in keys(var.sites) : can(regex("^[a-z]+-[a-z]+-[a-z0-9]+$", key))])
    error_message = "A site is keyed by a codename and the name of the site, never by a real name."
  }
  validation {
    condition     = length(distinct([for site in var.sites : site.bucket])) == length(var.sites)
    error_message = "Two sites never share a bucket: the token of one would reach the other."
  }
  validation {
    condition = alltrue([
      for site in var.sites :
      anytrue([for zone in var.zones : site.hostname == zone.name || endswith(site.hostname, ".${zone.name}")])
    ])
    error_message = "A site answers at a name of a zone of this cell, or under it."
  }
}

variable "project" {
  description = "The project of the tenant on the cloud platform, in the folder of the tenants."
  type = object({
    project_id      = string
    project_name    = string
    billing_account = string
    labels          = optional(map(string), {})
  })
  default = null
}

variable "token_that_changes_tokens" {
  description = "The token that creates the tokens declared here; empty when a plan is made."
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = ""
}

variable "contract_file" {
  description = "Another file of the platform's values, for the tests; the file of the contract module when null."
  type        = string
  default     = null
}

variable "server_side_tagging" {
  description = "Server-side tagging of the tenant's site, in its project (docs/server-side-tagging.md): the configuration of the tenant's tag manager container, the name of the tenant's domain the site sends its measurements to, and whether the servers start with more processor."
  type = object({
    container_config  = string
    hostname          = string
    startup_cpu_boost = bool
  })
  default = null

  validation {
    condition     = var.server_side_tagging == null || var.project != null
    error_message = "Server-side tagging runs in the tenant's project: a cell without one has none."
  }
  validation {
    condition     = var.server_side_tagging == null || anytrue([for zone in var.zones : try(var.server_side_tagging.hostname == zone.name || endswith(var.server_side_tagging.hostname, ".${zone.name}"), false)])
    error_message = "The tagging server answers at a name of a zone of this cell."
  }
}

variable "budget_channel" {
  description = "The notification channel of the project's budget alert, adopted as it was made: its identifier, its display name and the address it mails."
  type = object({
    id           = string
    display_name = string
    email        = string
  })
  default = null

  validation {
    condition     = var.budget_channel == null || var.project != null
    error_message = "A budget channel lives in the tenant's project: a cell without one has none."
  }
}

variable "interfaces_off" {
  description = "The interfaces of the tenant's project to turn off, each with the reason it is not needed (work/2026-12-10-the-client-projects-are-wholly-under-code.md). An entry is first adopted, then removed: its removal turns the interface off."
  type = map(object({
    reason = string
  }))
  default = {}

  validation {
    condition     = length(var.interfaces_off) == 0 || var.project != null
    error_message = "Interfaces are turned off in the tenant's project: a cell without one has none."
  }
  validation {
    condition     = !contains(keys(var.interfaces_off), "run.googleapis.com") || var.server_side_tagging == null
    error_message = "The tagging servers need the interface of Cloud Run."
  }
}
