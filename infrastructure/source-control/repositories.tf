# The repositories this code creates. Those that existed before the code
# (the others of the organization) are adopted as found and configured by hand
# (GAP-007); a repository born from now on is created here, with one entry.
#
# Created empty (no initial commit): the history of what moves into it is
# pushed as it is, with nothing to merge it onto. The rule of its main branch
# waits for that history (`history_pending_repositories` in rules.tf).
#
# How it merges pull requests is not set here: the provider would send it at
# every change, and the identity that plans cannot read it (ADR-0019, GAP-007).
# The apply sets it from repositories.json right after, and a change made by
# hand shows as drift there.

locals {
  created_repositories = {
    cocreiamo = {
      description = "The organization's monorepo"
    }
  }
}

# Public on purpose: the organization works in the open (founder decision 64).
# trivy:ignore:GIT-0001
resource "github_repository" "created" {
  for_each = local.created_repositories

  name        = each.key
  description = each.value.description
  visibility  = "public"

  # No licence file, no template, no initial commit: the content sets the
  # licence. Issues are off (decision of 2026-12-03): work is recorded as files.
  auto_init                   = false
  has_issues                  = false
  has_wiki                    = false
  has_projects                = false
  has_discussions             = false
  has_downloads               = false
  vulnerability_alerts        = true
  archive_on_destroy          = true
  allow_forking               = true
  web_commit_signoff_required = false

  lifecycle {
    # A repository is never deleted by a plan: deleting one is a person's act.
    prevent_destroy = true
    ignore_changes = [
      allow_auto_merge,
      allow_merge_commit,
      allow_rebase_merge,
      allow_squash_merge,
      allow_update_branch,
      delete_branch_on_merge,
      merge_commit_message,
      merge_commit_title,
      squash_merge_commit_message,
      squash_merge_commit_title,
      auto_init,
    ]
  }
}
