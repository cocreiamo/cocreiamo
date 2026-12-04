# The one thing a cell takes from outside itself (ADR-0022).
module "contract" {
  source = "../platform-contract"

  constants_file = var.contract_file
}
