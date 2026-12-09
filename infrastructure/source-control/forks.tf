# The forks of third-party projects the organization keeps (var.forks): the
# source of each snapshot of third_party/ (copy.bara.sky). They existed before
# the code, so the code adopts them and manages the one thing it must, the
# name: everything else of a fork (description, features, how it merges) is the
# platform's, left as it is, because a fork only follows its upstream and
# nothing is merged into it.
#
# Each fork is keyed by the name of its upstream, which is the name it carries
# (decision 2026-12-09-a-fork-keeps-the-name-of-its-upstream); the value of
# var.forks is the name it had when it was imported, the id the import block
# reads. A fork that was named otherwise is renamed in place by the plan, and
# the platform redirects the old address. Once the plan has imported them the
# import block does nothing; a simulated provider cannot import, so the tests
# set the list empty.
import {
  for_each = var.adopted_forks
  to       = github_repository.fork[each.key]
  id       = var.forks[each.key]
}

# trivy:ignore:GIT-0001
resource "github_repository" "fork" {
  for_each = var.forks

  name = each.key

  lifecycle {
    # A repository is never deleted by a plan: deleting one is a person's act.
    prevent_destroy = true
    # What is not named above stays as the platform has it; left unset, the
    # provider would clear or default it.
    ignore_changes = [
      description,
      homepage_url,
      topics,
      visibility,
      has_issues,
      has_wiki,
      has_projects,
      has_discussions,
      has_downloads,
      vulnerability_alerts,
      archived,
      allow_forking,
      web_commit_signoff_required,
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
