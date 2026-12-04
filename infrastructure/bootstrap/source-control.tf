# What the repository needs for the pipeline to sign in (ADR-0006): two
# Environments and the variables that say whom to become. None is a secret.

resource "github_repository_environment" "plan" {
  repository  = local.github_repository
  environment = "plan"
}

# A job enters "apply" only from the main branch, and only after the
# maintainer has approved that run. With one maintainer the approval is a
# deliberate pause, so approving one's own run is allowed.
resource "github_repository_environment" "apply" {
  repository          = local.github_repository
  environment         = "apply"
  can_admins_bypass   = false
  prevent_self_review = false

  reviewers {
    users = [local.github_maintainer_id]
  }

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "apply_from_main" {
  repository     = local.github_repository
  environment    = github_repository_environment.apply.environment
  branch_pattern = "main"
}

# The Environment the pipeline enters for an apply that no destroy, replace,
# import or one-way door touches and that the reviewer judged (ADR-0021). It
# has no reviewer: the workflow chooses it (the gate step of the plan job) and
# a switch that is off by default keeps it unused. Like "apply", a job enters
# it only from the main branch. It becomes the same identity as "apply".
resource "github_repository_environment" "apply_auto" {
  repository          = local.github_repository
  environment         = "apply-auto"
  can_admins_bypass   = false
  prevent_self_review = true

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "apply_auto_from_main" {
  repository     = local.github_repository
  environment    = github_repository_environment.apply_auto.environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "identity" {
  for_each = {
    plan       = github_repository_environment.plan.environment
    apply      = github_repository_environment.apply.environment
    apply_auto = github_repository_environment.apply_auto.environment
  }

  repository    = local.github_repository
  environment   = each.value
  variable_name = "GOOGLE_SERVICE_ACCOUNT"
  value         = google_service_account.pipeline[each.key == "apply_auto" ? "apply" : each.key].email
}

resource "github_actions_variable" "federation" {
  repository    = local.github_repository
  variable_name = "GOOGLE_WORKLOAD_IDENTITY_PROVIDER"
  value         = module.federation.provider_name
}

# The second cloud platform lets the pipeline in by federation too: each
# Environment names the role it becomes there, one that reads and one that
# changes. The roles trust this repository (the monorepo) and that Environment only; they
# are described with the mail they serve. Not a secret.
resource "github_actions_environment_variable" "mail_account_role" {
  for_each = {
    plan       = "infrastructure-plan"
    apply      = "infrastructure"
    apply_auto = "infrastructure"
  }

  repository    = local.github_repository
  environment   = github_actions_environment_variable.identity[each.key].environment
  variable_name = "AWS_ROLE_ARN"
  value         = "arn:aws:iam::${var.aws_account}:role/${each.value}"
}
