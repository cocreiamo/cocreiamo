# The Environments below take their repository, their name, their branch and their variables from
# infrastructure/names/names.cue (written once, generated into environments.generated.json): no name
# of a repository or of an Environment is written in this file.
locals {
  generated = jsondecode(file("${path.module}/environments.generated.json"))
  env       = local.generated.environments
}

# Where the monorepo proposes updates to the others (ADR-0016): the job
# that runs the tool enters this Environment only from the default branch,
# and finds there the App that opens the pull requests. Its key is handed
# over by the pipeline (secrets/handovers); its identifier grants nothing.
resource "github_repository_environment" "updates" {
  repository  = local.env["updates"].repository
  environment = local.env["updates"].name

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "updates_from_main" {
  repository     = local.env["updates"].repository
  environment    = github_repository_environment.updates.environment
  branch_pattern = local.env["updates"].branch
}

resource "github_actions_environment_variable" "updates_app" {
  repository    = local.env["updates"].repository
  environment   = github_repository_environment.updates.environment
  variable_name = one(keys(local.env["updates"].variables))
  value         = local.env["updates"].variables["BOT_APP_CLIENT_ID"]
}

# The daily read of the audit log of the edge platform (requirement
# edgeAuditArchiveIsKeptFourHundredDaysInEurope): the identity that may add an
# object to the 400-day archive is reached from this Environment on the main
# branch alone, so a pull request cannot write there. The identity is federated
# in infrastructure/bootstrap; the name below is the one it has there.
resource "github_repository_environment" "audit_archive" {
  repository  = local.env["audit-archive"].repository
  environment = local.env["audit-archive"].name

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "audit_archive_from_main" {
  repository     = local.env["audit-archive"].repository
  environment    = github_repository_environment.audit_archive.environment
  branch_pattern = var.audit_archive_branch
}

resource "github_actions_environment_variable" "audit_archive_identity" {
  repository    = local.env["audit-archive"].repository
  environment   = github_repository_environment.audit_archive.environment
  variable_name = one(keys(local.env["audit-archive"].variables))
  value         = "pipeline-audit@${var.platform_project}.iam.gserviceaccount.com"
}

# Where the private monorepo mirrors the client sites to their own
# repositories (Copybara): the App that proposes updates writes contents and
# workflow files there, so its key is read only from the default branch.
# Its key is handed over by the pipeline (secrets/handovers).
resource "github_repository_environment" "client_sites" {
  repository  = local.env["client-sites"].repository
  environment = local.env["client-sites"].name

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "client_sites_from_main" {
  repository     = local.env["client-sites"].repository
  environment    = github_repository_environment.client_sites.environment
  branch_pattern = local.env["client-sites"].branch
}

resource "github_actions_environment_variable" "client_sites_app" {
  repository    = local.env["client-sites"].repository
  environment   = github_repository_environment.client_sites.environment
  variable_name = one(keys(local.env["client-sites"].variables))
  value         = local.env["client-sites"].variables["BOT_APP_CLIENT_ID"]
}

# Where the monorepo mirrors a component to its own public repository
# (Copybara, from the component's green ref): the App that proposes updates
# writes the contents of the mirror, so its key is read only from the
# default branch. Its key is handed over by the pipeline (secrets/handovers).
resource "github_repository_environment" "mirror" {
  repository  = local.env["mirror"].repository
  environment = local.env["mirror"].name

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "mirror_from_main" {
  repository     = local.env["mirror"].repository
  environment    = github_repository_environment.mirror.environment
  branch_pattern = local.env["mirror"].branch
}

resource "github_actions_environment_variable" "mirror_app" {
  repository    = local.env["mirror"].repository
  environment   = github_repository_environment.mirror.environment
  variable_name = one(keys(local.env["mirror"].variables))
  value         = local.env["mirror"].variables["BOT_APP_CLIENT_ID"]
}

# Where the private monorepo deploys a site: one Environment per site, each
# entered only from the main branch, so that the credentials of a site's
# server are read by no other branch. A client site is named by its tenant's
# codename (ADR-0011), the personal site by what its Environment does. A job
# that names an Environment that does not exist creates it open to every
# branch, so these exist before any workflow uses them.
locals {
  private_site_environments = toset(local.generated.private_site_deploy)
}

resource "github_repository_environment" "private_site_deploy" {
  for_each = local.private_site_environments

  repository  = local.generated.private_repository
  environment = each.key

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "private_site_deploy_from_main" {
  for_each = github_repository_environment.private_site_deploy

  repository     = each.value.repository
  environment    = each.value.environment
  branch_pattern = var.private_site_deploy_branch

  lifecycle {
    postcondition {
      condition     = self.branch_pattern == "main"
      error_message = "The deployment policy of a site Environment is the main branch alone."
    }
  }
}
