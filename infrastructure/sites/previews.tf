# The previews of pull requests (ADR 0002 of services/sites): for each site that has them, a bucket of
# its own beside the live one, removed by age, and a token that reaches that bucket alone, in an
# Environment that only the default branch enters; and the entry of the preview host in the list of
# sites, which tells the Worker the binding and the days. The names come from shared/facts/sites.cue,
# generated into previews.generated.json.

locals {
  previews_source = jsondecode(file(coalesce(var.previews_file, "${path.module}/previews.generated.json")))
  previews        = local.previews_source.previews
  preview_days    = local.previews_source.days
  preview_secret  = local.previews_source.secrets

  preview_secrets = {
    for key, preview in local.previews : key => {
      (local.preview_secret.account)    = local.account_id
      (local.preview_secret.access_key) = cloudflare_account_token.preview[key].id
      (local.preview_secret.secret_key) = sha256(cloudflare_account_token.preview[key].value)
    }
  }
  preview_secret_pairs = {
    for pair in setproduct(keys(local.previews), values(local.preview_secret)) :
    "${pair[0]}/${pair[1]}" => { preview = pair[0], name = pair[1] }
  }
}

resource "cloudflare_r2_bucket" "preview" {
  for_each = local.previews

  account_id = local.account_id
  name       = each.value.bucket
  location   = "weur"
}

resource "cloudflare_r2_bucket_lifecycle" "preview" {
  for_each = local.previews

  account_id  = local.account_id
  bucket_name = cloudflare_r2_bucket.preview[each.key].name

  # Both transitions on the rule: the platform returns both, and one left out
  # shows as a change at every plan (skill using-cloudflare-r2, rule 8).
  rules = [{
    id         = "remove after ${local.preview_days} days"
    enabled    = true
    conditions = { prefix = "" }
    delete_objects_transition = {
      condition = { type = "Age", max_age = local.preview_days * 86400 }
    }
    abort_multipart_uploads_transition = {
      condition = { type = "Age", max_age = 86400 }
    }
  }]

  lifecycle {
    precondition {
      condition     = local.preview_days >= 1 && local.preview_days <= 14
      error_message = "A preview lives at most fourteen days (ADR 0002 of services/sites)."
    }
  }
}

# The token of the previews of one site: the objects of its preview bucket,
# and nothing else; the job of a pull request's preview never holds the live token.
resource "cloudflare_account_token" "preview" {
  provider = cloudflare.tokens
  for_each = local.previews

  account_id = local.account_id
  name       = "publishes the previews of the site ${each.key}"

  policies = [{
    effect            = "allow"
    permission_groups = [{ id = local.permission.bucket_items }]
    resources = jsonencode({
      "com.cloudflare.edge.r2.bucket.${local.account_id}_default_${cloudflare_r2_bucket.preview[each.key].name}" = "*"
    })
  }]

  lifecycle {
    precondition {
      condition     = cloudflare_r2_bucket.preview[each.key].name != each.value.live_bucket
      error_message = "The token of the previews of ${each.key} would reach its live bucket."
    }
  }
}

resource "github_repository_environment" "preview" {
  for_each = local.previews

  repository  = each.value.repository
  environment = each.value.environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "preview_from_main" {
  for_each = local.previews

  repository     = each.value.repository
  environment    = github_repository_environment.preview[each.key].environment
  branch_pattern = each.value.branch

  lifecycle {
    postcondition {
      condition     = self.branch_pattern == "main"
      error_message = "The deployment policy of the Environment of a preview is the main branch alone."
    }
  }
}

resource "github_actions_environment_variable" "preview_bucket" {
  for_each = local.previews

  repository    = each.value.repository
  environment   = github_repository_environment.preview[each.key].environment
  variable_name = each.value.variable
  value         = cloudflare_r2_bucket.preview[each.key].name
}

resource "github_actions_environment_secret" "preview" {
  for_each = local.preview_secret_pairs

  repository  = local.previews[each.value.preview].repository
  environment = github_repository_environment.preview[each.value.preview].environment
  secret_name = each.value.name
  value       = local.preview_secrets[each.value.preview][each.value.name]

  lifecycle {
    precondition {
      condition = (
        github_repository_environment_deployment_policy.preview_from_main[each.value.preview].branch_pattern == "main" &&
        github_repository_environment.preview[each.value.preview].deployment_branch_policy[0].custom_branch_policies &&
        !github_repository_environment.preview[each.value.preview].deployment_branch_policy[0].protected_branches
      )
      error_message = "A credential goes into an Environment only when its deployment policy admits the main branch alone."
    }
  }
}

# The entry of the preview host: the Worker serves pr-<number>.<host> from the
# bucket of this binding, and refuses a preview older than the days.
resource "cloudflare_workers_kv" "preview" {
  for_each = local.previews

  account_id   = local.account_id
  namespace_id = module.contract.registry_namespace_id
  key_name     = each.value.host
  value = jsonencode({
    binding = each.value.binding
    preview = true
    days    = local.preview_days
  })
}
