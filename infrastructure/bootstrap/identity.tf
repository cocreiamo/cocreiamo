# The identities of the pipeline (ADR-0006). No key of a service account
# exists: a job exchanges the token GitHub gives it for credentials that last
# minutes.

resource "google_service_account" "pipeline" {
  for_each = {
    plan  = "Reads state and resources for a pull request and for the drift check"
    apply = "Applies an approved plan from the main branch"
    audit = "Reads the audit log of the edge platform from the main branch and adds it to the archive"
  }

  project      = google_project.this.project_id
  account_id   = "pipeline-${each.key}"
  display_name = "pipeline-${each.key}"
  description  = each.value

  depends_on = [google_project_service.this]
}

module "federation" {
  source  = "terraform-google-modules/github-actions-runners/google//modules/gh-oidc"
  version = "6.0.0"

  project_id        = google_project.this.project_id
  pool_id           = "github"
  pool_display_name = "GitHub Actions"
  pool_description  = "Jobs of the infrastructure repository"
  provider_id       = "github"

  # Only a token of these repositories, under this owner, is accepted at all.
  attribute_condition = "assertion.repository_id in [${join(", ", [for id in local.github_repository_ids : "'${id}'"])}] && assertion.repository_owner_id == '${local.github_owner_id}'"

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
    # The GitHub Environment the job names, and the same joined to the branch
    # it runs from. A job that names none gets "none" and matches nothing.
    "attribute.environment"        = "has(assertion.environment) ? assertion.environment : 'none'"
    "attribute.environment_at_ref" = "(has(assertion.environment) ? assertion.environment : 'none') + '@' + assertion.ref"
  }

  sa_mapping = {
    # Any job in the Environment "plan": pull requests and the drift check.
    plan = {
      sa_name   = "projects/${local.project}/serviceAccounts/${trimprefix(local.pipeline.plan, "serviceAccount:")}"
      attribute = "attribute.environment/plan"
    }
    # Only a job in the Environment "apply" that runs from the main branch.
    apply = {
      sa_name   = "projects/${local.project}/serviceAccounts/${trimprefix(local.pipeline.apply, "serviceAccount:")}"
      attribute = "attribute.environment_at_ref/apply@refs/heads/main"
    }
    # The same identity for the Environment without a reviewer, which the gate of
    # the plan job chooses (ADR-0021); from the main branch only.
    apply_auto = {
      sa_name   = "projects/${local.project}/serviceAccounts/${trimprefix(local.pipeline.apply, "serviceAccount:")}"
      attribute = "attribute.environment_at_ref/apply-auto@refs/heads/main"
    }
    # The daily read of the audit log: its own identity, the only one that may write the
    # archive, reached from the Environment "audit-archive" on the main branch only. The plan
    # identity, which a pull request reaches, stays read-only.
    audit = {
      sa_name   = "projects/${local.project}/serviceAccounts/${trimprefix(local.pipeline.audit, "serviceAccount:")}"
      attribute = local.audit_archive_federation_attribute
    }
    # The weekly restore drill: its own identity, which reads the age identity of the backups and nothing
    # else, reached from the Environment of the drill on the main branch only (restore-drill.tf).
    restore = {
      sa_name   = "projects/${local.project}/serviceAccounts/${trimprefix(local.restore_identity, "serviceAccount:")}"
      attribute = local.restore_drill_federation_attribute
    }
  }

  depends_on = [google_service_account.pipeline, google_service_account.restore]
}
