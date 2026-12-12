# What the two identities may do outside their own project. It is decided
# here, in the unit the pipeline never applies, so that no pull request can
# widen what the pipeline itself may do (ADR-0009).

locals {
  # Reading: enough to compare the code with what exists.
  organization_roles_read = [
    "roles/browser",                         # organization, folders, projects
    "roles/iam.securityReviewer",            # every access policy
    "roles/orgpolicy.policyViewer",          # the policies of the organization
    "roles/essentialcontacts.viewer",        # who is told what
    "roles/serviceusage.serviceUsageViewer", # which interfaces are on
    "roles/billing.viewer",                  # which project is paid by which account
    "roles/cloudasset.viewer",               # every resource that exists, for the reverse check (everyResourceThatExistsIsHeldOrDeclared)
    "roles/run.viewer",                      # the tagging servers and their domain mappings of the client cells
    "roles/monitoring.viewer",               # the notification channel of a client's budget
  ]

  # Changing: what the units of the organization describe, and no more.
  organization_roles_change = [
    "roles/resourcemanager.organizationAdmin",    # access policy of the organization
    "roles/resourcemanager.folderAdmin",          # folders and their access policies
    "roles/resourcemanager.projectCreator",       # a project for a new tenant
    "roles/orgpolicy.policyAdmin",                # the policies of the organization
    "roles/essentialcontacts.admin",              # who is told what
    "roles/serviceusage.serviceUsageAdmin",       # which interfaces are on
    "roles/billing.user",                         # link a project to the billing account
    "roles/run.developer",                        # the tagging servers and their domain mappings of the client cells
    "roles/monitoring.notificationChannelEditor", # the notification channel of a client's budget
    "roles/iam.serviceAccountCreator",            # the runtime account of the tagging servers of a client cell (creates, never edits an access policy)
  ]

  organization_access = merge(
    { for role in local.organization_roles_read : "plan ${role}" => { identity = "plan", role = role } },
    { for role in concat(local.organization_roles_read, local.organization_roles_change) : "apply ${role}" => { identity = "apply", role = role } },
  )
}

# The scanner reports the administrator roles. They are the point: the
# identity that applies an approved plan from the main branch is the one
# that administers, and the identity of a pull request holds none of them.
# trivy:ignore:GCP-0007
resource "google_organization_iam_member" "pipeline" {
  for_each = local.organization_access

  org_id = var.organization_id
  role   = each.value.role
  member = local.pipeline[each.value.identity]

  depends_on = [google_service_account.pipeline]
}

# Each call of an interface is counted against a project: this one.
resource "google_project_iam_member" "counted_here" {
  for_each = local.pipeline

  project = google_project.this.project_id
  role    = "roles/serviceusage.serviceUsageConsumer"
  member  = each.value

  depends_on = [google_service_account.pipeline]
}

# The Cloud Run services of a client cell run as an account of their own, not
# as the default account of the project, which holds a broad role. To deploy a
# service the identity that applies must act as the account it runs as. That
# is granted here and by name: the Service Account User role, on the accounts
# called `tagging-runtime` and no other, whatever the project. The identity
# creates the account but cannot write an access policy, so it cannot widen
# this (the name is the one in modules/cell/tagging.tf).
# The scanner reports the role at the level of the organization. It is
# narrowed by a condition to the accounts of one name, and a project cannot
# hold it for the identity: the identity may not write an access policy.
# trivy:ignore:GCP-0009
resource "google_organization_iam_member" "pipeline_acts_as_runtime" {
  org_id = var.organization_id
  role   = "roles/iam.serviceAccountUser"
  member = local.pipeline["apply"]

  condition {
    title       = "only the runtime accounts of the tagging servers"
    description = "The accounts named tagging-runtime, in any project of the organization."
    expression  = "resource.type == 'iam.googleapis.com/ServiceAccount' && resource.name.matches('^projects/[^/]+/serviceAccounts/tagging-runtime@[^/]+$')"
  }

  depends_on = [google_service_account.pipeline]
}
