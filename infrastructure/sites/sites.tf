# One bucket for each site, and one token that reads and writes that bucket
# alone: the repository of a site can publish and roll back its own site
# and cannot touch another (the decision is ADR 0001 of the repository
# `sites`).

locals {
  # The names of the permissions as the platform lists them.
  permissions = {
    bucket_items  = "Workers R2 Storage Bucket Item Write"
    worker_script = "Workers Scripts Write"
    worker_routes = "Workers Routes Write"
    account_read  = "Account Settings Read"
  }
  permission = {
    for key, name in local.permissions :
    key => one([for group in data.cloudflare_account_api_token_permission_groups_list.this[key].result : group.id if group.name == name])
  }
  account = "com.cloudflare.api.account.${var.account_id}"
}

data "cloudflare_account_api_token_permission_groups_list" "this" {
  provider = cloudflare.tokens
  for_each = local.permissions

  account_id = var.account_id
  name       = urlencode(each.value)
}

resource "cloudflare_r2_bucket" "site" {
  for_each = var.sites

  account_id = var.account_id
  name       = each.value.bucket
  location   = "weur"
}

resource "cloudflare_account_token" "publish" {
  provider = cloudflare.tokens
  for_each = var.sites

  account_id = var.account_id
  name       = "publishes the site ${each.key}"

  policies = [{
    effect            = "allow"
    permission_groups = [{ id = local.permission.bucket_items }]
    resources = jsonencode({
      "com.cloudflare.edge.r2.bucket.${var.account_id}_default_${cloudflare_r2_bucket.site[each.key].name}" = "*"
    })
  }]
}

# What the action that publishes reads in the repository of the site. The
# storage interface takes the identifier of the token as the key and a
# digest of its value as the secret.
locals {
  secrets = {
    for key, site in var.sites : key => {
      R2_ACCOUNT_ID        = var.account_id
      R2_ACCESS_KEY_ID     = cloudflare_account_token.publish[key].id
      R2_SECRET_ACCESS_KEY = sha256(cloudflare_account_token.publish[key].value)
    }
  }
  secret_names = toset(["R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY"])

  in_repository  = { for key, site in var.sites : key => site if site.environment == null }
  in_environment = { for key, site in var.sites : key => site if site.environment != null }
}

resource "github_actions_variable" "bucket" {
  for_each = local.in_repository

  repository    = each.value.repository
  variable_name = "SITE_BUCKET"
  value         = cloudflare_r2_bucket.site[each.key].name
}

resource "github_actions_secret" "account" {
  for_each = local.in_repository

  repository  = each.value.repository
  secret_name = "R2_ACCOUNT_ID"
  value       = local.secrets[each.key].R2_ACCOUNT_ID
}

resource "github_actions_secret" "access_key" {
  for_each = local.in_repository

  repository  = each.value.repository
  secret_name = "R2_ACCESS_KEY_ID"
  value       = local.secrets[each.key].R2_ACCESS_KEY_ID
}

resource "github_actions_secret" "secret_key" {
  for_each = local.in_repository

  repository  = each.value.repository
  secret_name = "R2_SECRET_ACCESS_KEY"
  value       = local.secrets[each.key].R2_SECRET_ACCESS_KEY
}

# The same, for a site that keeps its token in an Environment: a job enters
# it only from the default branch, so a workflow of a branch cannot publish
# (a condition written in a workflow could be edited by that branch).
resource "github_repository_environment" "site" {
  for_each = local.in_environment

  repository  = each.value.repository
  environment = each.value.environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "site_from_main" {
  for_each = local.in_environment

  repository     = each.value.repository
  environment    = github_repository_environment.site[each.key].environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "bucket" {
  for_each = local.in_environment

  repository    = each.value.repository
  environment   = github_repository_environment.site[each.key].environment
  variable_name = "SITE_BUCKET"
  value         = cloudflare_r2_bucket.site[each.key].name
}

resource "github_actions_environment_secret" "site" {
  for_each = { for pair in setproduct(keys(local.in_environment), local.secret_names) : "${pair[0]}/${pair[1]}" => { site = pair[0], name = pair[1] } }

  repository  = var.sites[each.value.site].repository
  environment = github_repository_environment.site[each.value.site].environment
  secret_name = each.value.name
  value       = local.secrets[each.value.site][each.value.name]
}

# The name a site answers at is attached to the Worker here, by the token
# that applies: the token of the repository of the Worker was refused it.
# The platform makes the record and the certificate of the name itself.
resource "cloudflare_workers_custom_domain" "site" {
  for_each = var.sites

  account_id = var.account_id
  zone_id    = one([for zone, id in var.zones : id if each.value.hostname == zone || endswith(each.value.hostname, ".${zone}")])
  hostname   = each.value.hostname
  service    = var.worker_name
}

# The token the repository of the Worker deploys with: the Worker, and no
# bucket: a binding needs no permission on what it binds.
resource "cloudflare_account_token" "deploy" {
  provider = cloudflare.tokens

  account_id = var.account_id
  name       = "deploys the Worker of the sites"

  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.permission.worker_script },
        { id = local.permission.account_read },
      ]
      resources = jsonencode({ (local.account) = "*" })
    },
    {
      effect            = "allow"
      permission_groups = [{ id = local.permission.worker_routes }]
      resources         = jsonencode({ (local.account) = { "com.cloudflare.api.account.zone.*" = "*" } })
    },
  ]
}

# The Environment the deploy of the Worker enters: only the default branch
# enters it, because a workflow run on any ref runs that ref's own file and a
# condition written in it cannot keep a credential from a branch. The
# credentials of the deploy are its secrets.
resource "github_repository_environment" "deploy" {
  repository  = var.worker_repository
  environment = var.worker_environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "deploy_from_main" {
  repository     = var.worker_repository
  environment    = github_repository_environment.deploy.environment
  branch_pattern = "main"

  lifecycle {
    postcondition {
      condition     = self.branch_pattern == "main"
      error_message = "The deployment policy of the deploy Environment is the main branch alone."
    }
  }
}

resource "github_actions_environment_secret" "deploy_account" {
  repository  = var.worker_repository
  environment = github_repository_environment.deploy.environment
  secret_name = "CLOUDFLARE_ACCOUNT_ID"
  value       = var.account_id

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

resource "github_actions_environment_secret" "deploy_token" {
  repository  = var.worker_repository
  environment = github_repository_environment.deploy.environment
  secret_name = "CLOUDFLARE_API_TOKEN"
  value       = cloudflare_account_token.deploy.value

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

# The one list of the sites, written where the Workers read it: each name a
# site answers at, with its repository, the binding of its bucket and
# whether it has a status page. The Worker of the sites and the Worker of
# the status pages read it; nothing else keeps a list of the sites.
resource "cloudflare_workers_kv_namespace" "registry" {
  account_id = var.account_id
  title      = "sites"
}

resource "cloudflare_workers_kv" "site" {
  for_each = var.sites

  account_id   = var.account_id
  namespace_id = cloudflare_workers_kv_namespace.registry.id
  key_name     = each.value.hostname
  value = jsonencode({
    repository = "cocreiamo/${each.value.repository}"
    bucket     = each.value.bucket
    binding    = upper(replace(each.value.bucket, "-", "_"))
    status     = each.value.status
  })
  # The same, returned with the names when the list is read whole, so that
  # a Worker reads every site with one call per thousand.
  metadata = jsonencode({
    repository = "cocreiamo/${each.value.repository}"
    binding    = upper(replace(each.value.bucket, "-", "_"))
    status     = each.value.status
  })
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
