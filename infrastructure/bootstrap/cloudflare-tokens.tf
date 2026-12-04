# The two tokens the pipeline holds at the edge platform: the one that reads
# when a plan is made and the one that changes when a plan is applied
# (ADR-0005). They exist and are adopted. Each holds the permissions of the
# account listed here, plus what `pipeline_token_other_policies` names; an
# update replaces the whole token, so a plan of this unit is read before it is
# applied. A missing permission is a line here, applied by the founder, and no
# value is ever in the code. A permission of a zone or of a bucket needs its
# resources named and goes to `pipeline_token_other_policies`.

locals {
  # The permissions of the account, by token, in pipeline-permissions.json: the
  # task that writes the inputs of this unit (tokens:generate-inputs) reads the
  # same file. "Account Settings Read" on the plan token is the daily read of
  # the account audit log (decision 2026-12-04-the-read-only-edge-token-reads-the-audit-log).
  pipeline_permissions      = jsondecode(file("${path.module}/pipeline-permissions.json"))
  pipeline_permission_names = toset(flatten(values(local.pipeline_permissions)))
  pipeline_permission = {
    for name in local.pipeline_permission_names :
    name => one([for group in data.cloudflare_account_api_token_permission_groups_list.pipeline[name].result : group.id if group.name == name])
  }

  pipeline_policies = {
    for role, names in local.pipeline_permissions : role => concat(
      [{
        effect            = "allow"
        permission_groups = [for name in names : { id = local.pipeline_permission[name] }]
        resources         = jsonencode({ "com.cloudflare.api.account.${var.cloudflare_account_id}" = "*" })
      }],
      lookup(var.pipeline_token_other_policies, role, []),
    )
  }

  # Each permission a token would hold after the update, with the resources it
  # applies to: what pipeline_token_held, which the task read from the
  # platform, is compared to.
  pipeline_planned = {
    for role, policies in local.pipeline_policies : role => toset(flatten([
      for policy in policies : [
        for group in policy.permission_groups : "${jsonencode(jsondecode(policy.resources))}#${group.id}"
      ] if policy.effect == "allow"
    ]))
  }
}

data "cloudflare_account_api_token_permission_groups_list" "pipeline" {
  for_each = local.pipeline_permission_names

  account_id = var.cloudflare_account_id
  name       = urlencode(each.value)
}

resource "cloudflare_account_token" "pipeline" {
  for_each = local.pipeline_permissions

  account_id = var.cloudflare_account_id
  name       = each.key == "plan" ? "the pipeline reads the edge platform" : "the pipeline changes the edge platform"

  policies = local.pipeline_policies[each.key]

  lifecycle {
    prevent_destroy = true
    precondition {
      condition     = contains(keys(var.pipeline_token_ids), each.key)
      error_message = "The identifier of the ${each.key} token of the pipeline is not given: it is adopted, never created."
    }
    precondition {
      condition     = contains(keys(var.pipeline_token_held), each.key)
      error_message = "What the ${each.key} token holds today is not given: run mise run tokens:generate-inputs."
    }
    precondition {
      condition     = length(setsubtract(toset(lookup(var.pipeline_token_held, each.key, [])), local.pipeline_planned[each.key])) == 0
      error_message = "The ${each.key} token holds ${length(setsubtract(toset(lookup(var.pipeline_token_held, each.key, [])), local.pipeline_planned[each.key]))} permission(s) that neither pipeline-permissions.json nor pipeline_token_other_policies keeps: an update would strip them. Run mise run tokens:generate-inputs."
    }
  }
}
