# The identity of the weekly restore drill (.github/workflows/restore-drill.yml). The drill
# opens a stored backup with the age identity that decrypts it, so that the backup is known to
# be restorable. The identity is a service account of its own, with no key: a job of the
# Environment "restore-drill" on the main branch becomes it by federation (identity.tf), and
# it holds one role on one secret and nothing else, in this project or outside it.
#
# The secret itself, backup-age-identity, was made by hand with its value (configured-by-hand.yaml):
# its value is never in code or in a state, and this file only says who may read it.

resource "google_service_account" "restore" {
  project      = google_project.this.project_id
  account_id   = "backup-restore"
  display_name = "backup-restore"
  description  = "Reads the age identity that opens the nightly backups, for the weekly restore drill, from the main branch"

  depends_on = [google_project_service.this]
}

resource "google_secret_manager_regional_secret_iam_member" "age_identity_read" {
  project   = google_project.this.project_id
  location  = local.age_identity_secret_location
  secret_id = local.age_identity_secret
  role      = "roles/secretmanager.secretAccessor"
  member    = local.restore_identity

  depends_on = [google_service_account.restore]
}
