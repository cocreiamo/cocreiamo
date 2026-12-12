# Not public (ADR-0008): the names come from the encrypted inputs.

variable "contract_file" {
  description = "Another file of the platform's values, for the tests; the file of the contract module when null."
  type        = string
  default     = null
}

variable "buckets" {
  description = "The name of the bucket of each backup, keyed by what it holds: the organization's repositories, and the client sites. A bucket each, so that the token of one repository cannot read the other's backups."
  type        = map(string)

  validation {
    condition     = toset(keys(var.buckets)) == toset(["github", "sites"]) && length(distinct(values(var.buckets))) == 2
    error_message = "There is one bucket for the backups of the organization and one, other, for the client sites."
  }
}

variable "days" {
  description = "After how many days a backup is removed."
  type        = number
  default     = 30

  validation {
    condition     = var.days >= 1
    error_message = "A backup is kept for at least a day."
  }
}

variable "token_that_changes_tokens" {
  description = "The token that creates the tokens declared here; empty when a plan is made."
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = ""
}

variable "restore_drill_branch" {
  description = "The only branch that enters the Environment of the restore drill; a variable so that a test can try another."
  type        = string
  default     = "main"

  validation {
    condition     = var.restore_drill_branch == "main"
    error_message = "Only the main branch enters the Environment of the restore drill."
  }
}
