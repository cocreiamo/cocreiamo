# The portal of the organization (services/backstage): a Worker that fronts one container of Backstage, at a name
# that only the company's Google sign-in reaches. This unit writes the Access application, the name and the token
# its repository deploys the Worker with; it gives Backstage no right: the portal is a window on git and holds
# no Cloudflare write token.

locals {
  account_id = module.contract.account_id
  account    = "com.cloudflare.api.account.${local.account_id}"

  # The names of the permissions as the platform lists them. The one of the containers is not verified against
  # the list the platform returns: a plan that does not find it stops at the precondition of the token.
  permissions = {
    worker_script = "Workers Scripts Write"
    account_read  = "Account Settings Read"
    containers    = "Cloudchamber Write"
  }
  permission = {
    for key, name in local.permissions :
    key => one([for group in data.cloudflare_account_api_token_permission_groups_list.this[key].result : group.id if group.name == name])
  }
}

data "cloudflare_account_api_token_permission_groups_list" "this" {
  provider = cloudflare.tokens
  for_each = local.permissions

  account_id = local.account_id
  name       = urlencode(each.value)
}

# The sign-in of the company, which exists already (the Google client of the organization, made in the browser):
# the application reuses it and creates no second identity provider.
data "cloudflare_zero_trust_access_identity_providers" "this" {
  account_id = local.account_id
}

data "cloudflare_zones" "this" {
  name = var.zone_name
}

locals {
  google_providers = [for provider in data.cloudflare_zero_trust_access_identity_providers.this.result : provider.id if provider.type == "google"]
  zone_id          = one([for zone in data.cloudflare_zones.this.result : zone.id])
}

resource "cloudflare_zero_trust_access_policy" "members" {
  account_id = local.account_id
  name       = "Members of the company's Google Workspace (Backstage)"
  decision   = "allow"
  include    = [{ email_domain = { domain = var.member_email_domain } }]
}

resource "cloudflare_zero_trust_access_application" "backstage" {
  account_id                = local.account_id
  name                      = "Backstage"
  type                      = "self_hosted"
  domain                    = var.hostname
  session_duration          = "24h"
  allowed_idps              = local.google_providers
  auto_redirect_to_identity = true
  policies                  = [{ id = cloudflare_zero_trust_access_policy.members.id, precedence = 1 }]

  lifecycle {
    precondition {
      condition     = length(local.google_providers) == 1
      error_message = "The account has not exactly one Google sign-in for Access: the application reuses it and creates none."
    }
  }
}

# The name of the Worker. The Worker exists after its first deploy; the name is attached after it.
resource "cloudflare_workers_custom_domain" "backstage" {
  account_id = local.account_id
  zone_id    = local.zone_id
  hostname   = var.hostname
  service    = module.contract.backstage_worker
}

# The token the repository of the Worker deploys with: the Worker and its container; no bucket, no zone, no Access.
resource "cloudflare_account_token" "deploy" {
  provider = cloudflare.tokens

  account_id = local.account_id
  name       = "deploys the Worker of Backstage"

  policies = [{
    effect = "allow"
    permission_groups = [
      { id = local.permission.worker_script },
      { id = local.permission.account_read },
      { id = local.permission.containers },
    ]
    resources = jsonencode({ (local.account) = "*" })
  }]

  lifecycle {
    precondition {
      condition     = alltrue([for id in values(local.permission) : id != null])
      error_message = "The platform lists no permission under one of the names of local.permissions."
    }
  }
}

locals {
  secrets = {
    CLOUDFLARE_ACCOUNT_ID = local.account_id
    CLOUDFLARE_API_TOKEN  = cloudflare_account_token.deploy.value
  }
}

# The Environment the deploy of the Worker enters: only the default branch enters it, because a workflow run on
# any ref runs that ref's own file and a condition written in it cannot keep a credential from a branch.
resource "github_repository_environment" "deploy" {
  repository  = module.contract.worker_repository
  environment = module.contract.backstage_environment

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

# The audience of the application: Backstage verifies the token of Access against it. It identifies, it grants
# nothing; it is set by hand as the secret CLOUDFLARE_ACCESS_AUDIENCE of the Worker.
output "access_audience" {
  description = "The audience tag of the Access application of Backstage."
  value       = cloudflare_zero_trust_access_application.backstage.aud
}
