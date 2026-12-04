# The audit log of the project that holds the state and the keys is also kept
# in a bucket of this project, in Europe, for 400 days: the platform keeps the
# log of administrative activity for the same time by default, and this copy
# is the one the repository declares and can read. The bucket is not locked,
# so that a later decision can change its retention.

variable "audit_log_location" {
  description = "Where the audit log is kept: a multi-region of Europe."
  type        = string
  default     = "eu"

  validation {
    condition     = var.audit_log_location == "eu"
    error_message = "The audit log is kept in Europe: the location is eu."
  }
}

variable "audit_archive_writer" {
  description = "Which identity of the pipeline may add an object to the archive of the audit log."
  type        = string
  default     = "audit"

  validation {
    condition     = var.audit_archive_writer == "audit"
    error_message = "The archive of the audit log is written by the identity of the daily read, never by the identity of a pull request."
  }
}

variable "audit_log_retention_days" {
  description = "How long the audit log is kept, in days."
  type        = number
  default     = 400

  validation {
    condition     = var.audit_log_retention_days >= 400
    error_message = "The audit log is kept at least 400 days."
  }
}

resource "google_logging_project_bucket_config" "audit" {
  project        = google_project.this.project_id
  location       = var.audit_log_location
  bucket_id      = "audit-log"
  retention_days = var.audit_log_retention_days
  description    = "The audit log of the project that holds the state and the keys"

  depends_on = [google_project_service.this]
}

# Every audit entry of the project: administrative activity, data access where
# it is on, system events and denied requests. The sink is in the project that
# holds the bucket, so it needs no grant of its own.
resource "google_logging_project_sink" "audit" {
  project     = google_project.this.project_id
  name        = "audit-log"
  destination = "logging.googleapis.com/${google_logging_project_bucket_config.audit.id}"
  filter      = "logName:\"cloudaudit.googleapis.com\""
}


# A log bucket takes only log entries, not files, so the edge platform's audit log (read by the
# workflow audit-log.yml, already encrypted) is kept in a storage bucket beside it, in the same
# place for the same time. Objects cannot be removed or replaced before the retention ends.
# The scanner asks for a key of ours on the bucket and for its access log in a second bucket: the
# content is encrypted with a key of ours before it arrives, and every access is in the audit log
# of the project.
# trivy:ignore:GCP-0066
# trivy:ignore:GCP-0077
resource "google_storage_bucket" "audit_archive" {
  project  = google_project.this.project_id
  name     = "cocreiamo-infrastructure-audit-archive"
  location = upper(var.audit_log_location)

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  retention_policy {
    retention_period = var.audit_log_retention_days * 86400
  }

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age = var.audit_log_retention_days
    }
    action {
      type = "Delete"
    }
  }

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [google_project_service.this]
}

# Only the identity of the daily read, which a job reaches from the Environment "audit-archive" on
# the main branch alone, may add an object to this bucket, and nothing else: it cannot replace,
# read or delete one. The identity of a pull request cannot write here.
resource "google_storage_bucket_iam_binding" "audit_archive_write" {
  bucket  = google_storage_bucket.audit_archive.name
  role    = "roles/storage.objectCreator"
  members = [local.pipeline[var.audit_archive_writer]]

  depends_on = [google_service_account.pipeline]
}
