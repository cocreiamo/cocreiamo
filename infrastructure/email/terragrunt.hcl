# Mail: where the mail of each zone goes, and how mail is sent (ADR-0003).
# Everything here existed before the code and is adopted.

include "root" {
  path = find_in_parent_folders("root.hcl")
}

# Mail reads the zones of the DNS unit and the account and contacts that the
# bootstrap describes. `skip_outputs` keeps the values read as they are today
# (see the unit of the sites).
dependency "dns" {
  config_path  = "../dns"
  skip_outputs = true
}

dependency "bootstrap" {
  config_path  = "../bootstrap"
  skip_outputs = true
}

locals {
  # The zones are described once, in the unit of the DNS; here only their
  # identifiers are read. None is public (ADR-0008).
  zones   = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/../dns/inputs.enc.yaml")).zones
  private = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml"))
  # The account that sends the company's mail and who is told about its
  # spending are described once, with what the pipeline stands on.
  shared = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/../bootstrap/inputs.enc.yaml"))
}

inputs = {
  zones     = { for key, zone in local.zones : key => zone.id }
  catch_all = local.private.catch_all
  sending   = local.private.sending
  company_sending = merge(local.private.company_sending, {
    domain   = local.zones[local.private.company_sending.zone].name
    account  = local.shared.aws_account
    contacts = local.shared.contacts
  })
}

# What is adopted, declared as code and applied by the pipeline (R23).
#
# GAP-006: these declarations are generated here, and not written next to the
# resources, because the tests of the unit crash on an import block.
generate "imports" {
  path      = "imports.tf"
  if_exists = "overwrite"
  contents  = <<-IMPORTS
    import {
      for_each = var.catch_all
      to       = cloudflare_email_routing_catch_all.this[each.key]
      id       = var.zones[each.key]
    }

    import {
      for_each = var.sending
      to       = mailtrap_domain.sending[each.key]
      id       = each.value.id
    }

    import {
      to = aws_sesv2_configuration_set.default
      id = "default"
    }

    import {
      to = aws_sesv2_email_identity.company
      id = var.company_sending.domain
    }

    import {
      to = aws_sesv2_email_identity_mail_from_attributes.company
      id = var.company_sending.domain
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
      id = "$${var.company_sending.account}:$${var.company_sending.budget_name}"
    }
  IMPORTS
}
