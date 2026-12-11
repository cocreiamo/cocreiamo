# The bucket, read by anyone at a name of ours and written only with the
# credentials the Worker gives (ADR-0015).

locals {
  # The names of the permissions as the platform lists them.
  permissions = {
    bucket_items  = "Workers R2 Storage Bucket Item Write"
    worker_script = "Workers Scripts Write"
    account_read  = "Account Settings Read"
    bucket_read   = "Workers R2 Storage Read"
  }
  permission = {
    for key, name in local.permissions :
    key => one([for group in data.cloudflare_account_api_token_permission_groups_list.this[key].result : group.id if group.name == name])
  }
  zone = one([for zone, id in var.zones : id if var.hostname == zone || endswith(var.hostname, ".${zone}")])
}

data "cloudflare_account_api_token_permission_groups_list" "this" {
  provider = cloudflare.tokens
  for_each = local.permissions

  account_id = local.account_id
  name       = urlencode(each.value)
}

resource "cloudflare_r2_bucket" "cache" {
  account_id = local.account_id
  name       = var.bucket
  location   = "weur"
}

# What a build stored is removed by age: the storage does not know when a
# file was last read.
resource "cloudflare_r2_bucket_lifecycle" "cache" {
  account_id  = local.account_id
  bucket_name = cloudflare_r2_bucket.cache.name

  # Each rule states both what it removes and when an upload in parts that
  # was never completed is abandoned: the platform returns both for every
  # rule, and one left out shows as a change at every plan.
  rules = [
    for prefix, days in var.days : {
      id         = "remove ${trimsuffix(prefix, "/")} after ${days} days"
      enabled    = true
      conditions = { prefix = prefix }
      delete_objects_transition = {
        condition = { type = "Age", max_age = days * 86400 }
      }
      abort_multipart_uploads_transition = {
        condition = { type = "Age", max_age = 86400 }
      }
    }
  ]
}

resource "cloudflare_r2_custom_domain" "cache" {
  account_id  = local.account_id
  bucket_name = cloudflare_r2_bucket.cache.name
  zone_id     = local.zone
  domain      = var.hostname
  enabled     = true
  min_tls     = "1.2"
}

# The name at which a job asks the Worker for credentials: another name
# than the bucket's, so that reading never passes through the Worker.
resource "cloudflare_workers_custom_domain" "credentials" {
  account_id = local.account_id
  zone_id    = one([for zone, id in var.zones : id if var.credentials_hostname == zone || endswith(var.credentials_hostname, ".${zone}")])
  hostname   = var.credentials_hostname
  service    = var.worker_name
}

# The token from which the Worker derives the credentials it gives: it
# reads and writes the objects of this bucket and nothing else. The storage
# interface takes its identifier as the key and a digest of its value as
# the secret.
resource "cloudflare_account_token" "parent" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = "the Worker of the build cache derives credentials from it"

  policies = [{
    effect            = "allow"
    permission_groups = [{ id = local.permission.bucket_items }]
    resources = jsonencode({
      "com.cloudflare.edge.r2.bucket.${local.account_id}_default_${cloudflare_r2_bucket.cache.name}" = "*"
    })
  }]
}

# The token the repository of the Worker deploys with: the Worker, and a
# read of the bucket it binds, as the token of the status Worker holds its
# database and queue; it writes no object (the bucket is read by anyone).
resource "cloudflare_account_token" "deploy" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = "deploys the Worker of the build cache"

  policies = [{
    effect = "allow"
    permission_groups = [
      { id = local.permission.worker_script },
      { id = local.permission.account_read },
      { id = local.permission.bucket_read },
    ]
    resources = jsonencode({ "com.cloudflare.api.account.${local.account_id}" = "*" })
  }]
}

# What the repository of the Worker reads when it deploys: its own token,
# and the three values it stores in the Worker as secrets.
locals {
  secrets = {
    CLOUDFLARE_ACCOUNT_ID       = local.account_id
    CLOUDFLARE_API_TOKEN        = cloudflare_account_token.deploy.value
    R2_ACCOUNT_ID               = local.account_id
    R2_PARENT_ACCESS_KEY_ID     = cloudflare_account_token.parent.id
    R2_PARENT_SECRET_ACCESS_KEY = sha256(cloudflare_account_token.parent.value)
  }
}

# The Environment the deploy of the Worker enters: only the default branch
# enters it, because a workflow run on any ref runs that ref's own file and a
# condition written in it cannot keep a credential from a branch. The
# credentials of the deploy are its secrets.
resource "github_repository_environment" "deploy" {
  repository  = module.contract.worker_repository
  environment = var.worker_environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "deploy_from_main" {
  repository     = module.contract.worker_repository
  environment    = github_repository_environment.deploy.environment
  branch_pattern = "main"

  lifecycle {
    postcondition {
      condition     = self.branch_pattern == "main"
      error_message = "The deployment policy of the deploy Environment is the main branch alone."
    }
  }
}

resource "github_actions_environment_secret" "worker" {
  for_each = toset(keys(local.secrets))

  repository  = module.contract.worker_repository
  environment = github_repository_environment.deploy.environment
  secret_name = each.key
  value       = local.secrets[each.key]

  lifecycle {
    precondition {
      condition = (
        github_repository_environment_deployment_policy.deploy_from_main.branch_pattern == "main" &&
        github_repository_environment.deploy.deployment_branch_policy[0].custom_branch_policies &&
        !github_repository_environment.deploy.deployment_branch_policy[0].protected_branches
      )
      error_message = "A credential goes into an Environment only when its deployment policy admits the main branch alone."
    }
  }
}

# The boundary between this unit and the repository of the Worker: the
# credentials of the deploy sit in an Environment that only the default
# branch enters. A check reports it at every plan, whatever the secrets do.
check "deploy_environment_admits_main_only" {
  assert {
    condition = (
      github_repository_environment_deployment_policy.deploy_from_main.branch_pattern == "main" &&
      github_repository_environment.deploy.deployment_branch_policy[0].custom_branch_policies
    )
    error_message = "The Environment of the deploy admits more than the main branch."
  }
}
