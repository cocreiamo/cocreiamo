module "contract" {
  source = "../modules/platform-contract"

  constants_file = var.contract_file
}

locals {
  account_id = module.contract.account_id
}
