# The platform of the sites: the token and the Environment the repository of
# the Worker deploys with, and the one list of the sites. What a site has (its
# bucket, its token, its name, its entry in the list) is in its tenant's cell
# (ADR-0023).

locals {
  # The names of the permissions as the platform lists them.
  permissions = {
    worker_script = "Workers Scripts Write"
    worker_routes = "Workers Routes Write"
    account_read  = "Account Settings Read"
  }
  permission = {
    for key, name in local.permissions :
    key => one([for group in data.cloudflare_account_api_token_permission_groups_list.this[key].result : group.id if group.name == name])
  }
  account_id = module.contract.account_id
  account    = "com.cloudflare.api.account.${local.account_id}"
}

data "cloudflare_account_api_token_permission_groups_list" "this" {
  provider = cloudflare.tokens
  for_each = local.permissions

  account_id = local.account_id
  name       = urlencode(each.value)
}

# The token the repository of the Worker deploys with: the Worker, and no
# bucket: a binding needs no permission on what it binds.
resource "cloudflare_account_token" "deploy" {
  provider = cloudflare.tokens

  account_id = local.account_id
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
  repository  = module.contract.worker_repository
  environment = module.contract.sites_environment

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "deploy_from_main" {
  repository     = module.contract.worker_repository
  environment    = github_repository_environment.deploy.environment
  branch_pattern = "main"
}

resource "github_actions_environment_secret" "deploy_account" {
  repository  = module.contract.worker_repository
  environment = github_repository_environment.deploy.environment
  secret_name = "CLOUDFLARE_ACCOUNT_ID"
  value       = local.account_id
}

resource "github_actions_environment_secret" "deploy_token" {
  repository  = module.contract.worker_repository
  environment = github_repository_environment.deploy.environment
  secret_name = "CLOUDFLARE_API_TOKEN"
  value       = cloudflare_account_token.deploy.value
}

# The one list of the sites, written where the Workers read it. The Worker of
# the sites and the Worker of the status pages read it; nothing else keeps a
# list of the sites. Each tenant's cell writes the entries of its own sites.
resource "cloudflare_workers_kv_namespace" "registry" {
  account_id = local.account_id
  title      = module.contract.registry_title
}

# What the contract says is read back from the platform: a difference fails
# the plan, so a cell never writes into a list that is not the real one.
data "cloudflare_workers_kv_namespace" "contract" {
  account_id   = local.account_id
  namespace_id = module.contract.registry_namespace_id

  lifecycle {
    postcondition {
      condition     = self.title == module.contract.registry_title
      error_message = "The registry of the platform contract is not the registry the platform holds."
    }
  }
}
