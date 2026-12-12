variable "contract_file" {
  description = "Another file of the platform's values, for the tests; the file of the contract module when null."
  type        = string
  default     = null
}

variable "token_that_changes_tokens" {
  description = "The token that creates the tokens declared here; empty when a plan is made."
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = ""
}

variable "hostname" {
  description = "The name Backstage answers at."
  type        = string
  default     = "backstage.cocreiamo.com"
}

variable "zone_name" {
  description = "The zone that holds the name."
  type        = string
  default     = "cocreiamo.com"
}

variable "member_email_domain" {
  description = "The domain of the company's Google Workspace: whoever signs in with an address of it passes Access."
  type        = string
  default     = "cocreiamo.com"
}
