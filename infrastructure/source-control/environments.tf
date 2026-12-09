# Where the monorepo proposes updates to the others (ADR-0016): the job
# that runs the tool enters this Environment only from the default branch,
# and finds there the App that opens the pull requests. Its key is handed
# over by the pipeline (secrets/handovers); its identifier grants nothing.
resource "github_repository_environment" "updates" {
  repository  = "cocreiamo"
  environment = "updates"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "updates_from_main" {
  repository     = "cocreiamo"
  environment    = github_repository_environment.updates.environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "updates_app" {
  repository    = "cocreiamo"
  environment   = github_repository_environment.updates.environment
  variable_name = "BOT_APP_CLIENT_ID"
  value         = "Iv23lilczWQ3Po0SKHjh"
}

# The daily read of the audit log of the edge platform (requirement
# edgeAuditArchiveIsKeptFourHundredDaysInEurope): the identity that may add an
# object to the 400-day archive is reached from this Environment on the main
# branch alone, so a pull request cannot write there. The identity is federated
# in infrastructure/bootstrap; the name below is the one it has there.
resource "github_repository_environment" "audit_archive" {
  repository  = "cocreiamo"
  environment = "audit-archive"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "audit_archive_from_main" {
  repository     = "cocreiamo"
  environment    = github_repository_environment.audit_archive.environment
  branch_pattern = var.audit_archive_branch
}

resource "github_actions_environment_variable" "audit_archive_identity" {
  repository    = "cocreiamo"
  environment   = github_repository_environment.audit_archive.environment
  variable_name = "GOOGLE_SERVICE_ACCOUNT"
  value         = "pipeline-audit@${var.platform_project}.iam.gserviceaccount.com"
}

# Where the private monorepo mirrors the client sites to their own
# repositories (Copybara): the App that proposes updates writes contents and
# workflow files there, so its key is read only from the default branch.
# Its key is handed over by the pipeline (secrets/handovers).
resource "github_repository_environment" "client_sites" {
  repository  = "cocreiamo-private"
  environment = "client-sites"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "client_sites_from_main" {
  repository     = "cocreiamo-private"
  environment    = github_repository_environment.client_sites.environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "client_sites_app" {
  repository    = "cocreiamo-private"
  environment   = github_repository_environment.client_sites.environment
  variable_name = "BOT_APP_CLIENT_ID"
  value         = "Iv23lilczWQ3Po0SKHjh"
}

# Where the monorepo mirrors a component to its own public repository
# (Copybara, from the component's green ref): the App that proposes updates
# writes the contents of the mirror, so its key is read only from the
# default branch. Its key is handed over by the pipeline (secrets/handovers).
resource "github_repository_environment" "mirror" {
  repository  = "cocreiamo"
  environment = "mirror"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "mirror_from_main" {
  repository     = "cocreiamo"
  environment    = github_repository_environment.mirror.environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "mirror_app" {
  repository    = "cocreiamo"
  environment   = github_repository_environment.mirror.environment
  variable_name = "BOT_APP_CLIENT_ID"
  value         = "Iv23lilczWQ3Po0SKHjh"
}

# Where the private monorepo deploys a site: one Environment per site, each
# entered only from the main branch, so that the credentials of a site's
# server are read by no other branch. A client site is named by its tenant's
# codename (ADR-0011), the personal site by what its Environment does. A job
# that names an Environment that does not exist creates it open to every
# branch, so these exist before any workflow uses them.
locals {
  client_site_codenames = toset(["nimble-harbor", "silver-falcon"])

  private_site_environments = setunion(
    [for codename in local.client_site_codenames : "deploy-${codename}"],
    ["publish-personal-site"],
  )
}

resource "github_repository_environment" "private_site_deploy" {
  for_each = local.private_site_environments

  repository  = "cocreiamo-private"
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
