terraform {
  required_version = "1.13.11"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.29.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
  }
}

# The credential is a token taken from the environment
# (CLOUDFLARE_API_TOKEN): one that only reads when a plan is made, one that
# changes when a plan is applied (ADR-0005).
provider "cloudflare" {}

# The credential comes from the environment: the identity of the job, which
# reads the client of the Google sign-in (bootstrap/sign-in-client.tf).
provider "google" {
  project = "cocreiamo-infrastructure"
}
