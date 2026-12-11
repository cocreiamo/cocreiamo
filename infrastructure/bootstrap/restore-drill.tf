# The identity of the weekly restore drill (requirement theRestoreDrillReadsOneSecretThroughFederationFromMainAlone).
# A service account of its own, with no key: a job of the Environment of the drill on the main branch becomes
# it by federation (identity.tf), and it holds one role on one secret, the age identity that opens the backups,
# and nothing else. It is kept out of local.pipeline so that no grant given to every identity of the pipeline
# reaches it. The secret and its value were made by hand (configured-by-hand.yaml); this file only says who
# may read it. Names: shared/facts/backups.cue, generated into restore-drill.generated.json.

variable "restore_drill_branch" {
  description = "The one branch whose jobs of the Environment of the drill become its identity."
  type        = string
  default     = "main"

  validation {
    condition     = var.restore_drill_branch == "main"
    error_message = "Only the main branch becomes the identity of the restore drill."
  }
}

locals {
  drill            = jsondecode(file("${path.module}/restore-drill.generated.json"))
  restore_identity = "serviceAccount:${local.drill.reader}@${local.project}.iam.gserviceaccount.com"
  # What the federation matches for that identity: the Environment and the branch it runs from.
  restore_drill_federation_attribute = "attribute.environment_at_ref/${local.drill.environment}@refs/heads/${var.restore_drill_branch}"
}

resource "google_service_account" "restore" {
  project      = google_project.this.project_id
  account_id   = local.drill.reader
  display_name = local.drill.reader
  description  = "Reads the age identity that opens the nightly backups, for the weekly restore drill, from the main branch"

  depends_on = [google_project_service.this]
}

resource "google_secret_manager_regional_secret_iam_member" "age_identity_read" {
  project   = google_project.this.project_id
  location  = local.drill.location
  secret_id = local.drill.secret
  role      = "roles/secretmanager.secretAccessor"
  member    = local.restore_identity

  depends_on = [google_service_account.restore]
}
