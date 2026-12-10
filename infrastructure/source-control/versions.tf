terraform {
  required_version = "1.13.11"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
    # The github provider has no resource for private vulnerability reporting
    # (checked in 6.13.0): the platform's interface sets it.
    restapi = {
      source  = "Mastercard/restapi"
      version = "3.0.0"
    }
  }
}

locals {
  organization = "cocreiamo"
}

# The credential is a GitHub App of the organization, taken from the
# environment (GITHUB_APP_ID, GITHUB_APP_INSTALLATION_ID,
# GITHUB_APP_PEM_FILE): the App that only reads when a plan is made, the one
# that changes when a plan is applied (ADR-0005). The empty block says that
# an App is used.
provider "github" {
  owner = local.organization

  app_auth {}
}

# The same App, through the token the pipeline puts in REST_API_BEARER
# (pipeline/lib.ts, restBearer): it reads when a plan is made, it changes
# when a plan is applied.
provider "restapi" {
  uri                  = "https://api.github.com"
  write_returns_object = false
  headers = {
    Accept                 = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
  }
}
