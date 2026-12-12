# What the platform gives every cell: a handful of values that change rarely
# (ADR-0022). They are constants of the code, not the output of another unit's
# state, so that a cell reads nothing from a peer, needs no order and a client's
# pipeline needs no permission on the platform's state.
#
# The values only the platform knows (the account, the registry, the sending
# account, the folder) are in contract.json, written once by
# the migration to cells, and committed; none grants anything (ADR-0008). Until a value is
# written the output refuses, so a plan that needs it fails and never runs on
# an empty string. The platform units read each value back from the real
# platform and fail their plan when one differs.

variable "constants_file" {
  description = "Another file of the values, for the tests; the file next to this module when null."
  type        = string
  default     = null
}

locals {
  values = jsondecode(file(coalesce(var.constants_file, "${path.module}/contract.json")))

  # The names the platform's Workers, Environments and registry have: written once in
  # infrastructure/names/names.cue, generated into names.generated.json.
  names                 = jsondecode(file("${path.module}/names.generated.json"))
  sites_worker          = local.names.sites_worker
  status_worker         = local.names.status_worker
  backstage_worker      = local.names.backstage_worker
  worker_repository     = local.names.worker_repository
  sites_environment     = local.names.sites_environment
  status_environment    = local.names.status_environment
  backstage_environment = local.names.backstage_environment
  mail_configuration    = local.names.mail_configuration_set
  registry_title        = local.names.registry_title
  missing_message       = "The platform contract has no value yet: write the four values in modules/platform-contract/contract.json and commit it."
  unfilled              = [for key in ["account_id", "registry_namespace_id", "sending_account", "folder"] : key if try(local.values[key], "") == ""]
}

output "account_id" {
  description = "The Cloudflare account that holds every Cloudflare resource of the organization."
  value       = local.values.account_id

  precondition {
    condition     = try(local.values.account_id, "") != ""
    error_message = local.missing_message
  }
}

output "registry_namespace_id" {
  description = "The namespace of the registry the Workers read the sites from."
  value       = local.values.registry_namespace_id

  precondition {
    condition     = try(local.values.registry_namespace_id, "") != ""
    error_message = local.missing_message
  }
}

output "sending_account" {
  description = "The account of the cloud platform that sends the mail."
  value       = local.values.sending_account

  precondition {
    condition     = try(local.values.sending_account, "") != ""
    error_message = local.missing_message
  }
}

output "folder" {
  description = "The number of the folder that holds the projects of the tenants."
  value       = local.values.folder

  precondition {
    condition     = try(local.values.folder, "") != ""
    error_message = local.missing_message
  }
}

output "sites_worker" {
  description = "The name of the Worker that serves the sites."
  value       = local.sites_worker
}

output "status_worker" {
  description = "The name of the Worker that serves the status pages."
  value       = local.status_worker
}

output "backstage_worker" {
  description = "The name of the Worker that fronts the container of Backstage."
  value       = local.backstage_worker
}

output "backstage_environment" {
  description = "The Environment the deploy of the Worker of Backstage enters."
  value       = local.backstage_environment
}

output "worker_repository" {
  description = "The repository that deploys the Workers."
  value       = local.worker_repository
}

output "sites_environment" {
  description = "The Environment the deploy of the Worker of the sites enters."
  value       = local.sites_environment
}

output "status_environment" {
  description = "The Environment the deploy of the Worker of the status pages enters."
  value       = local.status_environment
}

output "mail_configuration_set" {
  description = "The configuration set every sending identity uses."
  value       = local.mail_configuration
}

output "registry_title" {
  description = "The title of the registry namespace."
  value       = local.registry_title
}

output "unfilled" {
  description = "The values still empty: none when the contract is complete."
  value       = local.unfilled
}
