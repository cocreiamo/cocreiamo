module "contract" {
  source = "../modules/platform-contract"

  constants_file = var.contract_file
}
