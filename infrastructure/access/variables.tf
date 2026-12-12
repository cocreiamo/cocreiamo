variable "contract_file" {
  description = "Another file of the platform's values, for the tests; the file of the contract module when null."
  type        = string
  default     = null
}

variable "enforced" {
  description = "Whether the dashboard refuses every sign-in of the company domain that does not go through the Workspace. Turned on only after the domain is verified and the sign-in was tried (docs/runbooks/dashboard-sign-in.md)."
  type        = bool
  default     = false
}

variable "adopted_identity_providers" {
  description = "The id of the identity provider of the Google sign-in, made by hand in the dashboard and imported into the state by the plan; empty in the tests, whose simulated provider cannot import."
  type        = set(string)
  default     = ["046126c6-b8eb-4d23-9873-e1955784d079"]
}

variable "adopted_tokens" {
  description = "The id of the token of the account that turns the single sign-on off, made by hand in the dashboard and imported into the state by the plan; empty in the tests, whose simulated provider cannot import."
  type        = set(string)
  default     = ["da003b2dcdba0263dbbcea4e4bfb9e92"]
}

variable "token_that_changes_tokens" {
  description = "The token that creates the tokens declared here; empty when a plan is made."
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = ""
}
