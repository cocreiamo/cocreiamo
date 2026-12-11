# The weekly restore drill (requirement theRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches): it
# downloads the latest backup of the organization and opens it with the age identity, which it reaches by
# federation (infrastructure/bootstrap/restore-drill.tf). The token of the nightly backup writes and cannot
# read, so the drill has a token of its own that reads the objects of that one bucket and writes none, in an
# Environment that only the main branch enters.

locals {
  drill = local.names.restore_drill
  drill_secrets = {
    R2_ACCOUNT_ID        = local.account_id
    R2_ACCESS_KEY_ID     = cloudflare_account_token.restore_drill.id
    R2_SECRET_ACCESS_KEY = sha256(cloudflare_account_token.restore_drill.value)
  }
}

data "cloudflare_account_api_token_permission_groups_list" "item_read" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = urlencode(local.item_read)
}

resource "cloudflare_account_token" "restore_drill" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = "reads the latest backup of ${local.drill.reads} for the restore drill"

  policies = [{
    effect            = "allow"
    permission_groups = [{ id = local.read_permission }]
    resources = jsonencode({
      "com.cloudflare.edge.r2.bucket.${local.account_id}_default_${cloudflare_r2_bucket.backup[local.drill.reads].name}" = "*"
    })
  }]
}

resource "github_repository_environment" "restore_drill" {
  repository  = local.drill.repository
  environment = local.drill.environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "restore_drill_from_main" {
  repository     = local.drill.repository
  environment    = github_repository_environment.restore_drill.environment
  branch_pattern = var.restore_drill_branch

  lifecycle {
    postcondition {
      condition     = self.branch_pattern == "main"
      error_message = "The deployment policy of the Environment of the restore drill is the main branch alone."
    }
  }
}

resource "github_actions_environment_secret" "restore_drill" {
  for_each = local.secret_names

  repository  = local.drill.repository
  environment = github_repository_environment.restore_drill.environment
  secret_name = each.key
  value       = local.drill_secrets[each.key]

  lifecycle {
    precondition {
      condition = (
        github_repository_environment_deployment_policy.restore_drill_from_main.branch_pattern == "main" &&
        github_repository_environment.restore_drill.deployment_branch_policy[0].custom_branch_policies &&
        !github_repository_environment.restore_drill.deployment_branch_policy[0].protected_branches
      )
      error_message = "A credential goes into an Environment only when its deployment policy admits the main branch alone."
    }
  }
}

resource "github_actions_environment_variable" "restore_drill" {
  for_each = {
    R2_BUCKET              = cloudflare_r2_bucket.backup[local.drill.reads].name
    GOOGLE_SERVICE_ACCOUNT = "${local.drill.service_account}@${local.drill.project}.iam.gserviceaccount.com"
  }

  repository    = local.drill.repository
  environment   = github_repository_environment.restore_drill.environment
  variable_name = each.key
  value         = each.value
}
