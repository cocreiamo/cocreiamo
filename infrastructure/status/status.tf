# One monitor for every site (ADR-0017): a scheduled Worker puts the checks
# in a queue, keeps in a database only what changes, and serves each site's
# page at status.<site>. No data of the checks is kept in a repository.

locals {
  # The names of the permissions as the platform lists them.
  permissions = {
    worker_script = "Workers Scripts Write"
    account_read  = "Account Settings Read"
    database      = "D1 Write"
    queue         = "Queues Write"
  }
  permission = {
    for key, name in local.permissions :
    key => one([for group in data.cloudflare_account_api_token_permission_groups_list.this[key].result : group.id if group.name == name])
  }
}

data "cloudflare_account_api_token_permission_groups_list" "this" {
  provider = cloudflare.tokens
  for_each = local.permissions

  account_id = var.account_id
  name       = urlencode(each.value)
}

resource "cloudflare_d1_database" "status" {
  account_id            = var.account_id
  name                  = "status"
  primary_location_hint = "weur"
  # Said, not left to the platform: left out, every plan shows the database
  # changing.
  read_replication = { mode = "disabled" }
}

resource "cloudflare_queue" "checks" {
  account_id = var.account_id
  queue_name = "status-checks"
}

# The token the repository of the Worker deploys with: the Worker, its
# database (the migrations of its tables) and its queue; no bucket, no zone.
resource "cloudflare_account_token" "deploy" {
  provider = cloudflare.tokens

  account_id = var.account_id
  name       = "deploys the Worker of the status pages"

  policies = [{
    effect = "allow"
    permission_groups = [
      { id = local.permission.worker_script },
      { id = local.permission.account_read },
      { id = local.permission.database },
      { id = local.permission.queue },
    ]
    resources = jsonencode({ "com.cloudflare.api.account.${var.account_id}" = "*" })
  }]
}

locals {
  secrets = {
    CLOUDFLARE_ACCOUNT_ID = var.account_id
    CLOUDFLARE_API_TOKEN  = cloudflare_account_token.deploy.value
  }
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

resource "github_actions_environment_secret" "worker" {
  for_each = toset(keys(local.secrets))

  repository  = var.worker_repository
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

# The page of a site answers at status.<site>, served by the Worker.
resource "cloudflare_workers_custom_domain" "page" {
  for_each = var.hostnames

  account_id = var.account_id
  zone_id    = one([for zone, id in var.zones : id if each.value == zone || endswith(each.value, ".${zone}")])
  hostname   = "status.${each.value}"
  service    = var.worker_name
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
