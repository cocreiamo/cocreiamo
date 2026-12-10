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
