# The metering ledger (decision 2026-12-10-the-metering-ledger-starts-now).
# Its records are never changed or deleted: the lock refuses an overwrite and a
# delete of any object for ever, whatever the token. An administrator of the
# account can still remove the lock rule (R2 has no lock that binds its owner,
# unlike a locked retention of Google Cloud Storage); the identity of the
# pipeline cannot, since its token holds the objects of the bucket and nothing
# of its configuration.

locals {
  item_write     = "Workers R2 Storage Bucket Item Write"
  analytics_read = "Account Analytics Read"

  # infrastructure/names/names.cue, generated into names.generated.json
  names = jsondecode(file("${path.module}/names.generated.json"))

  write_permission     = one([for group in data.cloudflare_account_api_token_permission_groups_list.item_write.result : group.id if group.name == local.item_write])
  analytics_permission = one([for group in data.cloudflare_account_api_token_permission_groups_list.analytics_read.result : group.id if group.name == local.analytics_read])
}

data "cloudflare_account_api_token_permission_groups_list" "item_write" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = urlencode(local.item_write)
}

data "cloudflare_account_api_token_permission_groups_list" "analytics_read" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = urlencode(local.analytics_read)
}

resource "cloudflare_r2_bucket" "ledger" {
  account_id = local.account_id
  name       = local.names.bucket
  location   = "weur"

  lifecycle {
    prevent_destroy = true
  }
}

# One rule, on every object, without end: an object can be added, never
# replaced or deleted. A bucket with a rule cannot be emptied or removed.
resource "cloudflare_r2_bucket_lock" "ledger" {
  account_id  = local.account_id
  bucket_name = cloudflare_r2_bucket.ledger.name

  rules = [{
    id      = "records are never changed or deleted"
    enabled = true
    prefix  = ""
    condition = {
      type = "Indefinite"
    }
  }]

  lifecycle {
    prevent_destroy = true
  }
}

# The token of the workflow: the objects of this bucket, and nothing else.
# Under the lock its writes can only add.
resource "cloudflare_account_token" "ledger" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = "appends to the metering ledger"

  policies = [{
    effect            = "allow"
    permission_groups = [{ id = local.write_permission }]
    resources = jsonencode({
      "com.cloudflare.edge.r2.bucket.${local.account_id}_default_${cloudflare_r2_bucket.ledger.name}" = "*"
    })
  }]
}

# The token that reads the usage of the Workers and buckets of the account
# through the analytics, and nothing else.
resource "cloudflare_account_token" "analytics" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = "reads the analytics for the metering ledger"

  policies = [{
    effect            = "allow"
    permission_groups = [{ id = local.analytics_permission }]
    resources = jsonencode({
      "com.cloudflare.api.account.${local.account_id}" = "*"
    })
  }]
}

locals {
  secrets = {
    (local.names.secrets.account)    = local.account_id
    (local.names.secrets.access_key) = cloudflare_account_token.ledger.id
    (local.names.secrets.secret_key) = sha256(cloudflare_account_token.ledger.value)
    (local.names.secrets.analytics)  = cloudflare_account_token.analytics.value
  }
}

# Only the default branch enters the Environment: a workflow run on any ref
# runs that ref's own file and a condition written in it cannot keep a
# credential from a branch.
resource "github_repository_environment" "ledger" {
  repository  = local.names.repository
  environment = local.names.environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "main" {
  repository     = local.names.repository
  environment    = github_repository_environment.ledger.environment
  branch_pattern = "main"
}

resource "github_actions_environment_secret" "ledger" {
  for_each = nonsensitive(toset(keys(local.secrets)))

  repository  = local.names.repository
  environment = github_repository_environment.ledger.environment
  secret_name = each.key
  value       = local.secrets[each.key]

  lifecycle {
    precondition {
      condition = (
        github_repository_environment_deployment_policy.main.branch_pattern == "main" &&
        github_repository_environment.ledger.deployment_branch_policy[0].custom_branch_policies &&
        !github_repository_environment.ledger.deployment_branch_policy[0].protected_branches
      )
      error_message = "A credential goes into an Environment only when its deployment policy admits the main branch alone."
    }
  }
}

resource "github_actions_environment_variable" "bucket" {
  repository    = local.names.repository
  environment   = github_repository_environment.ledger.environment
  variable_name = "R2_BUCKET"
  value         = cloudflare_r2_bucket.ledger.name
}

# The App is created by the founder in the browser (configured-by-hand.yaml);
# until then the workflow fails at its first step, which says so.
resource "github_actions_environment_variable" "app" {
  count = var.app_client_id == "" ? 0 : 1

  repository    = local.names.repository
  environment   = github_repository_environment.ledger.environment
  variable_name = "LEDGER_APP_CLIENT_ID"
  value         = var.app_client_id
}
