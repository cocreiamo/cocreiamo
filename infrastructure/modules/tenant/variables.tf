# Not public (ADR-0008): they come from the tenant's inputs.enc.yaml.

variable "project_id" {
  description = "The identifier of the tenant's project."
  type        = string
}

variable "project_name" {
  description = "The name shown for the project."
  type        = string
}

variable "folder" {
  description = "The number of the folder that holds the projects of the tenants."
  type        = string
}

variable "billing_account" {
  description = "The billing account that pays for the project."
  type        = string
}

variable "labels" {
  description = "The labels of the project."
  type        = map(string)
  default     = {}
}
