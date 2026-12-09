# The break-glass of the owners on Google Cloud (decisions
# 2026-12-09-every-automatic-block-has-a-break-glass-for-the-owners and
# 2026-12-09-keep-our-own-pipeline-and-a-break-glass-from-existing-tools).
#
# It is made of Google's own Privileged Access Manager: no standing role is
# added, the owner asks for the roles that repair the pipeline, says why, and
# gets them for at most an hour. It is here, in the unit the pipeline never
# applies, so that the way out of a broken pipeline does not depend on the
# pipeline, and no pull request can widen it (ADR-0009).
#
# The roles are the ones the identity that applies holds on the organization
# (organization-access.tf) and the owner does not already hold for good
# (organization/administration.tf): the role that administers folders, the one
# that switches interfaces on and the one that edits who is told what. The
# owner already holds the other four; the state store and its keys are the
# project's, which the owner owns. The role that administers the organization's
# access policy is left out on purpose: a role that can write a policy can keep
# its own access after the grant ends. The deny policy on the write credentials
# (keys.tf) is never lifted: a grant gives no way to decrypt them.

variable "break_glass_max_seconds" {
  description = "The longest a grant of the break-glass lasts, in seconds: from half an hour to one hour."
  type        = number
  default     = 3600

  validation {
    condition     = var.break_glass_max_seconds >= 1800 && var.break_glass_max_seconds <= 3600
    error_message = "A grant of the break-glass lasts at most an hour (and the platform asks at least half an hour)."
  }
}

locals {
  # The maintainer is the first contact (variables.tf); the only owner today
  # (ADR-0006). The address stays in the encrypted inputs.
  owners = ["user:${var.contacts[0]}"]

  break_glass_roles = toset([
    "roles/resourcemanager.folderAdmin",
    "roles/serviceusage.serviceUsageAdmin",
    "roles/essentialcontacts.admin",
  ])
}

resource "google_privileged_access_manager_entitlement" "repair_the_pipeline" {
  provider = google.counted

  entitlement_id       = "repair-the-pipeline"
  location             = "global"
  parent               = "organizations/${var.organization_id}"
  max_request_duration = "${var.break_glass_max_seconds}s"

  # No approval: the owners are the emergency, and nobody else could approve.
  # The grant says why and is told to everyone listed as a contact.
  eligible_users {
    principals = local.owners
  }

  requester_justification_config {
    unstructured {}
  }

  additional_notification_targets {
    admin_email_recipients = var.contacts
  }

  privileged_access {
    gcp_iam_access {
      resource_type = "cloudresourcemanager.googleapis.com/Organization"
      resource      = "//cloudresourcemanager.googleapis.com/organizations/${var.organization_id}"

      dynamic "role_bindings" {
        for_each = local.break_glass_roles

        content {
          role = role_bindings.value
        }
      }
    }
  }

  depends_on = [google_project_service.this]
}

# Every request, approval and revocation of a grant is an entry of the audit
# log of the organization. A copy of those entries, and only those, goes to the
# log bucket of this project (audit-log.tf), where the identity of the daily
# read can read them without any other right on the organization
# (.github/workflows/break-glass-audit.yml).
resource "google_logging_organization_sink" "break_glass" {
  name             = "break-glass"
  org_id           = var.organization_id
  include_children = true
  destination      = "logging.googleapis.com/${google_logging_project_bucket_config.audit.id}"
  filter           = "protoPayload.serviceName=\"privilegedaccessmanager.googleapis.com\""
}

resource "google_project_iam_member" "break_glass_sink_writes" {
  project = google_project.this.project_id
  role    = "roles/logging.bucketWriter"
  member  = google_logging_organization_sink.break_glass.writer_identity
}

# The daily read sees the entries of the audit bucket, through its view, and
# nothing else of the logs.
resource "google_project_iam_member" "audit_reads_the_bucket" {
  project = google_project.this.project_id
  role    = "roles/logging.viewAccessor"
  member  = local.pipeline.audit

  condition {
    title       = "the audit bucket only"
    description = "Only the view of the log bucket that keeps the audit log."
    expression  = "resource.name == \"projects/${google_project.this.project_id}/locations/${var.audit_log_location}/buckets/audit-log/views/_AllLogs\""
  }

  depends_on = [google_service_account.pipeline]
}
