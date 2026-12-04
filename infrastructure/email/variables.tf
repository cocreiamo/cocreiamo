# Not public (ADR-0008): they come from the encrypted inputs.

variable "contract_file" {
  description = "Another file of the platform's values, for the tests; the file of the contract module when null."
  type        = string
  default     = null
}

variable "budget_name" {
  description = "The name of the monthly budget of the sending account."
  type        = string
}

variable "contacts" {
  description = "Who is told before the spending of the sending account passes its limit, and when it does."
  type        = list(string)
}
