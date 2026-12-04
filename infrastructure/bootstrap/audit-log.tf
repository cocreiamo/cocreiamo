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
