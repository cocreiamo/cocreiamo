# The platform of the sites: the token and the Environment the repository of
# the Worker deploys with, and the one list of the sites. What a site has (its
# bucket, its token, its name, its entry in the list) is in its tenant's cell
# (ADR-0022).

locals {
  # The Environment of the deploy and the names of its two secrets, from facts.secretSets.workerDeploy
  # (infrastructure/names/names.cue, generated into deploy.generated.json).
  deploy = jsondecode(file("${path.module}/deploy.generated.json"))

  # The names of the permissions as the platform lists them.
  permissions = {
    worker_script = "Workers Scripts Write"
    worker_routes = "Workers Routes Write"
    account_read  = "Account Settings Read"
    bucket_items  = "Workers R2 Storage Bucket Item Write"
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
  branch_pattern = local.deploy.branch

  lifecycle {
    postcondition {
      condition     = self.branch_pattern == "main"
      error_message = "The deployment policy of the deploy Environment is the main branch alone."
    }
  }
}

resource "github_actions_environment_secret" "deploy_account" {
  repository  = module.contract.worker_repository
  environment = github_repository_environment.deploy.environment
  secret_name = local.deploy.secrets.account
  value       = local.account_id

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
  repository  = module.contract.worker_repository
  environment = github_repository_environment.deploy.environment
  secret_name = local.deploy.secrets.token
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

# The one list of the sites, written where the Workers read it. The Worker of
# the sites and the Worker of the status pages read it; nothing else keeps a
# list of the sites. Each tenant's cell writes the entries of its own sites.
resource "cloudflare_workers_kv_namespace" "registry" {
  account_id = local.account_id
  title      = module.contract.registry_title
}

# What the contract says is read back from the platform: a difference fails
# the plan, so a cell never writes into a list that is not the real one.
# tflint-ignore: terraform_unused_declarations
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
