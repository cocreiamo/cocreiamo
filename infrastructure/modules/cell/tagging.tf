# Server-side tagging of a tenant's site, run in the tenant's project on our
# behalf (docs/server-side-tagging.md): the tagging server that the site sends
# its measurements to, the preview server that the tag manager's preview mode
# talks to, the tenant's name for them and its record. They were made with the
# tag manager's own setup and are adopted as they run, nothing changed. Every
# value is derived from the cell's project and its one zone, so adopting them
# needs no new input.

locals {
  # The image as the setup deployed it, by its tag; the move to the digest
  # its revisions run makes a new revision, so it is a change of its own
  # (work/2026-12-10-the-tagging-servers-run-an-image-pinned-by-digest.md).
  tagging_image  = "gcr.io/cloud-tagging-10302018/gtm-cloud-image:stable"
  tagging_region = "europe-west1"

  # A tenant with a project and one zone measures its site at metrics. under
  # that zone; a cell with no project, or with several zones, has no servers.
  tagging_zone = var.project != null && length(var.zones) == 1 ? one(values(var.zones)) : null
  tagging_host = local.tagging_zone == null ? null : "metrics.${local.tagging_zone.name}"

  tagging = local.tagging_zone == null ? {} : {
    server  = { name = "gtm-server", preview = false }
    preview = { name = "gtm-preview-server", preview = true }
  }
  tagging_on = length(local.tagging) == 0 ? {} : { this = true }
}

resource "google_project_service" "run" {
  for_each = local.tagging_on

  project = google_project.this["this"].project_id
  service = "run.googleapis.com"

  # Turning the interface off would stop the servers; leaving a tenant is
  # closing the project.
  disable_on_destroy = false
}

# The account the servers run as: one for the tenant, with no role, because
# the tagging image calls no Google API with it. It is not the default
# account of the project, which holds a broad role, and the identity that
# applies is allowed to act as this one by name (bootstrap/organization-access.tf).
resource "google_service_account" "tagging" {
  for_each = local.tagging_on

  project      = google_project.this["this"].project_id
  account_id   = "tagging-runtime"
  display_name = "Runs the tagging servers"

  depends_on = [google_project_service.iam]
}

resource "google_project_service" "iam" {
  for_each = local.tagging_on

  project            = google_project.this["this"].project_id
  service            = "iam.googleapis.com"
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
    max_instance_request_concurrency = 1
    service_account                  = google_service_account.tagging["this"].email
    timeout                          = "300s"

    scaling {
      max_instance_count = 2
    }

    containers {
      image = local.tagging_image

      resources {
        limits   = { cpu = "500m", memory = "256Mi" }
        cpu_idle = true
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
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      # Written by whoever deployed last (the console, gcloud, this code);
      # they say nothing of what runs.
      client,
      client_version,
      # The tenant's container configuration and the address of the preview
      # server are set by the tag manager's setup and are the tenant's: the
      # code does not hold them (docs/server-side-tagging.md).
      template[0].containers[0].env,
      # Left on in one tenant's project and off in the other by the setup.
      template[0].containers[0].resources[0].startup_cpu_boost,
    ]
  }

  depends_on = [google_project_service.run, google_service_account.tagging]
}

# The tenant's name the site sends its measurements to, so that they are
# first-party, and its record in the tenant's zone.
resource "google_cloud_run_domain_mapping" "tagging" {
  for_each = local.tagging_on

  name     = local.tagging_host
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

data "cloudflare_dns_records" "tagging" {
  for_each = local.tagging_on

  zone_id = local.tagging_zone.id
  type    = "CNAME"
  name    = { exact = local.tagging_host }
}

resource "cloudflare_dns_record" "tagging" {
  for_each = local.tagging_on

  zone_id = local.tagging_zone.id
  name    = local.tagging_host
  type    = "CNAME"
  content = "ghs.googlehosted.com"
  proxied = false
  ttl     = try(one(data.cloudflare_dns_records.tagging[each.key].result).ttl, 1)
}

# The channel the budget alert of the tenant's project mails, made with the
# budget and found by the name it was given.
data "google_monitoring_notification_channel" "budget" {
  for_each = local.project

  project      = google_project.this["this"].project_id
  display_name = "Founder — budget alert"
}

resource "google_monitoring_notification_channel" "budget" {
  for_each = local.project

  project      = google_project.this["this"].project_id
  type         = "email"
  display_name = data.google_monitoring_notification_channel.budget[each.key].display_name
  labels       = data.google_monitoring_notification_channel.budget[each.key].labels
}
