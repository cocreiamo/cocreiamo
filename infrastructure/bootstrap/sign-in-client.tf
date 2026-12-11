# The client of the Google sign-in that the dashboard of the edge platform
# trusts (infrastructure/access). Only its container is code: its value is
# added in the console by the founder (docs/runbooks/dashboard-sign-in.md),
# so it passes through no repository and no session.

resource "google_secret_manager_secret" "sign_in_client" {
  project   = google_project.this.project_id
  secret_id = "cloudflare-sign-in-client"

  replication {
    user_managed {
      replicas {
        location = "europe-west8"
      }
    }
  }

  depends_on = [google_project_service.this]
}

# Both identities read it: a plan needs the value the apply will send, and
# both already decrypt the state that holds it.
resource "google_secret_manager_secret_iam_binding" "sign_in_client" {
  project   = google_project.this.project_id
  secret_id = google_secret_manager_secret.sign_in_client.secret_id
  role      = "roles/secretmanager.secretAccessor"
  members   = [local.pipeline.plan, local.pipeline.apply]

  depends_on = [google_service_account.pipeline]
}

# Both identities may list its versions, never read a value: the plan leaves
# the unit out, with a warning, while no version is enabled
# (tools/src/pipeline/plan.ts), and the accessor role does not list.
resource "google_secret_manager_secret_iam_binding" "sign_in_client_listed" {
  project   = google_project.this.project_id
  secret_id = google_secret_manager_secret.sign_in_client.secret_id
  role      = "roles/secretmanager.viewer"
  members   = [local.pipeline.plan, local.pipeline.apply]

  depends_on = [google_service_account.pipeline]
}
