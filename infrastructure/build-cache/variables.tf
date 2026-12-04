# Not public (ADR-0008): they come from the encrypted inputs.

variable "account_id" {
  description = "The account that holds the bucket and the Worker."
  type        = string
}

variable "hostname" {
  description = "The name at which anyone reads the bucket."
  type        = string
}

variable "credentials_hostname" {
  description = "The name at which a job asks the Worker for credentials."
  type        = string
}

variable "zones" {
  description = "The identifier of each zone, keyed by the name of the zone."
  type        = map(string)

  validation {
    condition = alltrue([
      for name in [var.hostname, var.credentials_hostname] :
      anytrue([for zone in keys(var.zones) : name == zone || endswith(name, ".${zone}")])
    ])
    error_message = "The bucket and the Worker answer at names under a zone of the DNS unit."
  }
}

variable "bucket" {
  description = "The bucket of the cache and of the mirror; the Worker and the product read this name."
  type        = string
  default     = "build-cache"
}

variable "days" {
  description = "After how many days what a prefix of the bucket holds is removed. The mirror of pinned downloads has no entry: a pin may refer to a file for years."
  type        = map(number)
  default = {
    "ac/"  = 7
    "cas/" = 14
  }

  validation {
    condition     = !contains(keys(var.days), "mirror/") && !contains(keys(var.days), "")
    error_message = "The mirror is never removed by age, and no rule covers the whole bucket."
  }
}

variable "worker_name" {
  description = "The name of the Worker, as its repository deploys it."
  type        = string
  default     = "build-cache"
}

variable "worker_repository" {
  description = "The repository of the Worker (the monorepo, which holds the Worker in services/build-cache) that gives the credentials."
  type        = string
  default     = "cocreiamo"
}

variable "worker_environment" {
  description = "The Environment of that repository the deploy of the Worker enters, which only the default branch enters and which holds the credentials of the deploy."
  type        = string
  default     = "deploy-build-cache"
}

variable "token_that_changes_tokens" {
  description = "The token that creates the tokens declared here; empty when a plan is made."
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = ""
}
