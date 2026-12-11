terraform {
  required_version = "1.13.11"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.29.0"
    }
  }
}

# The credential is a token taken from the environment
# (CLOUDFLARE_API_TOKEN): one that only reads when a plan is made, one that
# changes when a plan is applied (ADR-0005).
provider "cloudflare" {}
