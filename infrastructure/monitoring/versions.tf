terraform {
  required_version = "1.13.11"

  required_providers {
    healthchecksio = {
      source  = "kristofferahl/healthchecksio"
      version = "2.3.0"
    }
  }
}

# The credential is a key of the project taken from the environment
# (HEALTHCHECKSIO_API_KEY): one that only reads when a plan is made, one
# that changes when a plan is applied (ADR-0005).
provider "healthchecksio" {}
