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

# Tokens are created by the token that changes tokens and by nothing else
# (requirement R42). It is given only when the pipeline applies; a plan
# reads tokens with the token of the environment.
provider "cloudflare" {
  alias     = "tokens"
  api_token = var.token_that_changes_tokens != "" ? var.token_that_changes_tokens : null
}
