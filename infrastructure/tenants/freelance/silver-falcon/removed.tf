# What the cells took over (ADR-0022): the project of the client and its audit
# configuration. The project keeps its deletion policy: it is not closed.

removed {
  from = google_project.this
  lifecycle {
    destroy = false
  }
}

removed {
  from = google_project_iam_audit_config.all
  lifecycle {
    destroy = false
  }
}
