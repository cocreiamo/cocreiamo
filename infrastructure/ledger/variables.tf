variable "contract_file" {
  description = "Another file of the platform's values, for the tests; the file of the contract module when null."
  type        = string
  default     = null
}

variable "app_client_id" {
  description = "The client identifier of the App of the ledger, which reads the usage of the organization; empty until the founder creates it (configured-by-hand.yaml). It grants nothing."
  type        = string
  default     = ""
}

variable "token_that_changes_tokens" {
  description = "The token that creates the tokens declared here; empty when a plan is made."
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = ""
}
