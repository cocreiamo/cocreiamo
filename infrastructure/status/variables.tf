# Not public (ADR-0008): they come from the encrypted inputs.

variable "account_id" {
  description = "The account that holds the database, the queue and the Worker."
  type        = string
}

variable "hostnames" {
  description = "The name of each site whose status page is served, keyed by the site's key in the unit of the sites; its page answers at status.<name>."
  type        = map(string)
  default     = {}
}

variable "zones" {
  description = "The identifier of each zone, keyed by the name of the zone."
  type        = map(string)

  validation {
    condition = alltrue([
      for name in values(var.hostnames) :
      anytrue([for zone in keys(var.zones) : name == zone || endswith(name, ".${zone}")])
    ])
    error_message = "A status page answers under a zone of the DNS unit."
  }
}

variable "worker_name" {
  description = "The name of the Worker, as its repository deploys it."
  type        = string
  default     = "status"
}

variable "worker_repository" {
  description = "The repository of the Worker (the monorepo, which holds the Worker in services/status) that checks the sites and serves their pages."
  type        = string
  default     = "cocreiamo"
}

variable "worker_environment" {
  description = "The Environment of that repository the deploy of the Worker enters, which only the default branch enters and which holds the credentials of the deploy."
  type        = string
  default     = "deploy-status"
}

variable "token_that_changes_tokens" {
  description = "The token that creates the tokens declared here; empty when a plan is made."
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = ""
}
