# Server-side tagging of a tenant's site, run in the tenant's project on our
# behalf (docs/server-side-tagging.md): the tagging server that the site sends
# its measurements to, and the preview server that the tag manager's preview
# mode talks to. They were made with the tag manager's own setup and are
# adopted as they run, nothing changed.

locals {
  # The image as the setup deployed it, by its tag; the move to the digest
  # its revisions run makes a new revision, so it is a change of its own
  # (work/2026-12-10-the-tagging-servers-run-an-image-pinned-by-digest.md).
  tagging_image = "gcr.io/cloud-tagging-10302018/gtm-cloud-image:stable"

  tagging_region = "europe-west1"

  tagging = var.server_side_tagging == null || var.project == null ? {} : {
    server  = { name = "gtm-server", preview = false }
    preview = { name = "gtm-preview-server", preview = true }
  }

  # The address of the preview server, as Cloud Run makes it from the name of
  # the service, the number of the project and the region.
  preview_url = length(local.tagging) == 0 ? "" : "https://gtm-preview-server-${google_project.this["this"].number}.${local.tagging_region}.run.app"
}

resource "google_project_service" "run" {
  for_each = length(local.tagging) == 0 ? {} : { this = true }

  project = google_project.this["this"].project_id
  service = "run.googleapis.com"

  # Turning the interface off would stop the servers; leaving a tenant is
  # closing the project.
  disable_on_destroy = false
}

resource "google_cloud_run_v2_service" "tagging" {
  for_each = local.tagging

  project  = google_project.this["this"].project_id
  name     = each.value.name
  location = local.tagging_region

  # The browsers of the site's visitors call the tagging server directly.
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = true

  template {
    service_account                  = "${google_project.this["this"].number}-compute@developer.gserviceaccount.com"
    max_instance_request_concurrency = 1
    timeout                          = "300s"

    scaling {
      max_instance_count = 2
    }

    containers {
      image = local.tagging_image

      resources {
        limits            = { cpu = "500m", memory = "256Mi" }
        cpu_idle          = true
        startup_cpu_boost = var.server_side_tagging.startup_cpu_boost
      }

      ports {
        name           = "http1"
        container_port = 8080
      }

      startup_probe {
        timeout_seconds   = 240
        period_seconds    = 240
        failure_threshold = 1
        tcp_socket {
          port = 8080
        }
      }

      env {
        name  = "CONTAINER_CONFIG"
        value = var.server_side_tagging.container_config
      }
      env {
        name  = "RUN_AS_PREVIEW_SERVER"
        value = each.value.preview ? "true" : "false"
      }
      dynamic "env" {
        for_each = each.value.preview ? [] : [local.preview_url]
        content {
          name  = "PREVIEW_SERVER_URL"
          value = env.value
        }
      }
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  lifecycle {
    prevent_destroy = true
    # Written by whoever deployed last (the console, gcloud, this code); they
    # say nothing of what runs.
    ignore_changes = [client, client_version]
  }

  depends_on = [google_project_service.run]
}

# The name of the tenant's own domain the site sends its measurements to, so
# that they are first-party (docs/server-side-tagging.md).
resource "google_cloud_run_domain_mapping" "tagging" {
  for_each = length(local.tagging) == 0 ? {} : { this = var.server_side_tagging.hostname }

  name     = each.value
  location = local.tagging_region

  metadata {
    namespace = google_project.this["this"].project_id
  }

  spec {
    route_name       = google_cloud_run_v2_service.tagging["server"].name
    certificate_mode = "AUTOMATIC"
  }

  lifecycle {
    prevent_destroy = true
  }
}
