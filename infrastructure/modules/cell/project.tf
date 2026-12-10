# The project of a tenant: everything the tenant has on the cloud platform
# lives in it, so that leaving the tenant is closing one project.

locals {
  project = var.project == null ? {} : { this = var.project }
}

resource "google_project" "this" {
  for_each = local.project

  project_id      = each.value.project_id
  name            = each.value.project_name
  folder_id       = module.contract.folder
  billing_account = each.value.billing_account
  labels          = each.value.labels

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
  for_each = local.project

  project = google_project.this[each.key].project_id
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

# The channel the budget alert of the project mails, made with the budget.
resource "google_monitoring_notification_channel" "budget" {
  for_each = var.budget_channel == null || var.project == null ? {} : { this = var.budget_channel }

  project      = google_project.this["this"].project_id
  type         = "email"
  display_name = each.value.display_name
  labels = {
    email_address = each.value.email
  }
}

# Interfaces turned on by hand or by a setup and not needed. Each is adopted
# here first; removing its entry from the inputs then turns it off, because
# the removal destroys it and destroying turns it off (a plan the pipeline
# does not approve by itself, ADR-0021).
resource "google_project_service" "off" {
  for_each = var.project == null ? {} : var.interfaces_off

  project            = google_project.this["this"].project_id
  service            = each.key
  disable_on_destroy = true
}
