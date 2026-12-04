terraform {
  required_version = "1.13.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}

# The second cloud platform, which sends the company's own mail. The
# credential is the role of the job, taken by federation; nothing is stored.
# Mail is sent from one region; spending is counted in another.
provider "aws" {
  region              = "eu-central-1"
  allowed_account_ids = [module.contract.sending_account]
}

provider "aws" {
  alias               = "billing"
  region              = "us-east-1"
  allowed_account_ids = [module.contract.sending_account]
}
