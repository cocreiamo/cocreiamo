# The settings of the organization, adopted as found. What the
# platform offers no interface for is in configured-by-hand.yaml.

resource "github_organization_settings" "this" {
  name          = "Cocreiamo"
  billing_email = var.billing_email
  email         = var.contact_email
  blog          = "https://cocreiamo.com"
  location      = "Italy"

  # A repository is created by this code, not by a member.
  default_repository_permission           = "read"
  members_can_create_repositories         = false
  members_can_create_public_repositories  = false
  members_can_create_private_repositories = false
  members_can_fork_private_repositories   = false
  # Public sites only.
  members_can_create_pages         = true
  members_can_create_public_pages  = true
  members_can_create_private_pages = false
  web_commit_signoff_required      = false
  has_organization_projects        = true
  has_repository_projects          = true

  # What every new repository starts with: alerts on its dependencies, pull
  # requests for their security updates, and a push that carries a secret
  # is refused.
  advanced_security_enabled_for_new_repositories               = false
  dependabot_alerts_enabled_for_new_repositories               = true
  dependabot_security_updates_enabled_for_new_repositories     = true
  dependency_graph_enabled_for_new_repositories                = true
  secret_scanning_enabled_for_new_repositories                 = true
  secret_scanning_push_protection_enabled_for_new_repositories = true
}

# Which actions a workflow may use: the ones GitHub owns and the ones named
# below, which are every action the workflows of the organization's
# repositories use today (read from them on 2026-12-03); anything else is
# refused until a line is added here by a pull request. Every action must be
# pinned by commit: the platform refuses a tag or a branch. The pattern names
# the action and not a commit, so that an update proposed by the updates
# workflow is not blocked until the code is applied; the commit it pins is
# reviewed in that pull request. The actions and workflows of the
# organization's own repositories are allowed as a whole.
resource "github_actions_organization_permissions" "this" {
  enabled_repositories = "all"
  allowed_actions      = "selected"
  sha_pinning_required = true

  allowed_actions_config {
    github_owned_allowed = true
    verified_allowed     = false
    patterns_allowed = [
      "amannn/action-semantic-pull-request@*",
      "anchore/sbom-action@*",
      "aquasecurity/trivy-action@*",
      "ariga/setup-atlas@*",
      "aws-actions/configure-aws-credentials@*",
      "burnett01/rsync-deployments@*",
      "cocreiamo/*",
      "docker/login-action@*",
      "fsfe/reuse-action@*",
      "google-github-actions/auth@*",
      "google/clusterfuzzlite/actions/build_fuzzers@*",
      "google/clusterfuzzlite/actions/run_fuzzers@*",
      "google/osv-scanner-action/osv-scanner-action@*",
      "googleapis/release-please-action@*",
      "jdx/mise-action@*",
      "ossf/scorecard-action@*",
      "peter-evans/create-pull-request@*",
      "peter-evans/enable-pull-request-automerge@*",
      "re-actors/alls-green@*",
      "renovatebot/github-action@*",
      "sigstore/cosign-installer@*",
      "step-security/harden-runner@*",
      # The flaky-test analytics of the private monorepo upload its results
      # with it (Trunk Flaky Tests, adopted on 2026-12-11).
      "trunk-io/analytics-uploader@*",
      "zaproxy/action-baseline@*",
    ]
  }
}

# The token a workflow gets reads by default: a job asks for more in its own
# permissions (R21). A workflow never approves a pull request: the approval
# of a change is a person's or the reviewer's, and a token that opened a
# change must not be able to approve it. No workflow of the organization's
# repositories does so (searched on 2026-12-03).
resource "github_actions_organization_workflow_permissions" "this" {
  organization_slug                = local.organization
  default_workflow_permissions     = "read"
  can_approve_pull_request_reviews = false
}

# One owner (ADR-0006, accepted risk).
resource "github_membership" "owner" {
  username = var.owner_username
  role     = "admin"

  # Removing it would leave the organization without an owner.
  lifecycle {
    prevent_destroy = true
  }
}
