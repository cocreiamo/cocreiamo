# The forks of third-party projects the organization keeps (local.forks): the
# source of each snapshot of third_party/ (copy.bara.sky). They existed before
# the code, so the code adopts them and manages the one thing it must, the
# name: everything else of a fork (description, features, how it merges) is the
# platform's, left as it is, because a fork only follows its upstream and
# nothing is merged into it.
#
# Each fork carries the name of its upstream (decision
# 2026-12-09-a-fork-keeps-the-name-of-its-upstream), which is its key here and
# the id of its import. The list is the fact `forks` of
# shared/facts/third-party.cue, generated into forks.generated.json: no fork is
# named in this unit. Twelve forks were renamed by hand on 2026-12-10 by the
# founder's decision, so the plan shows imports only: no rename, no update of
# the name. Once the plan has imported them the import block does nothing; a
# simulated provider cannot import, so the tests set the list empty.
import {
  for_each = var.adopted_forks == null ? local.forks : var.adopted_forks
  to       = github_repository.fork[each.key]
  id       = each.key
}

locals {
  forks = toset(jsondecode(file("${path.module}/forks.generated.json")).forks)
}

# trivy:ignore:GIT-0001
resource "github_repository" "fork" {
  for_each = local.forks

  name = each.key

  # Read by the static scan; ignore_changes below keeps the platform's own value, so the plan never writes it.
  vulnerability_alerts = true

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
