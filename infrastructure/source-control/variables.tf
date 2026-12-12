# Not public (ADR-0008): they come from inputs.enc.yaml.

variable "owner_username" {
  description = "The account of the founder, the only owner of the organization."
  type        = string
}

variable "billing_email" {
  description = "The address the platform sends receipts to."
  type        = string
}

variable "contact_email" {
  description = "The address shown on the profile of the organization."
  type        = string
}


variable "adopted_repositories" {
  description = "The repositories of local.created_repositories that already exist and are imported into the state by the plan"
  type        = set(string)
  default     = ["cocreiamo", "cocreiamo-private", "knowledge", "rogita"]
}

variable "audit_archive_branch" {
  description = "The one branch whose jobs enter the Environment of the audit archive."
  type        = string
  default     = "main"

  validation {
    condition     = var.audit_archive_branch == "main"
    error_message = "Only the main branch enters the Environment that writes the audit archive."
  }
}

variable "private_site_deploy_branch" {
  description = "The one branch whose jobs enter the Environments that deploy a site from the private monorepo."
  type        = string
  default     = "main"

  validation {
    condition     = var.private_site_deploy_branch == "main"
    error_message = "Only the main branch enters the Environment that deploys a site."
  }
}

variable "platform_project" {
  description = "The project of the cloud platform that holds the pipeline identities (the one bootstrap names as local.project)."
  type        = string
  default     = "cocreiamo-infrastructure"
}

variable "private_vulnerability_reporting" {
  description = "Whether a public repository takes reports of vulnerabilities privately, as SECURITY.md promises."
  type        = bool
  default     = true

  validation {
    condition     = var.private_vulnerability_reporting
    error_message = "A public repository takes reports of vulnerabilities privately: SECURITY.md sends reporters there."
  }
}

variable "adopted_forks" {
  description = "The forks that already exist and are imported into the state by the plan; null means every fork of forks.generated.json, all of which exist"
  type        = set(string)
  default     = null
}

variable "break_glass_bypass_mode" {
  description = "How the organization's owners bypass the rule of a main branch: only through a pull request."
  type        = string
  default     = "pull_request"

  validation {
    condition     = var.break_glass_bypass_mode == "pull_request"
    error_message = "The owners bypass a rule only in the mode pull_request: `always` is a standing way past it and `exempt` leaves no entry in the log."
  }
}
