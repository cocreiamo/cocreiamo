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
    mailtrap = {
      source  = "mailtrap/mailtrap"
      version = "0.1.3"
    }
  }
}

# The credential is a token taken from the environment
# (CLOUDFLARE_API_TOKEN): one that only reads when a plan is made, one that
# changes when a plan is applied (ADR-0005).
provider "cloudflare" {}

# The same for the service that sends mail (MAILTRAP_API_TOKEN). Its
# provider is the vendor's own and young, at version 0.1: one resource is
# described with it, and a defect of it is registered as a gap.
provider "mailtrap" {}

# The second cloud platform, which sends the company's own mail. The
# credential is the role of the job, taken by federation; nothing is stored.
# Mail is sent from one region; spending is counted in another.
provider "aws" {
  region              = "eu-central-1"
  allowed_account_ids = [var.company_sending.account]
}

provider "aws" {
  alias               = "billing"
  region              = "us-east-1"
  allowed_account_ids = [var.company_sending.account]
}
