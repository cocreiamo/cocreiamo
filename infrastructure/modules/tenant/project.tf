# The project of a tenant: everything the tenant has on the cloud platform
# lives in it, so that leaving the tenant is closing one project.

resource "google_project" "this" {
  project_id      = var.project_id
  name            = var.project_name
  folder_id       = var.folder
  billing_account = var.billing_account
  labels          = var.labels

  # No network that nobody asked for.
  auto_create_network = false
  # Closing a tenant's project is a decision of the founder, carried out by
  # hand: neither the platform nor this code does it.
  deletion_policy = "PREVENT"

  lifecycle {
    prevent_destroy = true
    # It matters only when a project is created; on an adopted project the
    # provider cannot read it and would show a difference for ever.
    ignore_changes = [auto_create_network]
  }
}

# Who did what in the tenant's project, reads included, is logged.
resource "google_project_iam_audit_config" "all" {
  project = google_project.this.project_id
  service = "allServices"

  audit_log_config {
    log_type = "ADMIN_READ"
  }
  audit_log_config {
    log_type = "DATA_READ"
  }
  audit_log_config {
    log_type = "DATA_WRITE"
  }
}
