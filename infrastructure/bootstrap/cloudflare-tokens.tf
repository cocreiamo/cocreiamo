# The two tokens the pipeline holds at the edge platform: the one that reads
# when a plan is made and the one that changes when a plan is applied
# (ADR-0005). They exist and are adopted. Each holds the permissions of the
# account listed here, plus what `pipeline_token_other_policies` names; an
# update replaces the whole token, so a plan of this unit is read before it is
# applied. A missing permission is a line here, applied by the founder, and no
# value is ever in the code. A permission of a zone or of a bucket needs its
# resources named and goes to `pipeline_token_other_policies`.

locals {
  pipeline_permissions = {
    plan = [
      "Account API Tokens Read",
      "Workers Scripts Read",
      "D1 Read",
      "Queues Read",
      "Workers KV Storage Read",
      # The daily read of the account audit log (decision 2026-12-04-the-read-only-edge-token-reads-the-audit-log).
      "Account Settings Read",
    ]
    apply = [
      "Workers R2 Storage Write",
      "Workers Scripts Write",
      "D1 Write",
      "Queues Write",
      "Workers KV Storage Write",
    ]
  }
  pipeline_permission_names = toset(flatten(values(local.pipeline_permissions)))
  pipeline_permission = {
    for name in local.pipeline_permission_names :
    name => one([for group in data.cloudflare_account_api_token_permission_groups_list.pipeline[name].result : group.id if group.name == name])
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

  policies = concat(
    [{
      effect            = "allow"
      permission_groups = [for name in each.value : { id = local.pipeline_permission[name] }]
      resources         = jsonencode({ "com.cloudflare.api.account.${var.cloudflare_account_id}" = "*" })
    }],
    lookup(var.pipeline_token_other_policies, each.key, []),
  )

  lifecycle {
    prevent_destroy = true
    precondition {
      condition     = contains(keys(var.pipeline_token_ids), each.key)
      error_message = "The identifier of the ${each.key} token of the pipeline is not given: it is adopted, never created."
    }
  }
}
