terraform {
  required_version = "1.13.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.29.0"
    }
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
    mailtrap = {
      source  = "mailtrap/mailtrap"
      version = "0.1.3"
    }
  }
}

locals {
  organization = "cocreiamo"
}

# The credential of each provider comes from the environment of the job, as it
# did in the units a cell replaces: a token that only reads when a plan is
# made and one that changes when a plan is applied (ADR-0005).
provider "cloudflare" {}

# Tokens are created by the token that changes tokens and by nothing else
# (requirement R42). It is given only when the pipeline applies.
provider "cloudflare" {
  alias     = "tokens"
  api_token = var.token_that_changes_tokens != "" ? var.token_that_changes_tokens : null
}

provider "github" {
  owner = local.organization

  app_auth {}
}

provider "mailtrap" {}

# The cloud platform that sends the company's own mail, by the role of the
# job. Mail is sent from one region; spending is counted in another. A cell
# with no sending identity names no account.
provider "aws" {
  region              = "eu-central-1"
  allowed_account_ids = var.company_sending == null ? [] : [module.contract.sending_account]
}

# tflint-ignore: terraform_unused_declarations
provider "aws" {
  alias               = "billing"
  region              = "us-east-1"
  allowed_account_ids = var.company_sending == null ? [] : [module.contract.sending_account]
}

# The credential is the identity of the job on a runner, the maintainer's own
# sign-in on their machine. Some interfaces count their use against a project,
# and a person's sign-in names none.
provider "google" {
  project               = "cocreiamo-infrastructure"
  billing_project       = "cocreiamo-infrastructure"
  user_project_override = true
}
