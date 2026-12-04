# Not public (ADR-0008): they come from the encrypted inputs.

variable "account_id" {
  description = "The account that holds the buckets and the Worker."
  type        = string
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
  }))

  validation {
    condition     = alltrue([for key in keys(var.sites) : can(regex("^[a-z]+-[a-z]+-[a-z0-9]+$", key))])
    error_message = "A site is keyed by a codename and the name of the site, never by a real name."
  }
  validation {
    condition     = length(distinct([for site in var.sites : site.bucket])) == length(var.sites)
    error_message = "Two sites never share a bucket: the token of one would reach the other."
  }
}

variable "zones" {
  description = "The identifier of each zone, keyed by the name of the zone."
  type        = map(string)

  validation {
    condition = alltrue([
      for site in var.sites :
      anytrue([for zone in keys(var.zones) : site.hostname == zone || endswith(site.hostname, ".${zone}")])
    ])
    error_message = "A site answers at a name of a zone of the DNS unit, or under it."
  }
}

variable "worker_name" {
  description = "The name of the Worker that serves the sites, as its repository deploys it."
  type        = string
  default     = "sites"
}

variable "worker_repository" {
  description = "The repository of the Worker (the monorepo, which holds the Worker in services/sites) that serves the sites."
  type        = string
  default     = "cocreiamo"
}

variable "worker_environment" {
  description = "The Environment of that repository the deploy of the Worker enters, which only the default branch enters and which holds the credentials of the deploy."
  type        = string
  default     = "deploy-sites"
}

variable "token_that_changes_tokens" {
  description = "The token that creates the tokens declared here; empty when a plan is made."
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = ""
}
