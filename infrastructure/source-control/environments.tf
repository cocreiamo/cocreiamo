# The gate of what only a promotion may do (record `work/2026-11-29-publication-to-the-products-container-packages-only-from.md`): a workflow run on any
# ref runs that ref's own file, so a condition written in a workflow cannot
# keep a credential from a branch. A deployment environment can: a job
# enters this one only from the default branch, and the credentials that
# promote and publish are its secrets, set by hand (configured-by-hand.yaml).
#
# The same environment for every repository listed.
locals {
  promoting_repositories = toset(["anima"])
}

resource "github_repository_environment" "promote" {
  for_each = local.promoting_repositories

  repository  = each.key
  environment = "promote"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "promote_from_main" {
  for_each = local.promoting_repositories

  repository     = each.key
  environment    = github_repository_environment.promote[each.key].environment
  branch_pattern = "main"
}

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

# The Apps of the product's agents (record `work/2026-11-30-apps-secrets-and-a-ruleset-for-the-products-agents-on-the.md`), one for each role:
# every workflow of the agents runs from the default branch, so each key
# lives in an Environment that only that branch enters, handed over by the
# pipeline (secrets/handovers). A key readable from any branch would let a
# branch act as the reviewer and write its own verdict. The Apps themselves
# are configured by hand (configured-by-hand.yaml); their client identifiers
# grant nothing. Two roles act on their own, the author and the reviewer;
# coordination is a workflow, not an identity (founder's decision of
# 2026-12-03), so there is no Environment for it. The Environment of the
# author keeps the name `writer`, because the product's workflows enter it
# by that name; it is renamed when the product is touched again.
locals {
  agent_apps = {
    writer   = "Iv23liIOGfFxKmVBZwze"
    reviewer = "Iv23livOWIrJS2eBnbW3"
  }
}

resource "github_repository_environment" "agent" {
  for_each = local.agent_apps

  repository  = "anima"
  environment = each.key

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "agent_from_main" {
  for_each = local.agent_apps

  repository     = "anima"
  environment    = github_repository_environment.agent[each.key].environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "agent_app" {
  for_each = local.agent_apps

  repository    = "anima"
  environment   = github_repository_environment.agent[each.key].environment
  variable_name = "${upper(each.key)}_APP_CLIENT_ID"
  value         = each.value
}

# Whether the agents work at all: created off, then the founder's switch.
# The code creates it and lets its value go, so turning it on in the
# interface is not a drift to undo.
resource "github_actions_variable" "factory_enabled" {
  repository    = "anima"
  variable_name = "FACTORY_ENABLED"
  value         = "false"

  lifecycle {
    ignore_changes = [value]
  }
}

# Where the product prepares its releases with the organization's bot: the
# bot writes contents and workflows on every repository, so its key is read
# only from the default branch, not from a secret of the organization that
# a workflow of any branch of the product reads.
resource "github_repository_environment" "prepare_release" {
  repository  = "anima"
  environment = "prepare-release"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "prepare_release_from_main" {
  repository     = "anima"
  environment    = github_repository_environment.prepare_release.environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "prepare_release_app" {
  repository    = "anima"
  environment   = github_repository_environment.prepare_release.environment
  variable_name = "BOT_APP_CLIENT_ID"
  value         = "Iv23lilczWQ3Po0SKHjh"
}

# Where the product refreshes its mirror forks: the App writes contents and
# workflow files there, so its key is read only from the default branch. A
# run started by hand can name any branch; the Environment refuses it.
resource "github_repository_environment" "sync_forks" {
  repository  = "anima"
  environment = "sync-forks"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "sync_forks_from_main" {
  repository     = "anima"
  environment    = github_repository_environment.sync_forks.environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "sync_forks_app" {
  repository    = "anima"
  environment   = github_repository_environment.sync_forks.environment
  variable_name = "FORK_SYNC_APP_CLIENT_ID"
  value         = "Iv23licGONDxBj4N8p4A"
}

# The App that promotes, named where its key is: the job reads both from the
# Environment, and no variable of the organization is needed.
resource "github_actions_environment_variable" "promote_app" {
  for_each = local.promoting_repositories

  repository    = each.key
  environment   = github_repository_environment.promote[each.key].environment
  variable_name = "PROMOTE_APP_CLIENT_ID"
  value         = "Iv23lidM5cvt3fr1Aqvc"
}
