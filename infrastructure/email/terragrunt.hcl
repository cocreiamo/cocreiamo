# What the sending account holds, whoever sends through it: the configuration
# set, the topic of bounces and complaints and the budget (ADR-0003). What a
# tenant sends from and receives at is in its cell (ADR-0023).

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# The unit calls the contract module, which is outside its directory: the
# whole tree is copied, and the unit runs from its own folder.
terraform {
  source = "${get_parent_terragrunt_dir()}//email"

  exclude_from_copy = [".cache/**", "**/.terraform/**"]
}

# Who is told of the spending is not public (ADR-0008).
inputs = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml"))

# What is adopted, declared as code and applied by the pipeline (R23).
#
# GAP-006: these declarations are generated here, and not written next to the
# resources, because the tests of the unit crash on an import block.
generate "imports" {
  path      = "imports.tf"
  if_exists = "overwrite"
  contents  = <<-IMPORTS
    import {
      to = aws_sesv2_configuration_set.default
      id = "default"
    }

    import {
      to = aws_sns_topic.feedback
      id = local.feedback_topic
    }

    import {
      to = aws_sns_topic_policy.feedback
      id = local.feedback_topic
    }

    import {
      to = aws_sesv2_configuration_set_event_destination.feedback
      id = "default|bounces-and-complaints"
    }

    import {
      to = aws_budgets_budget.monthly
      id = "$${module.contract.sending_account}:$${var.budget_name}"
    }
  IMPORTS
}
