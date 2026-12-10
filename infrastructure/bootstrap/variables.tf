# Values that are not public. They come encrypted from inputs.enc.yaml.

variable "organization_id" {
  description = "Numeric id of the Google Cloud organization that owns the project."
  type        = string
}

variable "billing_account" {
  description = "Id of the billing account that pays for the project."
  type        = string
}

variable "aws_account" {
  description = "The number of the account at the second cloud platform, which sends the company's mail."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account))
    error_message = "An account number is twelve digits."
  }
}

variable "contacts" {
  description = "Addresses told about spending and about the suspension of the project: the maintainer first, then every other person."
  type        = list(string)

  validation {
    condition     = length(var.contacts) >= 1 && length(distinct(var.contacts)) == length(var.contacts)
    error_message = "At least one contact is needed, and none twice."
  }
}

variable "monthly_budget" {
  description = "Spending of the billing account in a month, in its own currency, above which the contacts are told."
  type        = number
  default     = 10
}

locals {
  project             = "cocreiamo-infrastructure"
  github_organization = "cocreiamo"
  # The repository whose jobs run the pipeline: the monorepo, of which this
  # folder is a part (decision of 2026-12-03, one public monorepo).
  github_repository = "cocreiamo"

  # Numeric ids of the repositories whose jobs the federation accepts, and of
  # their owner: a federation bound to them survives a rename and cannot be
  # taken over by a new owner of the name. Only the monorepo is trusted.
  github_repository_ids = [
    "1482754803", # cocreiamo/cocreiamo
  ]
  github_owner_id = "220197847"
  # The maintainer's account, the only one that approves a run that applies.
  github_maintainer_id = 81918410

  # The two identities of the pipeline (ADR-0006), known before they exist.
  pipeline = {
    plan  = "serviceAccount:pipeline-plan@${local.project}.iam.gserviceaccount.com"
    apply = "serviceAccount:pipeline-apply@${local.project}.iam.gserviceaccount.com"
    # The third: the daily read of the audit log of the edge platform, the only writer of
    # its archive. It is reached from the Environment "audit-archive" on main alone.
    audit = "serviceAccount:pipeline-audit@${local.project}.iam.gserviceaccount.com"
  }

  # What the federation matches for that identity: the Environment and the branch it runs from.
  audit_archive_federation_attribute = "attribute.environment_at_ref/audit-archive@refs/heads/main"

  # The identity of the weekly restore drill. It is not one of the pipeline's: it is kept out of
  # local.pipeline so that no grant given to every identity of the pipeline reaches it.
  restore_identity                   = "serviceAccount:backup-restore@${local.project}.iam.gserviceaccount.com"
  restore_drill_federation_attribute = "attribute.environment_at_ref/restore-drill@refs/heads/main"
  age_identity_secret                = "backup-age-identity"
  age_identity_secret_location       = "europe-west1"
}

variable "merge_settings" {
  description = "How each repository of the organization merges pull requests, by repository name: the content of repositories.json."
  type = map(object({
    allow_auto_merge            = bool
    allow_merge_commit          = bool
    allow_rebase_merge          = bool
    allow_squash_merge          = bool
    allow_update_branch         = bool
    delete_branch_on_merge      = bool
    merge_commit_message        = string
    merge_commit_title          = string
    squash_merge_commit_message = string
    squash_merge_commit_title   = string
    web_commit_signoff_required = bool
    has_issues                  = optional(bool)
  }))
}
