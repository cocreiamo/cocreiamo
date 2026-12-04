# The one thing a cell takes from outside itself (ADR-0023).
module "contract" {
  source = "../platform-contract"

  constants_file = var.contract_file
}
