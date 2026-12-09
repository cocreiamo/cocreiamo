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
  default     = ["cocreiamo", "cocreiamo-private"]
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

variable "forks" {
  description = "The forks of third-party projects the organization keeps, by the name each has for its upstream, with the name each had on the platform when the code adopted it (the id of its import)."
  type        = map(string)
  default = {
    "Backlog.md"                    = "Backlog.md"
    "IvorySQL"                      = "IvorySQL"
    "cnpg-plugin-pgbackrest"        = "cnpg-plugin-pgbackrest"
    "distribution"                  = "distribution"
    "dpv"                           = "dpv"
    "ivorysql_docs"                 = "ivorysql_docs"
    "keycloak"                      = "anima-keycloak"
    "keycloak-phone-provider"       = "keycloak-phone-provider"
    "loki"                          = "loki"
    "mailpit"                       = "anima-mailpit"
    "mimir"                         = "mimir"
    "openbao"                       = "anima-openbao"
    "opentofu"                      = "anima-opentofu"
    "packages.groonga.org"          = "packages.groonga.org"
    "pg-schema-diff"                = "pg-schema-diff"
    "pg_oidc_validator"             = "anima-pg-oidc-validator"
    "pgbackrest"                    = "anima-pgbackrest"
    "pgnodemx"                      = "pgnodemx"
    "pgroonga"                      = "pgroonga"
    "pgvector"                      = "anima-pgvector"
    "postgres"                      = "anima-postgres"
    "postgrest"                     = "postgrest"
    "postgrest-openapi"             = "postgrest-openapi"
    "pyroscope"                     = "pyroscope"
    "refine"                        = "refine"
    "terraform-provider-keycloak"   = "anima-terraform-provider-keycloak"
    "terraform-provider-postgresql" = "anima-terraform-provider-postgresql"
    "terraform-provider-vault"      = "anima-terraform-provider-vault"
    "yarp"                          = "anima-yarp"
  }
}

variable "adopted_forks" {
  description = "The keys of var.forks that already exist and are imported into the state by the plan"
  type        = set(string)
  default = [
    "Backlog.md",
    "IvorySQL",
    "cnpg-plugin-pgbackrest",
    "distribution",
    "dpv",
    "ivorysql_docs",
    "keycloak",
    "keycloak-phone-provider",
    "loki",
    "mailpit",
    "mimir",
    "openbao",
    "opentofu",
    "packages.groonga.org",
    "pg-schema-diff",
    "pg_oidc_validator",
    "pgbackrest",
    "pgnodemx",
    "pgroonga",
    "pgvector",
    "postgres",
    "postgrest",
    "postgrest-openapi",
    "pyroscope",
    "refine",
    "terraform-provider-keycloak",
    "terraform-provider-postgresql",
    "terraform-provider-vault",
    "yarp",
  ]
}
