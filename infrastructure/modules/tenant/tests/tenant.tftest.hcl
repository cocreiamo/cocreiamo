# Verifications of what a tenant's project must hold. They plan the module
# against a simulated provider: no credential, nothing touched.

mock_provider "google" {}

variables {
  project_id      = "example-project"
  project_name    = "Example"
  folder          = "000000000000"
  billing_account = "000000-000000-000000"
}

run "a_project_of_a_tenant_is_never_deleted_by_the_platform" {
  command = plan

  assert {
    condition     = google_project.this.deletion_policy == "PREVENT"
    error_message = "The platform must refuse to delete a tenant's project."
  }
  assert {
    condition     = google_project.this.folder_id == var.folder && google_project.this.org_id == null
    error_message = "A tenant's project lives in the folder of the tenants."
  }
}

run "who_did_what_in_a_tenants_project_is_logged_reads_included" {
  command = plan

  assert {
    condition     = google_project_iam_audit_config.all.service == "allServices"
    error_message = "The audit log covers every service of the project."
  }
  assert {
    condition     = toset([for config in google_project_iam_audit_config.all.audit_log_config : config.log_type]) == toset(["ADMIN_READ", "DATA_READ", "DATA_WRITE"])
    error_message = "Reads and writes of data and of administration are all logged."
  }
}
