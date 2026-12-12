# Verifications of the requirements model that the bootstrap answers. Each run
# is named like its verification in requirements/. They plan the
# unit against providers that are simulated: no credential, nothing touched.

mock_provider "google" {
  mock_resource "google_logging_organization_sink" {
    defaults = {
      writer_identity = "serviceAccount:o000000000000-1@logging.example"
    }
  }
}
mock_provider "google" {
  alias = "counted"
}
mock_provider "google-beta" {}
mock_provider "github" {}

variables {
  organization_id = "000000000000"
  billing_account = "000000-000000-000000"
  aws_account     = "000000000000"
  contacts        = ["first@example.org", "second@example.org"]

  merge_settings = {
    squash-only = {
      allow_auto_merge            = true
      allow_merge_commit          = false
      allow_rebase_merge          = false
      allow_squash_merge          = true
      allow_update_branch         = false
      delete_branch_on_merge      = true
      merge_commit_message        = "PR_TITLE"
      merge_commit_title          = "MERGE_MESSAGE"
      squash_merge_commit_message = "COMMIT_MESSAGES"
      squash_merge_commit_title   = "COMMIT_OR_PR_TITLE"
      web_commit_signoff_required = false
      has_issues                  = false
    }
    all-ways = {
      allow_auto_merge            = true
      allow_merge_commit          = true
      allow_rebase_merge          = true
      allow_squash_merge          = true
      allow_update_branch         = false
      delete_branch_on_merge      = true
      merge_commit_message        = "PR_TITLE"
      merge_commit_title          = "MERGE_MESSAGE"
      squash_merge_commit_message = "COMMIT_MESSAGES"
      squash_merge_commit_title   = "COMMIT_OR_PR_TITLE"
      web_commit_signoff_required = false
    }
  }
}

# Part of R9. The requirement asks for a second contact, and today there is
# only the maintainer: its verification stays pending until a second person
# is added to the inputs.
run "spending_is_reported_to_every_contact" {
  command = plan

  assert {
    condition     = length(google_monitoring_notification_channel.contact) == length(var.contacts)
    error_message = "Every contact must have a channel."
  }
  assert {
    condition     = length(google_billing_budget.account.all_updates_rule[0].monitoring_notification_channels) == length(var.contacts)
    error_message = "The budget must notify every contact."
  }
  assert {
    condition     = length(google_essential_contacts_contact.contact) == length(var.contacts)
    error_message = "The platform's own billing notices must reach every contact."
  }
}

run "no_contact_is_refused" {
  command = plan

  variables {
    contacts = []
  }

  expect_failures = [var.contacts]
}

run "test_R11_state_store_not_public" {
  command = plan

  assert {
    condition     = google_storage_bucket.state.public_access_prevention == "enforced"
    error_message = "It must not be possible to make the content of the state store public."
  }
  assert {
    condition     = google_storage_bucket.state.uniform_bucket_level_access
    error_message = "Access to the state store must be decided for the whole bucket, not object by object."
  }
}

run "test_R16_1_pull_request_cannot_decrypt_write_secrets" {
  command = plan

  assert {
    condition     = google_kms_crypto_key_iam_binding.secrets_apply.members == toset([local.pipeline.apply])
    error_message = "Only the identity that applies may decrypt the write credentials."
  }
  assert {
    condition     = google_iam_deny_policy.write_credentials.rules[0].deny_rule[0].exception_principals == tolist(["principal://iam.googleapis.com/projects/-/serviceAccounts/pipeline-apply@${local.project}.iam.gserviceaccount.com"])
    error_message = "The only exception to the denial must be the identity that applies."
  }
  assert {
    condition     = contains(google_iam_deny_policy.write_credentials.rules[0].deny_rule[0].denied_permissions, "cloudkms.googleapis.com/cryptoKeyVersions.useToDecrypt")
    error_message = "Decryption of the write credentials must be denied to everyone else."
  }
}

run "test_R16_2_pull_request_cannot_write_state" {
  command = plan

  assert {
    condition     = google_storage_bucket_iam_binding.read.members == toset([local.pipeline.plan]) && google_storage_bucket_iam_binding.read.role == "roles/storage.objectViewer"
    error_message = "The identity of a pull request may only read the state store."
  }
  assert {
    condition     = google_storage_bucket_iam_binding.write.members == toset([local.pipeline.apply])
    error_message = "Only the identity that applies may write the state store."
  }
}

run "test_R17_apply_only_from_main_after_approval" {
  command = plan

  assert {
    condition     = length(github_repository_environment.apply.reviewers[0].users) == 1
    error_message = "A run that applies must wait for the maintainer's approval."
  }
  assert {
    condition     = github_repository_environment.apply.can_admins_bypass == false
    error_message = "Nobody may skip the approval."
  }
  assert {
    condition     = github_repository_environment.apply.deployment_branch_policy[0].custom_branch_policies && github_repository_environment_deployment_policy.apply_from_main.branch_pattern == "main"
    error_message = "Only the main branch may enter the Environment that applies."
  }
}

# ADR-0021: the Environment the pipeline enters when no one need approve has no
# reviewer, enters from main only, and becomes the same identity as "apply".
run "apply_without_a_reviewer_only_from_main" {
  command = plan

  assert {
    condition     = length(github_repository_environment.apply_auto.reviewers) == 0
    error_message = "The Environment chosen by the gate has no reviewer."
  }
  assert {
    condition     = github_repository_environment.apply_auto.can_admins_bypass == false
    error_message = "No one bypasses the branch policy of the Environment."
  }
  assert {
    condition     = github_repository_environment.apply_auto.deployment_branch_policy[0].custom_branch_policies && github_repository_environment_deployment_policy.apply_auto_from_main.branch_pattern == "main"
    error_message = "A job enters the Environment only from main."
  }
}

run "test_R31_earlier_state_restorable" {
  command = plan

  assert {
    condition     = google_storage_bucket.state.versioning[0].enabled
    error_message = "The state store must keep earlier versions."
  }
  assert {
    condition     = alltrue([for rule in google_storage_bucket.state.lifecycle_rule : one(rule.condition).days_since_noncurrent_time >= 90 if one(rule.action).type == "Delete"])
    error_message = "No earlier version may be removed before 90 days."
  }
}

# Part of R16: the identity of a pull request holds no role that changes
# anything outside its own project either.
run "pull_request_identity_only_reads_the_organization" {
  command = plan

  assert {
    condition = alltrue([
      for access in google_organization_iam_member.pipeline :
      contains(local.organization_roles_read, access.role) if access.member == local.pipeline.plan
    ])
    error_message = "The identity of a pull request may only hold roles that read."
  }
  assert {
    condition = alltrue([
      for role in local.organization_roles_read :
      endswith(role, "iewer") || endswith(role, "eviewer") || role == "roles/browser"
    ])
    error_message = "A role that reads must be a viewer role."
  }
}

run "test_cloud_audit_log_is_kept_four_hundred_days_in_europe" {
  command = plan

  assert {
    condition     = google_logging_project_bucket_config.audit.location == "eu"
    error_message = "The audit log must be kept in Europe."
  }
  assert {
    condition     = google_logging_project_bucket_config.audit.retention_days == 400
    error_message = "The audit log must be kept 400 days."
  }
  assert {
    condition     = google_logging_project_sink.audit.destination == "logging.googleapis.com/${google_logging_project_bucket_config.audit.id}"
    error_message = "The sink must write to the bucket that keeps the log."
  }
  assert {
    condition     = strcontains(google_logging_project_sink.audit.filter, "cloudaudit.googleapis.com")
    error_message = "The sink must take the audit entries."
  }
}

run "test_cloud_audit_log_is_kept_four_hundred_days_in_europe_detects_violation" {
  command = plan

  variables {
    audit_log_location       = "us"
    audit_log_retention_days = 30
  }

  expect_failures = [var.audit_log_location, var.audit_log_retention_days]
}


run "test_edge_audit_archive_is_kept_four_hundred_days_in_europe" {
  command = plan

  assert {
    condition     = google_storage_bucket.audit_archive.location == "EU"
    error_message = "The archive of the audit log must be in Europe."
  }
  assert {
    condition     = tonumber(one(google_storage_bucket.audit_archive.retention_policy).retention_period) == 400 * 86400
    error_message = "The archive of the audit log must keep an object 400 days."
  }
  assert {
    condition     = google_storage_bucket.audit_archive.public_access_prevention == "enforced"
    error_message = "The archive of the audit log must never be public."
  }
  assert {
    condition     = google_storage_bucket_iam_binding.audit_archive_write.role == "roles/storage.objectCreator"
    error_message = "The identity that reads the log may only add an object to the archive."
  }
  assert {
    condition     = google_storage_bucket_iam_binding.audit_archive_write.members == toset([local.pipeline.audit]) && local.pipeline.audit != local.pipeline.plan && var.audit_archive_writer == "audit"
    error_message = "Only the identity of the daily read, not the one of a pull request, may write the archive."
  }
  assert {
    condition     = local.audit_archive_federation_attribute == "attribute.environment_at_ref/audit-archive@refs/heads/main"
    error_message = "The writer of the archive is reached from the Environment audit-archive on main only."
  }
}

run "test_edge_audit_archive_is_kept_four_hundred_days_in_europe_detects_violation" {
  command = plan

  variables {
    audit_log_location       = "us"
    audit_log_retention_days = 30
  }

  expect_failures = [var.audit_log_location, var.audit_log_retention_days]
}

# The companion for the writer: a variable that makes the identity of a pull request the writer
# of the archive is refused.
run "test_edge_audit_archive_writer_is_not_the_plan_identity_detects_violation" {
  command = plan

  variables {
    audit_archive_writer = "plan"
  }

  expect_failures = [var.audit_archive_writer]
}

# ADR-0019: the merge settings of each repository are the ones of the file,
# and the repository is never deleted by a plan.
run "merge_settings_follow_the_file" {
  command = plan

  assert {
    condition = alltrue([
      for name, repository in github_repository.merge_settings :
      repository.allow_auto_merge == var.merge_settings[name].allow_auto_merge &&
      repository.allow_merge_commit == var.merge_settings[name].allow_merge_commit &&
      repository.allow_rebase_merge == var.merge_settings[name].allow_rebase_merge &&
      repository.allow_squash_merge == var.merge_settings[name].allow_squash_merge &&
      repository.allow_update_branch == var.merge_settings[name].allow_update_branch &&
      repository.delete_branch_on_merge == var.merge_settings[name].delete_branch_on_merge &&
      repository.merge_commit_message == var.merge_settings[name].merge_commit_message &&
      repository.merge_commit_title == var.merge_settings[name].merge_commit_title &&
      repository.squash_merge_commit_message == var.merge_settings[name].squash_merge_commit_message &&
      repository.squash_merge_commit_title == var.merge_settings[name].squash_merge_commit_title &&
      repository.web_commit_signoff_required == var.merge_settings[name].web_commit_signoff_required
    ])
    error_message = "A repository must merge as repositories.json says."
  }
  assert {
    condition     = github_repository.merge_settings["squash-only"].allow_squash_merge && !github_repository.merge_settings["squash-only"].allow_merge_commit && !github_repository.merge_settings["squash-only"].allow_rebase_merge && !github_repository.merge_settings["squash-only"].has_issues
    error_message = "A repository that only squashes must refuse merge commits and rebases."
  }
  assert {
    condition     = alltrue([for repository in github_repository.merge_settings : repository.delete_branch_on_merge && repository.archive_on_destroy])
    error_message = "A merged branch is deleted and a repository is archived, never deleted, when its code is removed."
  }
}

# The old repository is deleted: its jobs are no longer accepted.
run "federation_trusts_only_the_monorepo" {
  command = plan

  assert {
    condition     = local.github_repository_ids == ["1482754803"]
    error_message = "Only the monorepo's jobs may be accepted by the federation."
  }
}

# Part of aCostOrStatusAlarmBecomesAWorkRecord: the budget speaks to a topic
# that the identity of the drift check alone may pull.
run "the_budget_speaks_to_a_topic_the_drift_check_pulls" {
  command = plan

  assert {
    condition     = google_billing_budget.account.all_updates_rule[0].schema_version == "1.0"
    error_message = "The budget publishes its notifications in the schema the drift check reads."
  }
  assert {
    condition     = google_pubsub_subscription_iam_member.budget_reader.role == "roles/pubsub.subscriber"
    error_message = "The drift check may pull the budget's subscription, and no more."
  }
}

run "test_the_restore_drill_reads_one_secret_through_federation_from_main_alone" {
  command = plan

  assert {
    condition = (
      google_secret_manager_regional_secret_iam_member.age_identity_read.role == "roles/secretmanager.secretAccessor" &&
      google_secret_manager_regional_secret_iam_member.age_identity_read.secret_id == "backup-age-identity" &&
      google_secret_manager_regional_secret_iam_member.age_identity_read.location == "europe-west1" &&
      google_secret_manager_regional_secret_iam_member.age_identity_read.member == local.restore_identity
    )
    error_message = "The identity of the drill holds the role that reads a secret's versions, on the secret of the age identity alone."
  }
  assert {
    condition     = local.restore_drill_federation_attribute == "attribute.environment_at_ref/restore-drill@refs/heads/main"
    error_message = "The identity of the drill is reached from the Environment of the drill on the main branch only."
  }
  assert {
    condition     = google_service_account.restore.account_id == "backup-restore" && !contains(values(local.pipeline), local.restore_identity)
    error_message = "The identity of the drill is its own service account, outside the identities every grant to the pipeline reaches."
  }
  assert {
    condition = (
      !contains([for m in google_project_iam_member.counted_here : m.member], local.restore_identity) &&
      !contains([for m in google_organization_iam_member.pipeline : m.member], local.restore_identity)
    )
    error_message = "The identity of the drill holds no role on the project or the organization."
  }
}

# The companion: a branch other than main that would become the identity is refused.
run "test_the_restore_drill_reads_one_secret_through_federation_from_main_alone_detects_violation" {
  command = plan

  variables {
    restore_drill_branch = "*"
  }

  expect_failures = [var.restore_drill_branch]
}

# The break-glass of the owners on Google Cloud: a temporary grant, short, with a justification, of roles the
# identity that applies already holds, and never of the role that writes an access policy.
run "test_a_grant_of_the_break_glass_is_temporary_short_and_justified" {
  command = plan

  assert {
    condition     = google_privileged_access_manager_entitlement.repair_the_pipeline.max_request_duration == "3600s"
    error_message = "A grant of the break-glass lasts at most an hour."
  }
  assert {
    condition     = length(google_privileged_access_manager_entitlement.repair_the_pipeline.requester_justification_config[0].unstructured) == 1
    error_message = "A grant of the break-glass asks the owner to say why."
  }
  assert {
    condition     = length(google_privileged_access_manager_entitlement.repair_the_pipeline.eligible_users) == 1 && google_privileged_access_manager_entitlement.repair_the_pipeline.eligible_users[0].principals == toset(["user:first@example.org"])
    error_message = "Only the owner, the first contact of the encrypted inputs, may ask for the grant."
  }
  assert {
    condition = alltrue([
      for binding in google_privileged_access_manager_entitlement.repair_the_pipeline.privileged_access[0].gcp_iam_access[0].role_bindings :
      binding.role != "roles/resourcemanager.organizationAdmin" &&
      contains([for access in google_organization_iam_member.pipeline : access.role if access.member == local.pipeline.apply], binding.role)
    ])
    error_message = "A grant holds only roles the identity that applies holds on the organization, never the one that writes its access policy."
  }
}

# The companion: a grant longer than an hour, or shorter than the platform allows, is refused.
run "test_a_grant_of_the_break_glass_is_temporary_short_and_justified_detects_violation" {
  command = plan

  variables {
    break_glass_max_seconds = 7200
  }

  expect_failures = [var.break_glass_max_seconds]
}

run "test_the_daily_read_of_the_break_glass_log_reads_one_view_only" {
  command = plan

  assert {
    condition = alltrue([
      google_project_iam_member.audit_reads_the_bucket.role == "roles/logging.viewAccessor",
      google_project_iam_member.audit_reads_the_bucket.member == local.pipeline.audit,
      length(google_project_iam_member.audit_reads_the_bucket.condition) == 1,
      google_logging_organization_sink.break_glass.filter == "protoPayload.serviceName=\"privilegedaccessmanager.googleapis.com\"",
    ])
    error_message = "The daily read sees one view of one bucket, and the sink carries only the entries of the access manager."
  }
}

run "the_apply_identity_acts_as_the_runtime_accounts_of_the_tagging_servers_only" {
  command = plan

  assert {
    condition     = google_organization_iam_member.pipeline_acts_as_runtime.role == "roles/iam.serviceAccountUser" && strcontains(google_organization_iam_member.pipeline_acts_as_runtime.condition[0].expression, "tagging-runtime@")
    error_message = "The Service Account User role is granted by the name of the runtime account, never over every account."
  }
  assert {
    condition     = !contains(keys(local.organization_access), "apply roles/iam.serviceAccountUser") && !contains(keys(local.organization_access), "plan roles/iam.serviceAccountUser")
    error_message = "No identity holds the Service Account User role without the condition on the name."
  }
}
